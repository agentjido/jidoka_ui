defmodule JidokaUIStorybook.Chelekom.ToggleGroupStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.ToggleGroup, as: Example

  def doc, do: "Turn on independent options in a group of buttons."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.toggle_group
        id="example-toggles"
        name="columns"
        value={["severity"]}
        multiple
        aria-label="Visible columns"
      >
        <:item value="severity">Severity</:item>
        <:item value="owner">Owner</:item>
        <:item value="updated">Updated</:item>
      </Example.toggle_group>
    </div>
    """
  end
end
