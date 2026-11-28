defmodule JidokaUIStorybook.Chelekom.BreadcrumbStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Breadcrumb, as: Example

  def doc, do: "Show the current location and its parent pages."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.breadcrumb>
        <:item href="/storybook/start_here">Workbench</:item>
        <:item href="/storybook/templates/cases_workbench">Cases</:item>
        <:item current>Sync review</:item>
      </Example.breadcrumb>
    </div>
    """
  end
end
