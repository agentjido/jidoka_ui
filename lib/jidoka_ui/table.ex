defmodule Jidoka.UI.Table do
  @moduledoc "Semantic table styling and controls for LiveView stream tables."
  use Phoenix.Component

  alias Jidoka.UI.Button

  @doc """
  Styles a table and lets it scroll in a narrow container.

  `density` sets the row height: `compact` (2rem), `default` (2.125rem), or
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

  @spec table(map()) :: Phoenix.LiveView.Rendered.t()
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

  attr(:on_sort, :any,
    default: nil,
    doc: "Sends the selected sort key as `column`. The host chooses the direction."
  )

  attr(:target, :any, default: nil)
  attr(:empty, :boolean, default: nil)
  attr(:class, :any, default: nil)
  attr(:surface, :string, values: ~w(outlined inline), default: "outlined")
  attr(:density, :string, values: [nil | ~w(compact default relaxed)], default: nil)

  attr(:hidden_columns, :list,
    default: [],
    doc: "Column `key` values to hide. Pair with `column_menu/1`."
  )

  attr(:resizable, :boolean, default: false, doc: "Let users drag column edges to resize.")

  attr(:row_expanded, :any,
    default: nil,
    doc: "A function that returns true when a record's `<:expansion>` row is open."
  )

  attr(:on_expand, :string, default: nil, doc: "Event for the expand toggle. Receives `id`.")
  attr(:rest, :global)

  slot :col, required: true do
    attr(:label, :string, required: true)
    attr(:key, :string, doc: "A stable key for column visibility.")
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

  slot(:expansion,
    doc:
      "Detail content for an expanded row. Receives `{dom_id, record}`. Needs `row_id` and a list of rows, not a stream."
  )

  @spec data_table(map()) :: Phoenix.LiveView.Rendered.t()
  def data_table(assigns) do
    check_expansion!(assigns)

    assigns =
      assign(assigns, :col, Enum.reject(assigns.col, &(&1[:key] in assigns.hidden_columns)))

    extra = Enum.count([assigns.selection, assigns.expansion, assigns.action], &(&1 != []))

    assigns =
      assign(assigns, :span, length(assigns.col) + extra + max(length(assigns.action) - 1, 0))

    ~H"""
    <.table
      label={@label}
      class={@class}
      surface={@surface}
      density={@density}
      data-resizable={@resizable && "true"}
      {@rest}
    >
      <thead>
        <tr>
          <th :if={@expansion != []} scope="col">
            <span class="jidoka-visually-hidden">Details</span>
          </th>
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
          <tr
            id={id}
            data-selected={@row_selected && @row_selected.(record)}
            data-expanded={expanded?(@expansion, @row_expanded, record)}
          >
            <td :if={@expansion != []} class="jidoka-table__expand">
              <button
                type="button"
                class="jidoka-button jidoka-icon-button"
                data-variant="quiet"
                data-size="small"
                aria-expanded={to_string(expanded?(@expansion, @row_expanded, record))}
                aria-controls={expanded?(@expansion, @row_expanded, record) && id <> "-expansion"}
                aria-label="Details"
                phx-click={@on_expand}
                phx-value-id={id}
              >
                <span class="jidoka-table__chevron" aria-hidden="true"></span>
              </button>
            </td>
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
          <tr
            :if={expanded?(@expansion, @row_expanded, record)}
            id={id && id <> "-expansion"}
            class="jidoka-table__expansion"
          >
            <td colspan={@span}>{render_slot(@expansion, {id, record})}</td>
          </tr>
        <% end %>
      </tbody>
    </.table>
    <%= if @empty || (@empty == nil && @rows == []) do %>
      {render_slot(@empty_state) || "No records."}
    <% end %>
    """
  end

  # Each expansion row is a second `<tr>` for one record. A stream item is one
  # element, so streamed tables cannot hold it, and the toggle needs a row id.
  defp check_expansion!(%{expansion: []}), do: :ok

  defp check_expansion!(%{stream_id: stream_id}) when is_binary(stream_id) do
    raise ArgumentError,
          "data_table does not support <:expansion> with stream_id. Pass a list of rows with row_id."
  end

  defp check_expansion!(%{row_id: nil}) do
    raise ArgumentError, "data_table needs row_id when it has an <:expansion> slot."
  end

  defp check_expansion!(_assigns), do: :ok

  defp expanded?([], _fun, _record), do: false
  defp expanded?(_slot, nil, _record), do: false
  defp expanded?(_slot, fun, record), do: fun.(record) == true

  defp entry(record, nil, row_id), do: {row_id && row_id.(record), record}
  defp entry({_id, _record} = entry, _stream_id, _row_id), do: entry

  @doc "Renders a column heading with a host-owned sort command."
  attr(:direction, :string, values: [nil, "ascending", "descending"], default: nil)

  attr(:on_sort, :any,
    default: nil,
    doc: "Sends the sort key as `column`. The host chooses the direction."
  )

  attr(:target, :any, default: nil)
  attr(:sort_key, :any, default: nil)
  attr(:control_id, :string, default: nil)
  attr(:type, :string, values: [nil | ~w(text number)], default: nil)
  attr(:class, :any, default: nil)
  slot(:inner_block, required: true)

  @spec sort_header(map()) :: Phoenix.LiveView.Rendered.t()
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

  @spec selection_checkbox(map()) :: Phoenix.LiveView.Rendered.t()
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

  @doc """
  Lets users show and hide table columns. The form sends `on_change` with
  `columns`, the list of visible keys. Pass the hidden keys to `data_table`.
  Use `hidden_columns/2` to turn the params into the hidden keys.
  """
  attr(:id, :string, required: true)
  attr(:columns, :list, required: true, doc: "`{label, key}` tuples.")
  attr(:hidden, :list, default: [])

  attr(:on_change, :string,
    required: true,
    doc: "Sends checked keys in `columns[]`. Ignore the empty value from the hidden input."
  )

  attr(:label, :string, default: "Columns")
  attr(:class, :any, default: nil)

  @spec column_menu(map()) :: Phoenix.LiveView.Rendered.t()
  def column_menu(assigns) do
    ~H"""
    <Jidoka.UI.Navigation.popover
      id={@id}
      title={@label}
      class={["jidoka-column-menu", @class]}
      trigger_attrs={%{"data-variant" => "secondary"}}
    >
      <:trigger>{@label}</:trigger>
      <form phx-change={@on_change}>
        <fieldset class="jidoka-fieldset">
          <legend class="jidoka-visually-hidden">{@label}</legend>
          <input type="hidden" name="columns[]" value="" />
          <label :for={{label, key} <- @columns} class="jidoka-field__choice">
            <input type="checkbox" name="columns[]" value={key} checked={key not in @hidden} />
            {label}
          </label>
        </fieldset>
      </form>
    </Jidoka.UI.Navigation.popover>
    """
  end

  @doc """
  Returns the column keys to hide from `column_menu/1` change params.
  The form always sends an empty entry so that no checked box still sends
  `columns`. This function drops it.
  """
  @spec hidden_columns([String.t()], map()) :: [String.t()]
  def hidden_columns(keys, %{"columns" => visible}) when is_list(visible) do
    visible = Enum.reject(visible, &(&1 == ""))
    Enum.reject(keys, &(&1 in visible))
  end

  def hidden_columns(keys, _params), do: keys

  @doc """
  Shows an inline menu of row actions. Each `<:item>` sends `on_select` with
  the row `id` and the item `value`. Name the row in `label`.
  """
  attr(:id, :string, required: true)
  attr(:label, :string, required: true, doc: ~s|Such as "Actions for run 42".|)
  attr(:row_id, :string, required: true)

  attr(:on_select, :string,
    required: true,
    doc: "Sends the row `id` and the selected action as `value`."
  )

  slot :item, required: true do
    attr(:value, :string, required: true)
    attr(:danger, :boolean)
    attr(:disabled, :boolean)
  end

  @spec row_menu(map()) :: Phoenix.LiveView.Rendered.t()
  def row_menu(assigns) do
    ~H"""
    <Jidoka.UI.Chelekom.Menu.menu
      id={@id}
      align="end"
      trigger_class="jidoka-button jidoka-icon-button"
      popup_class="jidoka-menu"
      data-jidoka-row-menu
    >
      <:trigger>
        <span class="jidoka-visually-hidden">{@label}</span>
        <Jidoka.UI.Icon.icon name="more" />
      </:trigger>
      <Jidoka.UI.Chelekom.Menu.menu_item
        :for={item <- @item}
        disabled={item[:disabled] || false}
        class="jidoka-menu__item"
        data-danger={item[:danger] && "true"}
        phx-click={@on_select}
        phx-value-id={@row_id}
        phx-value-value={item.value}
        {%{value: item.value}}
      >
        {render_slot(item)}
      </Jidoka.UI.Chelekom.Menu.menu_item>
    </Jidoka.UI.Chelekom.Menu.menu>
    """
  end
end
