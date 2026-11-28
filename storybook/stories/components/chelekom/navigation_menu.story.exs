defmodule JidokaUIStorybook.Chelekom.NavigationMenuStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.NavigationMenu, as: Component

  def doc, do: "Open a dropdown from site navigation."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Component.navigation_menu id="example-navigation-menu" aria-label="Example site">
        <:item label="Overview" href="#overview" />
        <:item label="Resources" value="resources">
          <div class="jidoka-stack">
            <UI.Navigation.link href="#guide">Project guide</UI.Navigation.link>
            <UI.Navigation.link href="#releases">Release notes</UI.Navigation.link>
          </div>
        </:item>
      </Component.navigation_menu>
    </div>
    """
  end
end
