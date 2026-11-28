defmodule JidokaUIStorybook.ActionMenusStory do
  use PhoenixStorybook.Story, :example
  use PhxIcons

  alias Jidoka.UI.{Button, Content, Layout}
  alias Jidoka.UI.Chelekom.{ActionIcon, ContextMenu, Menu, PreviewCard, Tooltip}

  @responses %{
    "settings" => "Account settings opened.",
    "switch" => "Workspace switcher opened.",
    "inspect" => "Checklist opened.",
    "history" => "Checklist history opened.",
    "refresh" => "Checklist refreshed."
  }

  def doc,
    do:
      "Give account and record actions clear triggers. Add a preview and a visible context action."

  @impl Phoenix.LiveView
  def mount(_, _, socket), do: {:ok, assign(socket, :message, "")}

  @impl Phoenix.LiveView
  def handle_event("menu-action", %{"id" => id}, socket) when is_map_key(@responses, id),
    do: {:noreply, assign(socket, :message, @responses[id])}

  def handle_event("menu-action", _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-stack" id="sample-action-menus">
      <Layout.panel title="Workspace actions">
        <Layout.toolbar class="jidoka-actions">
          <Menu.menu id="sample-account-menu" trigger_class="jidoka-button">
            <:trigger>Account menu</:trigger>
            <Menu.menu_item phx-click="menu-action" phx-value-id="settings">
              Account settings
            </Menu.menu_item>
            <Menu.menu_item phx-click="menu-action" phx-value-id="switch">
              Switch workspace
            </Menu.menu_item>
          </Menu.menu>
          <Menu.menu id="sample-record-menu" trigger_class="jidoka-button">
            <:trigger>Checklist actions</:trigger>
            <Menu.menu_item phx-click="menu-action" phx-value-id="inspect">
              Inspect checklist
            </Menu.menu_item>
            <Menu.menu_item phx-click="menu-action" phx-value-id="history">
              View history
            </Menu.menu_item>
          </Menu.menu>
          <Tooltip.tooltip id="sample-menu-refresh" focusable_trigger={false}>
            <:trigger>
              <ActionIcon.action_icon
                label="Refresh checklist"
                aria-describedby="sample-menu-refresh-popup"
                phx-click="menu-action"
                phx-value-id="refresh"
              >
                <.icon name="lucide:refresh-cw" class="icon-preview" aria-hidden="true" />
              </ActionIcon.action_icon>
            </:trigger>
            Load the latest checklist status.
          </Tooltip.tooltip>
        </Layout.toolbar>
      </Layout.panel>

      <Layout.panel title="Release evidence">
        <ContextMenu.context_menu id="sample-checklist-context">
          <:trigger>
            <span tabindex="0" aria-keyshortcuts="Shift+F10">Release checklist</span>
          </:trigger>
          <ContextMenu.context_menu_item phx-click="menu-action" phx-value-id="inspect">
            Inspect checklist
          </ContextMenu.context_menu_item>
        </ContextMenu.context_menu>
        <p>
          Open the context menu with
          <Content.kbd>Shift</Content.kbd>
          + <Content.kbd>F10</Content.kbd>.
        </p>
        <Layout.toolbar class="jidoka-actions">
          <Button.button variant="secondary" phx-click="menu-action" phx-value-id="inspect">Inspect checklist</Button.button>
          <PreviewCard.preview_card id="sample-checklist-preview" delay={150}>
            <:trigger><span>Check summary</span></:trigger>
            <strong>Check summary</strong>
            <p>Two checks passed. The upgrade check needs review.</p>
          </PreviewCard.preview_card>
        </Layout.toolbar>
      </Layout.panel>
      <p role="status" class="jidoka-summary-text">{@message}</p>
    </div>
    """
  end
end
