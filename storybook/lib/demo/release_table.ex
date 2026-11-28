defmodule JidokaUIStorybook.Demo.ReleaseTable do
  @moduledoc false
  use MishkaGervaz.Table.Behaviours.Template

  alias MishkaGervaz.Table.Templates.Shared
  alias Jidoka.UI
  import MishkaGervaz.Helpers, only: [resolve_label: 1]

  def name, do: :jidoka_release_table

  def label, do: "Release table"

  def icon, do: "hero-table-cells"

  def description, do: "Compact table for release tasks"

  def default_options, do: []

  def features, do: [:sort, :filter]

  def render(assigns) do
    ~H"""
    <div id={@static.id} class="jidoka-stack">
      <form id={@static.id <> "-filters"} phx-change="filter" phx-submit="filter" phx-target={@myself}>
        <UI.Collection.filter_bar label="Task filters">
          <UI.Field.input
            :for={filter <- @static.filters}
            id={"#{@static.id}-filter-#{filter.name}"}
            name={to_string(filter.name)}
            label={resolve_label(filter.ui.label || filter.label)}
            value={Map.get(@state.filter_values, filter.name, "")}
            type="search"
            phx-debounce="200"
          />
          <:actions>
            <UI.Button.button variant="quiet" phx-click="clear_filters" phx-target={@myself}>
              Clear filters
            </UI.Button.button>
          </:actions>
        </UI.Collection.filter_bar>
      </form>
      <UI.Table.data_table
        label="Release tasks"
        rows={@stream}
        stream_id={to_string(@static.stream_name)}
        empty={@empty? and !@failed?}
        on_sort="sort"
        target={@myself}
      >
        <:col
          :let={{_id, record}}
          :for={column <- @static.columns}
          label={resolve_label(column.ui.label || column.label)}
          sort_key={if column.sortable, do: column.name}
          sort_direction={sort_direction(column, @state.sort_fields)}
        >
          <Shared.render_cell column={column} record={record} static={@static} state={@state} />
        </:col>
        <:action :let={{_id, record}} label="Action">
          <Shared.render_row_actions
            row_actions={@static.row_actions}
            record={record}
            static={@static}
            state={@state}
            myself={@myself}
          />
        </:action>
        <:empty_state>
          <UI.Feedback.empty_state title="No release tasks" />
        </:empty_state>
      </UI.Table.data_table>
      <UI.Feedback.alert :if={@failed?} id={"#{@static.id}-error"} tone="danger" urgency="polite">
        Could not load release tasks.
      </UI.Feedback.alert>
      <Shared.render_overlays {assigns} />
    </div>
    """
  end

  def render_item(assigns) do
    ~H"""
    <tr id={@id}>
      <td :for={column <- @static.columns}>
        <Shared.render_cell column={column} record={@record} static={@static} state={@state} />
      </td>
      <td>
        <Shared.render_row_actions
          row_actions={@static.row_actions}
          record={@record}
          static={@static}
          state={@state}
          myself={@myself}
        />
      </td>
    </tr>
    """
  end

  defp sort_direction(%{name: name}, [{name, :asc} | _]), do: "ascending"
  defp sort_direction(%{name: name}, [{name, :desc} | _]), do: "descending"
  defp sort_direction(_column, _fields), do: nil
end
