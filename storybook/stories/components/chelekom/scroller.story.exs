defmodule JidokaUIStorybook.Chelekom.ScrollerStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.Scroller, as: Component

  def doc, do: "Move along a row without changing the selected item."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Component.scroller id="example-scroller">
        <div class="jidoka-scroller-demo">
          <UI.Badge.badge :for={
            item <- ~w(Elixir Phoenix PostgreSQL Kubernetes OpenTelemetry LiveView Oban)
          }>
            {item}
          </UI.Badge.badge>
        </div>
      </Component.scroller>
    </div>
    """
  end
end
