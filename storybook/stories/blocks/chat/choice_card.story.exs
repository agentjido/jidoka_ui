defmodule JidokaUIStorybook.ChoiceCardStory do
  use PhoenixStorybook.Story, :example
  alias Jidoka.UI.{Chat, Button}

  @options [{"Short summary", "short"}, {"Full change list", "full"}]

  def doc,
    do:
      "Answer one question in a transcript, thread or full message. The host confirms one answer."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket, options: @options, selected: nil, pending: nil, error: nil, state: "open")}
  end

  @impl Phoenix.LiveView
  def handle_event(
        "respond-to-card",
        %{"message" => "release", "option" => id},
        %{assigns: %{pending: nil, selected: nil, state: state}} = socket
      )
      when state in ~w(open conflict fail) do
    case List.keyfind(@options, id, 1) do
      {label, _} ->
        token = make_ref()
        Process.send_after(self(), {:confirmed, token, label}, 400)
        {:noreply, assign(socket, pending: token, error: nil)}

      nil ->
        {:noreply, socket}
    end
  end

  def handle_event("example", %{"state" => state}, socket)
      when state in ~w(open conflict denied fail result) do
    {:noreply, assign(socket, state: state, selected: nil, error: nil, pending: nil)}
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_info(
        {:confirmed, token, label},
        %{assigns: %{pending: token, state: state}} = socket
      ) do
    result =
      case state do
        "fail" -> [error: "The reply failed. Try again.", state: "open"]
        "conflict" -> [selected: "Short summary", error: nil]
        _ -> [selected: label]
      end

    {:noreply, assign(socket, [pending: nil] ++ result)}
  end

  def handle_info({:confirmed, _, _}, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <section class="jidoka-stack">
      <h1>One question in three views</h1>
      <Button.group label="Simulate a host result">
        <Button.button
          :for={
            {title, state} <- [
              {"Start over", "open"},
              {"Already answered", "conflict"},
              {"Read only", "denied"},
              {"Fail once", "fail"},
              {"Summary", "result"}
            ]
          }
          variant="filter"
          aria-pressed={to_string(@state == state)}
          phx-click="example"
          phx-value-state={state}
        >{title}</Button.button>
      </Button.group>
      <p :if={@state == "conflict"}>
        Another reader chose Short summary. The host will return their answer.
      </p>
      <p :if={@state == "denied"}>You can read this card. Only a room member can answer.</p>
      <div class="jidoka-studio-grid">
        <div
          :for={
            {key, title} <- [
              {"room", "Transcript"},
              {"thread", "Thread root"},
              {"detail", "Full message"}
            ]
          }
          class="jidoka-stack"
        >
          <h2>{title}</h2>
          <Chat.message id={"message-" <> key} author="Release agent" role="agent">
            <Chat.choice_card
              id={"release-" <> key}
              message_id="release"
              title={
                if @state == "result", do: "Release checks", else: "Which version should I prepare?"
              }
              kind={if @state == "result", do: "result", else: "decision"}
              options={@options}
              facts={[{"Audience", "Team"}, {"Checks", "Passed"}]}
              can_respond={@state != "denied"}
              selected={@selected}
              pending={@pending != nil}
              error={@error}
              on_response="respond-to-card"
            >
              <p>The release notes are ready.</p>
            </Chat.choice_card>
          </Chat.message>
        </div>
      </div>
    </section>
    """
  end
end
