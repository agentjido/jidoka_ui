defmodule JidokaUIStorybook.ChatContextStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{Button, Chat}

  def doc, do: "Show the scope of the next message and offer a retry beside a partial response."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, selected: true, retry: false)}

  @impl Phoenix.LiveView
  def handle_event("remove-context", _, socket), do: {:noreply, assign(socket, :selected, false)}
  def handle_event("retry-response", _, socket), do: {:noreply, assign(socket, :retry, true)}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-stack">
      <Chat.context_scope scope="Room: Release handoff">
        <:source :if={@selected} label="Release checklist" on_remove="remove-context" />
      </Chat.context_scope>
      <Chat.message
        id="sample-interrupted-response"
        author="Operator"
        state="failed"
        text="CI passed for this release."
      >
        <:details>
          <Chat.disclosure title="Sources used" kind="sources" open>
            <ul>
              <li>CI summary</li>
            </ul>
          </Chat.disclosure>
          <Chat.recovery description="Retry with the sources from this message.">
            <:actions>
              <Button.button variant="secondary" phx-click="retry-response" disabled={@retry}>Retry response</Button.button>
            </:actions>
          </Chat.recovery>
        </:details>
      </Chat.message>
      <Chat.activity_status :if={@retry}>Started a sample retry</Chat.activity_status>
    </div>
    """
  end
end
