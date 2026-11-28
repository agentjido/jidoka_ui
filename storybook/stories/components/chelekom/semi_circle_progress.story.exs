defmodule JidokaUIStorybook.Chelekom.SemiCircleProgressStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.SemiCircleProgress, as: Component

  def doc, do: "Shows progress on an arc, with an accessible value."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Component.semi_circle_progress
        id="example-semi-circle"
        value={72}
        label="Release checks complete"
      >
        72%
      </Component.semi_circle_progress>
    </div>
    """
  end
end
