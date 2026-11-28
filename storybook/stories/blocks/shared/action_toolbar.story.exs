defmodule JidokaUIStorybook.ActionToolbarStory do
  use PhoenixStorybook.Story, :example
  use PhxIcons

  alias Jidoka.UI.{Button, Content, Layout}
  alias Jidoka.UI.Chelekom.{ActionIcon, Menu, OverflowList}

  @actions [
    {"Open run summary", "Run summary opened."},
    {"List all items that still need approval", "Items that need approval listed."},
    {"Show run history", "Run history opened."}
  ]

  def doc,
    do: "Keep the main action visible and make actions available when the toolbar gets narrow."

  @impl Phoenix.LiveView
  def mount(_, _, socket),
    do: {:ok, assign(socket, pending: false, message: "", actions: @actions)}

  @impl Phoenix.LiveView
  def handle_event("run-check", _, %{assigns: %{pending: false}} = socket) do
    Process.send_after(self(), :checks_finished, 1100)
    {:noreply, assign(socket, pending: true, message: "Checks started.")}
  end

  def handle_event("run-check", _, socket), do: {:noreply, socket}

  def handle_event("show-output", _, socket),
    do: {:noreply, assign(socket, :message, "Output opened.")}

  def handle_event("run-dry", _, socket),
    do: {:noreply, assign(socket, :message, "Preview requested.")}

  def handle_event("refresh-summary", _, socket),
    do: {:noreply, assign(socket, :message, "Run status refreshed.")}

  def handle_event("toolbar-action", %{"id" => label}, socket) do
    case List.keyfind(@actions, label, 0) do
      {_, message} -> {:noreply, assign(socket, :message, message)}
      nil -> {:noreply, socket}
    end
  end

  @impl Phoenix.LiveView
  def handle_info(:checks_finished, socket),
    do: {:noreply, assign(socket, pending: false, message: "Checks completed.")}

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-stack" id="sample-action-toolbar">
      <Layout.panel title="Run checks">
        <Layout.toolbar role="group" aria-label="Run actions" class="jidoka-actions">
          <Button.group label="Start checks">
            <Button.button id="sample-run-check" loading={@pending} phx-click="run-check">Run checks</Button.button>
            <Menu.menu
              id="sample-run-options"
              align="end"
              trigger_class="jidoka-button"
              disabled={@pending}
            >
              <:trigger>
                <.icon name="lucide:chevron-down" class="icon-preview" aria-hidden="true" />
                <span class="jidoka-visually-hidden">Run options</span>
              </:trigger>
              <Menu.menu_item phx-click="run-dry">Preview checks</Menu.menu_item>
            </Menu.menu>
          </Button.group>
          <Button.group label="Run output">
            <Button.button variant="secondary" phx-click="show-output">View output</Button.button>
            <Button.button variant="secondary" disabled>Download</Button.button>
          </Button.group>
          <ActionIcon.action_icon label="Refresh run status" phx-click="refresh-summary">
            <.icon name="lucide:refresh-cw" class="icon-preview" aria-hidden="true" />
          </ActionIcon.action_icon>
          <Content.copy_button id="sample-run-copy" text="run-381" label="Copy run ID" />
        </Layout.toolbar>
      </Layout.panel>

      <Layout.panel title="Inspect the run">
        <div class="jidoka-action-toolbar-overflow" role="group" aria-label="Run inspection actions">
          <OverflowList.overflow_list id="sample-run-overflow" min_visible={0}>
            <:item :for={{label, _} <- @actions}>
              <Button.button variant="quiet" phx-click="toolbar-action" phx-value-id={label}>{label}</Button.button>
            </:item>
          </OverflowList.overflow_list>
          <Menu.menu id="sample-overflow-menu" align="end" trigger_class="jidoka-button">
            <:trigger>More actions</:trigger>
            <Menu.menu_item
              :for={{label, _} <- @actions}
              phx-click="toolbar-action"
              phx-value-id={label}
            >
              {label}
            </Menu.menu_item>
          </Menu.menu>
        </div>
      </Layout.panel>
      <p role="status" class="jidoka-summary-text">{@message}</p>
    </div>
    """
  end
end
