defmodule JidokaUIStorybook.Chelekom.CheckboxGroupStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.CheckboxGroup, as: Example

  def doc, do: "Select individual review signals or the entire group."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.checkbox_group id="example-checkboxes" name="signal">
        <:label>Review signals</:label>
        <:select_all>All signals</:select_all>
        <:item value="logs" checked>Logs</:item>
        <:item value="tests">Test reports</:item>
        <:item value="notes">Notes</:item>
      </Example.checkbox_group>
    </div>
    """
  end
end
