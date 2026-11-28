defmodule JidokaUIStorybook.Chelekom.FieldsetStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.Fieldset, as: Component

  def doc, do: "Use a legend to group related form controls."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Component.fieldset id="example-fieldset">
        <:legend>Release labels</:legend>
        <div class="jidoka-stack">
          <UI.Field.input id="notify" type="checkbox" name="notify" label="Notify team" checked />
          <UI.Field.input id="draft" type="checkbox" name="draft" label="Create draft first" />
        </div>
      </Component.fieldset>
    </div>
    """
  end
end
