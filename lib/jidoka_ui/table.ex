defmodule Jidoka.UI.Table do
  @moduledoc "Semantic table styling and controls for LiveView stream tables."
  use Phoenix.Component

  alias Jidoka.UI.Button

  @doc """
  Styles a table and lets it scroll in a narrow container.

  `density` sets the row height: `compact` (2rem), `default` (2.5rem), or
  `relaxed` (3rem). Without it, the theme density applies. Put
  `data-type="number"` on numeric cells to align them at the end with
  tabular figures.
  """
  attr(:label, :string, required: true)
  attr(:class, :any, default: nil)
  attr(:surface, :string, values: ~w(outlined inline), default: "outlined")
  attr(:density, :string, values: [nil | ~w(compact default relaxed)], default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  def table(assigns) do
    ~H"""
    <div
      class={["jidoka-table-scroll", @class]}
      data-surface={@surface}
      data-density={@density}
      tabindex="0"
      role="region"
      aria-label={@label}
    >
      <table class="jidoka-table" aria-label={@label} {@rest}>{render_slot(@inner_block)}</table>
    </div>
    """
  end

  @doc """
  Renders a table from rows and column slots. The host handles table events.

  Pass a list of records, or pass a LiveView stream with a stable `stream_id`
  for the table body. For a list, `row_id` can supply a DOM ID for each record.
  The column, selection, and action slots receive `{dom_id, record}`.

  Set `sort_key` on each sortable column. Its header sends `on_sort` with the
  key in the `column` parameter, to `target` when supplied. Set `sort_direction`
  on the current sort column. Use `row_selected` to mark selected records.

  Pass `empty` from the host for a stream. For lists, an empty list shows the
  empty state by default. Compose filters, bulk actions, and pagination around
  the table with the collection and navigation components.
  """
  attr(:label, :string, required: true)
  attr(:rows, :any, required: true)
  attr(:stream_id, :string, default: nil)
  attr(:row_id, :any, default: nil)
  attr(:row_selected, :any, default: nil)
  attr(:on_sort, :any, default: nil)
  attr(:target, :any, default: nil)
  attr(:empty, :boolean, default: nil)
  attr(:class, :any, default: nil)
  attr(:surface, :string, values: ~w(outlined inline), default: "outlined")
  attr(:density, :string, values: [nil | ~w(compact default relaxed)], default: nil)
  attr(:rest, :global)

  slot :col, required: true do
    attr(:label, :string, required: true)
    attr(:row_header, :boolean)
    attr(:sort_key, :any)
    attr(:sort_direction, :string, values: ~w(ascending descending))
    attr(:type, :string, values: ~w(text number))
  end

  slot(:selection)
  slot(:select_all)

  slot :action do
    attr(:label, :string)
  end

  slot(:empty_state)

  def data_table(assigns) do
    ~H"""
    <.table label={@label} class={@class} surface={@surface} density={@density} {@rest}>
      <thead>
        <tr>
          <th :if={@selection != []} scope="col">
            <span :if={@select_all == []} class="jidoka-visually-hidden">Selection</span>
            {render_slot(@select_all)}
          </th>
          <.sort_header
            :for={col <- @col}
            on_sort={Map.get(col, :sort_key) != nil && @on_sort}
            sort_key={Map.get(col, :sort_key)}
            direction={Map.get(col, :sort_direction)}
            target={@target}
            type={Map.get(col, :type)}
          >
            {col.label}
          </.sort_header>
          <th :for={action <- @action} scope="col">{Map.get(action, :label, "Actions")}</th>
        </tr>
      </thead>
      <tbody id={@stream_id} phx-update={@stream_id && "stream"}>
        <%= for row <- @rows do %>
          <% {id, record} = entry(row, @stream_id, @row_id) %>
          <tr id={id} data-selected={@row_selected && @row_selected.(record)}>
            <td :if={@selection != []}>{render_slot(@selection, {id, record})}</td>
            <%= for col <- @col do %>
              <th :if={Map.get(col, :row_header)} scope="row" data-type={Map.get(col, :type)}>
                {render_slot(col, {id, record})}
              </th>
              <td :if={!Map.get(col, :row_header)} data-type={Map.get(col, :type)}>
                {render_slot(col, {id, record})}
              </td>
            <% end %>
            <td :for={action <- @action}>{render_slot(action, {id, record})}</td>
          </tr>
        <% end %>
      </tbody>
    </.table>
    <%= if @empty || (@empty == nil && @rows == []) do %>
      {render_slot(@empty_state) || "No records."}
    <% end %>
    """
  end

  defp entry(record, nil, row_id), do: {row_id && row_id.(record), record}
  defp entry({_id, _record} = entry, _stream_id, _row_id), do: entry

  @doc "Renders a column heading with a host-owned sort command."
  attr(:direction, :string, values: [nil, "ascending", "descending"], default: nil)
  attr(:on_sort, :any, default: nil)
  attr(:target, :any, default: nil)
  attr(:sort_key, :any, default: nil)
  attr(:control_id, :string, default: nil)
  attr(:type, :string, values: [nil | ~w(text number)], default: nil)
  attr(:class, :any, default: nil)
  slot(:inner_block, required: true)

  def sort_header(assigns) do
    ~H"""
    <th role="columnheader" scope="col" aria-sort={@direction} data-type={@type} class={@class}>
      <Button.button
        :if={@on_sort}
        id={@control_id}
        variant="quiet"
        phx-click={@on_sort}
        phx-target={@target}
        phx-value-column={@sort_key}
      >
        {render_slot(@inner_block)}
        <span aria-hidden="true">{sort_marker(@direction)}</span>
      </Button.button>
      <span :if={!@on_sort}>{render_slot(@inner_block)}</span>
    </th>
    """
  end

  @doc "Renders a select-row or select-visible checkbox. The host sets its state."
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)
  attr(:checked, :boolean, default: false)
  attr(:mixed, :boolean, default: false)
  attr(:disabled, :boolean, default: false)
  attr(:value, :string, default: nil)
  attr(:rest, :global)

  def selection_checkbox(assigns) do
    ~H"""
    <label class="jidoka-table-choice-target">
      <input
        id={@id}
        type="checkbox"
        class="jidoka-choice jidoka-table-choice"
        phx-hook="Indeterminate"
        data-indeterminate={@mixed}
        aria-label={@label}
        checked={@checked}
        disabled={@disabled}
        value={@value}
        {@rest}
      />
    </label>
    """
  end

  defp sort_marker("ascending"), do: "↑"
  defp sort_marker("descending"), do: "↓"
  defp sort_marker(nil), do: "↕"
end
