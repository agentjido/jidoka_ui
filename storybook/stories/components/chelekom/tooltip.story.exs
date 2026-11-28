defmodule JidokaUIStorybook.Chelekom.TooltipStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Tooltip, as: Example
  alias Jidoka.UI.Chelekom.ActionIcon

  def doc, do: "Describe an icon action with a single keyboard stop."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, :message, nil)}

  @impl Phoenix.LiveView
  def handle_event("refresh", _, socket),
    do: {:noreply, assign(socket, :message, "Check refreshed.")}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.tooltip id="example-tooltip" focusable_trigger={false}>
        <:trigger>
          <ActionIcon.action_icon
            label="Refresh"
            aria-describedby="example-tooltip-popup"
            phx-click="refresh"
          >
            <span aria-hidden="true">↻</span>
          </ActionIcon.action_icon>
        </:trigger>
        Fetch the latest check status.
      </Example.tooltip>
      <p role="status">{@message}</p>
    </div>
    """
  end
end
