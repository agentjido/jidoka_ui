defmodule JidokaUIStorybook.Chelekom.NumberFieldStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.NumberField, as: Example

  def doc, do: "Change a bounded limit with the arrow keys or step buttons."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <label for="example-number-input">Maximum concurrent runs</label>
      <Example.number_field id="example-number" name="run_limit" value={3} min={1} max={10} />
    </div>
    """
  end
end
