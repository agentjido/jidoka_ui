defmodule JidokaUIStorybook.Chelekom.ToolbarStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Toolbar, as: Example

  def doc, do: "Move between toolbar items with arrow keys."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.toolbar id="example-toolbar" aria-label="Record tools">
        <:item type="link" href="/storybook/templates/cases_workbench">Cases</:item>
        <:item type="link" href="/storybook/templates/activity">Activity</:item>
        <:item type="separator" />
        <:item type="input" label="Filter records" placeholder="Filter" />
      </Example.toolbar>
    </div>
    """
  end
end
