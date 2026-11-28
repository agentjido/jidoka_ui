defmodule JidokaUIStorybook.Chelekom.MeterStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Meter, as: Example

  def doc, do: "Show usage against a known limit."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.meter
        id="example-meter"
        label="Daily quota"
        value={68}
        max={100}
        value_text="68 of 100 requests"
        show_value
      />
    </div>
    """
  end
end
