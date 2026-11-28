defmodule JidokaUIStorybook.Chelekom.ToggleStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Toggle, as: Component

  def doc, do: "Press a persistent action to change its on or off state."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Component.toggle id="example-toggle">Pin this review</Component.toggle>
    </div>
    """
  end
end
