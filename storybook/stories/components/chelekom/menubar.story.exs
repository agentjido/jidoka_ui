defmodule JidokaUIStorybook.Chelekom.MenubarStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Menubar, as: Component

  def doc, do: "Use the arrow keys to move among related menus."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Component.menubar id="example-menubar" aria-label="Editor actions">
        <:menu label="File">
          <button type="button" role="menuitem" tabindex="-1">New draft</button>
          <button type="button" role="menuitem" tabindex="-1">Export</button>
        </:menu>
        <:menu label="View">
          <button type="button" role="menuitem" tabindex="-1">Show revisions</button>
          <button type="button" role="menuitem" tabindex="-1">Show checks</button>
        </:menu>
      </Component.menubar>
    </div>
    """
  end
end
