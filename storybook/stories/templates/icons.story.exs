defmodule JidokaUIStorybook.IconsStory do
  use PhoenixStorybook.Story, :example

  alias JidokaUIStorybook.Icons

  def doc, do: "Icons from four sets, used alone and inside Jidoka UI controls."
  def extra_sources, do: ["../../lib/icons.ex"]

  @impl Phoenix.LiveView
  def mount(_params, _session, socket), do: {:ok, assign(socket, :search_open, false)}

  @impl Phoenix.LiveView
  def handle_event("toggle_search", _params, socket) do
    {:noreply, update(socket, :search_open, &(!&1))}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control">
      <Icons.examples search_open={@search_open} />
    </div>
    """
  end
end
