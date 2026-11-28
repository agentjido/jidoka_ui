defmodule JidokaUIStorybook.Chelekom.CollapsibleStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Collapsible, as: Component

  def doc, do: "Expand one section with its disclosure button."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Component.collapsible id="example-collapsible">
        <:trigger>Show activity details</:trigger>
        The worker completed three checks.
      </Component.collapsible>
    </div>
    """
  end
end
