defmodule JidokaUIStorybook.Components.DataTableToolsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{Collection, Table}

  @runs [
    %{
      id: "run-41",
      agent: "Release agent",
      state: "Complete",
      tokens: "12,400",
      detail: "3 tool calls"
    },
    %{
      id: "run-42",
      agent: "Researcher",
      state: "Failed",
      tokens: "8,120",
      detail: "web.fetch timed out"
    }
  ]

  def doc,
    do:
      "C6. Column visibility, resizable columns, row expansion, an inline row action menu, and a selection bar. A shadow cue shows hidden columns in narrow layouts. Roadmap D3 still decides the narrow layout."

  @impl Phoenix.LiveView
  def handle_event(_event, _params, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns = assign(assigns, runs: @runs)

    ~H"""
    <div class="jidoka-ui" style="display: grid; gap: 0.75rem; padding: 1rem; max-width: 44rem;">
      <Collection.bulk_action_bar count={1} label="Selected runs">
        <button type="button" class="jidoka-button" data-variant="secondary" phx-click="archive">
          Archive
        </button>
      </Collection.bulk_action_bar>
      <Table.column_menu
        id="run-columns"
        columns={[{"Agent", "agent"}, {"State", "state"}, {"Tokens", "tokens"}]}
        hidden={[]}
        on_change="set_columns"
      />
      <Table.data_table
        label="Runs"
        rows={@runs}
        row_id={& &1.id}
        resizable
        row_expanded={&(&1.id == "run-42")}
        on_expand="toggle_run"
      >
        <:col :let={{_id, run}} label="Run" row_header>{run.id}</:col>
        <:col :let={{_id, run}} label="Agent" key="agent">{run.agent}</:col>
        <:col :let={{_id, run}} label="State" key="state">{run.state}</:col>
        <:col :let={{_id, run}} label="Tokens" key="tokens" type="number">{run.tokens}</:col>
        <:action :let={{_id, run}} label="Actions">
          <Table.row_menu
            id={"#{run.id}-menu"}
            label={"Actions for #{run.id}"}
            row_id={run.id}
            on_select="run_action"
          >
            <:item value="open">Open trace</:item>
            <:item value="retry">Retry</:item>
            <:item value="delete" danger>Delete</:item>
          </Table.row_menu>
        </:action>
        <:expansion :let={{_id, run}}>{run.detail}</:expansion>
      </Table.data_table>
    </div>
    """
  end
end
