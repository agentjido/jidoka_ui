defmodule Northline.AIChat do
  @moduledoc false
  use Phoenix.Component

  import Phoenix.LiveView, only: [push_event: 3, start_async: 3]

  alias Jidoka.UI
  alias Northline.{InferenceInventory, InferenceSettings, RunFixtures, Screens}

  @transcript "northline-ai-transcript"
  @questions [
    {"order", "Check a shipment", "Where are the five packs on order NL-2048?"},
    {"stock", "Review low stock", "Which catalog items need a reorder?"},
    {"support", "Review support", "Which support tickets need a reply?"}
  ]

  def initial do
    %{messages: [], draft: "", pending: nil, failure: nil, error: nil, model_open: false}
  end

  def event(socket, "ai-model", _) do
    change(socket, model_open: !socket.assigns.ai_chat.model_open)
  end

  def event(socket, "ai-draft", %{"ai" => %{"message" => body}}) when is_binary(body) do
    change(socket, draft: String.slice(body, 0, 1201), error: nil)
  end

  def event(socket, "ai-send", %{"ai" => %{"message" => body}}) when is_binary(body) do
    send_prompt(socket, String.trim(body))
  end

  def event(socket, "ai-example", %{"id" => id}) do
    case Enum.find(@questions, &(elem(&1, 0) == id)) do
      {_, _, question} -> send_prompt(socket, question)
      nil -> socket
    end
  end

  def event(
        %{assigns: %{ai_chat: %{pending: nil, failure: %{prompt: prompt}}}} = socket,
        "ai-retry",
        _
      ) do
    request(socket, prompt)
  end

  def event(socket, _event, _params), do: socket

  def finish(socket, id, result) do
    case socket.assigns.ai_chat.pending do
      %{id: ^id} = request -> complete(socket, request, result)
      _ -> socket
    end
  end

  defp send_prompt(%{assigns: %{ai_chat: %{pending: pending}}} = socket, _prompt)
       when not is_nil(pending), do: socket

  defp send_prompt(socket, prompt) do
    if String.length(prompt) in 1..1200 do
      message = %{
        id: "prompt-#{System.unique_integer([:positive, :monotonic])}",
        author: socket.assigns.settings_values["profile"]["name"],
        text: prompt,
        model: nil,
        links: []
      }

      socket
      |> change(messages: socket.assigns.ai_chat.messages ++ [message], draft: "", error: nil)
      |> request(prompt)
      |> follow()
    else
      change(socket, error: "Enter a message with 1 to 1200 characters.")
    end
  end

  defp request(socket, prompt) do
    %{orders: orders, products: products, support: tickets, inference: inference} = socket.assigns
    sources = inference.sources
    model = InferenceInventory.effective(sources, inference.saved)
    model_label = InferenceInventory.model_name(sources, model)

    snapshot =
      {model.source_label, model_label, model.model_id || "Source default",
       model.reasoning_effort || "Source default"}

    id = "RUN-CHAT-#{System.unique_integer([:positive, :monotonic])}"

    socket
    |> change(
      pending: %{id: id, prompt: prompt, model: model_label, snapshot: snapshot},
      failure: nil
    )
    |> start_async({:ai_chat, id}, fn ->
      Process.sleep(650)

      case InferenceInventory.probe(model, sources) do
        %{status: :passed} ->
          {:ok, sample_reply(prompt, orders, products, tickets)}

        %{status: :failed} ->
          {:error, "The sample CLI needs sign-in. Choose another model source and retry."}
      end
    end)
  end

  defp complete(socket, request, result) do
    outcome =
      case result do
        {:ok, reply} -> reply
        {:exit, _reason} -> {:error, "The sample reply stopped. Try again."}
      end

    run = RunFixtures.chat_run(request.id, request.prompt, request.snapshot, outcome)
    socket = assign(socket, :runs, [run | socket.assigns.runs])

    case outcome do
      {:ok, {text, links}} ->
        reply = %{
          id: request.id,
          author: "Northline assistant",
          text: text,
          model: request.model,
          links: links ++ [{"View run details", "/runs/" <> request.id}]
        }

        socket
        |> change(pending: nil, messages: socket.assigns.ai_chat.messages ++ [reply])
        |> follow()

      {:error, reason} ->
        socket
        |> change(
          pending: nil,
          failure: %{prompt: request.prompt, reason: reason, run_id: request.id}
        )
        |> follow()
    end
  end

  defp change(socket, changes),
    do: assign(socket, :ai_chat, Map.merge(socket.assigns.ai_chat, Map.new(changes)))

  defp follow(%{assigns: %{live_action: :ai_chat}} = socket),
    do: push_event(socket, "jidoka:chat:follow", %{id: @transcript})

  defp follow(socket), do: socket

  defp sample_reply(prompt, orders, products, tickets) do
    question = String.downcase(prompt)

    case Regex.run(~r/\b(tk-\d+|nl-\d{4,})\b/, question) do
      ["tk-" <> _ = id, _] ->
        referenced_reply(tickets, id, &ticket_reply/1, {"Open support queue", "/support"})

      [id, _] ->
        referenced_reply(orders, id, &order_reply(&1, tickets), {"Open orders", "/orders"})

      nil ->
        topic_reply(question, orders, products, tickets)
    end
  end

  defp referenced_reply(records, id, reply, collection_link) do
    case Enum.find(records, &(String.downcase(&1.id) == id)) do
      nil -> {"I could not find #{String.upcase(id)} in the sample workspace.", [collection_link]}
      record -> reply.(record)
    end
  end

  defp topic_reply(question, orders, products, tickets) do
    cond do
      String.contains?(question, ["reorder", "stock", "inventory", "catalog"]) ->
        stock_reply(products)

      String.contains?(question, ["support", "ticket", "reply"]) ->
        support_reply(tickets)

      String.contains?(question, ["order", "shipment", "cedar", "delivery"]) ->
        order_reply(hd(orders), tickets)

      true ->
        {"I can look up a sample order, check low stock, or summarize the support queue. Add an order or ticket number to narrow the request.",
         []}
    end
  end

  defp order_reply(order, tickets) do
    events =
      Enum.map_join(order.fulfillment, "\n", fn {title, _time, detail} ->
        "• #{title}. #{detail}"
      end)

    links =
      for ticket <- tickets,
          ticket.order_id == order.id,
          do: {"Ticket #{ticket.id}", "/support/" <> ticket.id}

    {"#{order.id} for #{order.customer} is #{String.downcase(order.status)}.\n\n" <> events,
     [{"Order #{order.id}", "/orders/" <> order.id} | links]}
  end

  defp ticket_reply(ticket) do
    order_links =
      if ticket.order_id,
        do: [{"Order #{ticket.order_id}", "/orders/" <> ticket.order_id}],
        else: []

    {"#{ticket.id} is #{String.downcase(ticket.status)} with #{String.downcase(ticket.priority)} priority.\n\n#{ticket.customer} wrote: #{ticket.message}",
     [{"Ticket #{ticket.id}", "/support/" <> ticket.id} | order_links]}
  end

  defp stock_reply(products) do
    low_stock = Enum.filter(products, &(&1.status in ["Low stock", "Out of stock"]))

    text =
      if low_stock == [] do
        "No sample products need a reorder."
      else
        "Review these items for a reorder:\n" <>
          Enum.map_join(low_stock, "\n", &"• #{&1.name}: #{&1.stock} in stock")
      end

    {text, [{"Open products", "/products"}]}
  end

  defp support_reply(tickets) do
    open = Enum.filter(tickets, &(&1.status == "Open"))

    text =
      if open == [] do
        "No sample tickets are open."
      else
        "These open tickets need a reply:\n" <>
          Enum.map_join(
            open,
            "\n",
            &"• #{&1.id}: #{&1.name} (#{String.downcase(&1.priority)} priority)"
          )
      end

    links = Enum.map(open, &{&1.id, "/support/" <> &1.id})
    {text, [{"Open support queue", "/support"} | links]}
  end

  attr :state, :map, required: true
  attr :inference, :map, required: true

  def page(assigns) do
    selection = InferenceInventory.effective(assigns.inference.sources, assigns.inference.saved)

    assigns =
      assign(assigns,
        model: InferenceInventory.model_name(assigns.inference.sources, selection),
        form: to_form(%{"message" => assigns.state.draft}, as: :ai, id: "ai-draft"),
        questions: @questions,
        transcript: @transcript
      )

    ~H"""
    <UI.Layout.page_header
      title="AI Chat"
      description="Ask about Northline orders, stock, or support."
    />

    <UI.Layout.panel class="northline-model-bar">
      <div class="northline-model-summary">
        <div><strong>Workspace model</strong><span>{@model}</span></div>
        <UI.Button.button
          variant="secondary"
          phx-click="ai-model"
          aria-expanded={to_string(@state.model_open)}
          aria-controls="ai-model-configuration"
        >
          {if @state.model_open, do: "Hide model settings", else: "Choose model"}
        </UI.Button.button>
      </div>
    </UI.Layout.panel>
    <div id="ai-model-configuration" class="northline-advanced" hidden={!@state.model_open}>
      <InferenceSettings.choice :if={@state.model_open} state={@inference} />
    </div>

    <UI.Chat.room label="AI conversation" class="northline-chat-room northline-ai-room">
      <:header>
        <UI.Chat.room_header
          title="Northline assistant"
          description="Uses sample records and fixed responses."
        />
      </:header>
      <UI.Chat.transcript id={@transcript}>
        <UI.Feedback.empty_state
          :if={@state.messages == []}
          title="Start with a question"
          variant="inline"
        >
          <:actions>
            <UI.Button.button
              :for={{id, label, _question} <- @questions}
              variant="secondary"
              phx-click="ai-example"
              phx-value-id={id}
            >{label}</UI.Button.button>
          </:actions>
        </UI.Feedback.empty_state>
        <UI.Chat.message
          :for={message <- @state.messages}
          id={message.id}
          author={message.author}
          role={if message.model, do: "agent", else: "self"}
          description={message.model}
          initials={Screens.initials(message.author)}
          text={message.text}
        >
          <:details :if={message.links != []}>
            <div class="northline-chat-links">
              <UI.Navigation.link :for={{label, path} <- message.links} patch={path}>{label}</UI.Navigation.link>
            </div>
          </:details>
        </UI.Chat.message>
        <UI.Chat.activity_status :if={@state.pending}>
          Preparing a sample reply…
        </UI.Chat.activity_status>
        <UI.Feedback.alert
          :if={@state.failure}
          id="ai-reply-failed"
          tone="danger"
          title="Reply failed"
          urgency="polite"
        >
          {@state.failure.reason}
          <:actions>
            <UI.Button.button variant="secondary" phx-click="ai-retry">Retry reply</UI.Button.button>
            <UI.Navigation.link patch={"/runs/" <> @state.failure.run_id}>View failed run</UI.Navigation.link>
          </:actions>
        </UI.Feedback.alert>
      </UI.Chat.transcript>
      <:composer>
        <.form for={@form} id="ai-chat-form" phx-submit="ai-send" phx-change="ai-draft">
          <p :if={@state.error} class="northline-chat-error" role="alert">{@state.error}</p>
          <UI.Chat.composer
            id="northline-ai-composer"
            field={@form[:message]}
            label="Message the assistant"
          >
            <:actions>
              <UI.Button.button type="submit" data-chat-send disabled={@state.pending != nil}>Send</UI.Button.button>
            </:actions>
          </UI.Chat.composer>
        </.form>
      </:composer>
    </UI.Chat.room>
    """
  end
end
