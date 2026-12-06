defmodule JidokaUIStorybook.Components.ButtonHierarchyStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.Button

  def doc,
    do:
      "C1. Use one primary action in an area. Icon-only buttons name themselves with a visible tooltip. A split button groups related actions. A stable loading button keeps its width."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-ui" style="display: grid; gap: 1.5rem; padding: 3rem 1rem 1rem;">
      <Button.group label="Release actions">
        <Button.button>Publish</Button.button>
        <Button.button variant="secondary">Save draft</Button.button>
        <Button.button variant="quiet">Cancel</Button.button>
      </Button.group>
      <Button.group label="Row tools">
        <Button.icon_button id="tool-copy" icon="copy" label="Copy run ID" phx-click="copy" />
        <Button.icon_button id="tool-edit" icon="edit" label="Edit" shortcut="E" phx-click="edit" />
        <Button.icon_button
          id="tool-delete"
          icon="delete"
          label="Delete run"
          variant="danger"
          phx-click="delete"
        />
      </Button.group>
      <Button.split id="deploy" label="Deploy" on_click="deploy" on_select="deploy_option">
        <:item value="staging">Deploy to staging</:item>
        <:item value="canary">Deploy as canary</:item>
        <:item value="schedule">Schedule deploy</:item>
      </Button.split>
      <div style="display: flex; gap: 0.5rem;">
        <Button.button stable loading>Run evaluation</Button.button>
        <Button.button stable>Run evaluation</Button.button>
      </div>
    </div>
    """
  end
end
