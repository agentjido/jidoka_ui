defmodule JidokaUIStorybook.Chelekom.SliderStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Slider, as: Example

  def doc, do: "Adjust a bounded setting with arrow keys."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.slider
        id="example-slider"
        name="sample"
        value={30}
        min={0}
        max={100}
        step={5}
        label="Sample percent"
        thumb_labels={["Sample percent"]}
        show_value
      />
    </div>
    """
  end
end
