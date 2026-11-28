defmodule JidokaUIStorybook.Chelekom.RollingNumberStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.RollingNumber, as: Component

  def doc, do: "Animate a value to its current total with a static fallback."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <p>
        <Component.rolling_number id="example-rolling-number" value={12480} locale="en-US" />
        reviewed actions
      </p>
    </div>
    """
  end
end
