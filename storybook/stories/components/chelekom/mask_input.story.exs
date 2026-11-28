defmodule JidokaUIStorybook.Chelekom.MaskInputStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.MaskInput

  def doc, do: "Expose a formatted review ID with two letters and three digits."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview jidoka-field">
      <label for="example-masked-id">Review ID</label>
      <MaskInput.mask_input id="example-masked-id" value="QA-381" mask="aa-999" class="jidoka-input" />
    </div>
    """
  end
end
