defmodule JidokaUIStorybook.Chelekom.ActionIconStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.ActionIcon, as: Example

  def doc, do: "Give an icon-only action a clear accessible name."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, :message, "Last check complete.")}

  @impl Phoenix.LiveView
  def handle_event("refresh", _, socket),
    do: {:noreply, assign(socket, :message, "Check refreshed.")}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.action_icon label="Refresh check" phx-click="refresh">
        <span aria-hidden="true">↻</span>
      </Example.action_icon>
      <p role="status">{@message}</p>
    </div>
    """
  end
end
