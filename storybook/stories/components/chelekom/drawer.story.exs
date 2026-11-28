defmodule JidokaUIStorybook.Chelekom.DrawerStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Chelekom.Drawer, as: Example

  def doc, do: "Open a right-hand inspector and return focus when it closes."

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-preview--control jidoka-component-preview">
      <Example.drawer id="example-drawer" side="right">
        <:trigger>Inspect evidence</:trigger>
        <:title>Evidence</:title>
        <:description>Release check details</:description>
        <p>All checks completed at 10:42.</p>
        <:close>
          <button type="button" class="jidoka-button" data-close>Close inspector</button>
        </:close>
      </Example.drawer>
    </div>
    """
  end
end
