defmodule JidokaUIStorybook.Content.LocalTimeStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  def doc, do: "Render a UTC fallback, then show the viewer's local time."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <p>
        Review submitted <UI.Content.local_time id="local-time" value={~U[2026-11-26 15:30:00Z]} />.
      </p>
    </div>
    """
  end
end
