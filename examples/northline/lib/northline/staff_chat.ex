defmodule Northline.StaffChat do
  @moduledoc false
  use Phoenix.Component

  import Phoenix.LiveView, only: [push_event: 3]

  alias Jidoka.UI
  alias Northline.Screens

  @message_limit 1200

  def fixtures do
    [
      %{
        id: "fulfillment-desk",
        name: "Fulfillment desk",
        description: "Carrier pickups and open orders",
        unread: true,
        links: [
          {"Order NL-2048", "/orders/NL-2048"},
          {"Delivery ticket TK-081", "/support/TK-081"}
        ],
        messages: [
          {"fulfillment-1", "Iris Chen", "10:20 AM",
           "Chicago sent three Ridge 28 Packs in the first parcel."},
          {"fulfillment-2", "Theo Gray", "11:35 AM",
           "Denver expects the other two packs on Dec 1. Please update Cedar Trail's ticket."}
        ]
      },
      %{
        id: "support-handoff",
        name: "Support handoff",
        description: "Open tickets and customer replies",
        unread: true,
        links: [{"Wholesale invoice request TK-079", "/support/TK-079"}],
        messages: [
          {"support-1", "Priya Shah", "9:18 AM",
           "Field Notes Supply needs its wholesale invoice for the monthly close."}
        ]
      },
      %{
        id: "stock-check",
        name: "Stock check",
        description: "Catalog counts and reorder notes",
        unread: false,
        links: [{"Open the catalog", "/products"}, {"Reorder report run", "/runs/RUN-1047"}],
        messages: [
          {"stock-1", "Iris Chen", "9:08 AM",
           "The Daybreak Headlamp is out of stock. I added it to the reorder review."}
        ]
      },
      %{
        id: "warehouse-training",
        name: "Warehouse training",
        description: "Questions for the next warehouse shift",
        unread: false,
        links: [],
        messages: []
      }
    ]
    |> Enum.map(&Map.merge(&1, %{draft: "", error: nil}))
  end

  def select(socket, id) do
    change_thread(socket, id, &%{&1 | unread: false})
  end

  def event(socket, "staff-draft", id, text) do
    change_thread(
      socket,
      id,
      &%{&1 | draft: String.slice(text, 0, @message_limit + 1), error: nil}
    )
  end

  def event(socket, "staff-send", id, text) do
    body = String.trim(text)

    if String.length(body) in 1..@message_limit do
      author = socket.assigns.settings_values["profile"]["name"]
      message_id = "staff-#{System.unique_integer([:positive, :monotonic])}"
      message = {message_id, author, "Just now", body, :self}

      socket
      |> change_thread(id, &%{&1 | messages: &1.messages ++ [message], draft: "", error: nil})
      |> push_event("jidoka:chat:follow", %{id: transcript_id(id)})
    else
      change_thread(socket, id, fn thread ->
        %{thread | error: "Enter a message with 1 to #{@message_limit} characters."}
      end)
    end
  end

  defp change_thread(socket, nil, _change), do: socket

  defp change_thread(socket, id, change) do
    assign(
      socket,
      :staff_threads,
      Enum.map(socket.assigns.staff_threads, fn thread ->
        if thread.id == id, do: change.(thread), else: thread
      end)
    )
  end

  attr :threads, :list, required: true
  attr :thread_id, :string, default: nil

  def page(assigns) do
    assigns = assign(assigns, :thread, Enum.find(assigns.threads, &(&1.id == assigns.thread_id)))

    ~H"""
    <UI.Layout.page_header
      title="Chat"
      description="Talk with Northline staff about orders, stock, and support."
    />
    <div class="northline-chat-view" data-thread-open={to_string(@thread != nil)}>
      <UI.Layout.panel title="Conversations" class="northline-chat-list">
        <nav aria-label="Staff conversations">
          <ul role="list">
            <li :for={thread <- @threads}>
              <UI.Navigation.link
                patch={"/chat/" <> thread.id}
                variant="nav"
                current={thread.id == @thread_id}
              >
                <span class="northline-chat-link-copy">
                  <strong>{thread.name}</strong><small>{thread.description}</small>
                </span>
                <UI.Badge.badge :if={thread.unread} tone="info" dot={false}>Unread</UI.Badge.badge>
              </UI.Navigation.link>
            </li>
          </ul>
        </nav>
      </UI.Layout.panel>
      <.conversation :if={@thread} thread={@thread} />
      <UI.Feedback.empty_state
        :if={!@thread && @thread_id}
        title="Conversation unavailable"
        description="Select a conversation from the list."
      />
      <UI.Feedback.empty_state
        :if={!@thread_id}
        class="northline-chat-prompt"
        title="Choose a conversation"
        description="Select a team conversation to read messages or reply."
      />
    </div>
    """
  end

  attr :thread, :map, required: true

  defp conversation(assigns) do
    ~H"""
    <UI.Chat.room label={@thread.name} class="northline-chat-room">
      <:header>
        <UI.Chat.room_header title={@thread.name} description={@thread.description}>
          <:actions>
            <UI.Navigation.link patch="/chat" variant="quiet" class="northline-chat-back">All conversations</UI.Navigation.link>
          </:actions>
        </UI.Chat.room_header>
      </:header>
      <UI.Chat.transcript id={transcript_id(@thread.id)}>
        <:history :if={@thread.links != []}>
          <div class="northline-chat-links">
            <UI.Navigation.link :for={{label, path} <- @thread.links} patch={path}>{label}</UI.Navigation.link>
          </div>
        </:history>
        <UI.Feedback.empty_state
          :if={@thread.messages == []}
          title="No messages yet"
          description="Send the first message to this conversation."
          variant="inline"
        />
        <.message :for={message <- @thread.messages} message={message} />
      </UI.Chat.transcript>
      <:composer>
        <.form
          :let={form}
          for={to_form(%{"message" => @thread.draft}, as: :staff, id: "staff-message-" <> @thread.id)}
          id={"staff-form-" <> @thread.id}
          phx-change="staff-draft"
          phx-submit="staff-send"
        >
          <p :if={@thread.error} class="northline-chat-error" role="alert">{@thread.error}</p>
          <UI.Chat.composer id={"staff-composer-" <> @thread.id} field={form[:message]}>
            <:actions>
              <UI.Button.button type="submit" data-chat-send>Send</UI.Button.button>
            </:actions>
          </UI.Chat.composer>
        </.form>
      </:composer>
    </UI.Chat.room>
    """
  end

  attr :message, :any, required: true

  defp message(%{message: {id, author, time, body}} = assigns) do
    assigns = assign(assigns, :message, {id, author, time, body, :person})
    message(assigns)
  end

  defp message(%{message: {id, author, time, body, role}} = assigns) do
    assigns =
      assign(assigns, id: id, author: author, time: time, body: body, role: to_string(role))

    ~H"""
    <UI.Chat.message
      id={@id}
      author={@author}
      time={@time}
      text={@body}
      role={@role}
      initials={Screens.initials(@author)}
    />
    """
  end

  defp transcript_id(id), do: "staff-transcript-" <> id
end
