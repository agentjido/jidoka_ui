defmodule JidokaUIStorybook.Chelekom.RadioGroupStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.RadioGroup, as: Example

  def doc, do: "Choose one review mode with arrow keys."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.radio_group id="example-radios" name="review" value="manual" aria-label="Review mode">
        <:option value="manual">Manual review</:option>
        <:option value="rules">Use rules</:option>
        <:option value="blocked" disabled>Restricted mode</:option>
      </Example.radio_group>
    </div>
    """
  end
end
