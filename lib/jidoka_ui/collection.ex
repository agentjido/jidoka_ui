defmodule Jidoka.UI.Collection do
  @moduledoc "Filters and selection controls for collections owned by the host."
  use Phoenix.Component

  alias Jidoka.UI.{Button, Field, Layout, Table}

  @doc """
  Shows a page of records with optional edit and paging controls.

  Pass a string-keyed page with label, rows, previous and next. Each row
  has an id, title and optional detail. The host selects the visible rows.
  """
  attr(:id, :string, required: true)
  attr(:page, :map, required: true)

  attr(:on_edit, :any,
    default: nil,
    doc: "Event with id, or a function from row ID to a JS command."
  )

  attr(:on_previous, :any, default: nil, doc: "Request the previous page.")
  attr(:on_next, :any, default: nil, doc: "Request the next page.")

  @spec record_page(map()) :: Phoenix.LiveView.Rendered.t()
  def record_page(assigns) do
    ~H"""
    <div class="jidoka-stack" id={@id}>
      <Table.data_table
        label={@page["label"]}
        rows={@page["rows"]}
        row_id={fn row -> @id <> "-row-" <> row["id"] end}
      >
        <:col :let={{_, row}} label="Title" row_header>{row["title"]}</:col>
        <:col :let={{_, row}} label="Details">{row["detail"]}</:col>
        <:action :let={{_, row}} :if={@on_edit} label="Action">
          <Button.button
            variant="quiet"
            aria-label={"Edit " <> row["title"]}
            phx-click={if is_function(@on_edit, 1), do: @on_edit.(row["id"]), else: @on_edit}
            phx-value-id={unless is_function(@on_edit, 1), do: row["id"]}
          >Edit</Button.button>
        </:action>
        <:empty_state>
          <p role="status">No records yet.</p>
        </:empty_state>
      </Table.data_table>
      <Layout.toolbar :if={@on_previous || @on_next} aria-label="Pages" role="group">
        <Button.button
          :if={@on_previous}
          variant="secondary"
          disabled={!@page["previous"]}
          phx-click={@on_previous}
        >Previous</Button.button>
        <Button.button
          :if={@on_next}
          variant="secondary"
          disabled={!@page["next"]}
          phx-click={@on_next}
        >Next</Button.button>
      </Layout.toolbar>
    </div>
    """
  end

  @doc "Reorders a list with move controls and optional pointer drag. The host owns the order."
  attr(:id, :string, required: true)
  attr(:label, :string, required: true)

  attr(:on_move, :string,
    required: true,
    doc: "Sends the item `id` and a `direction` of up or down."
  )

  attr(:on_drop, :string,
    default: nil,
    doc: "Enables drag and receives id, target_id, and placement (before or after)."
  )

  attr(:target, :any, default: nil)
  attr(:disabled, :boolean, default: false)
  attr(:up_label, :string, default: "Move up")
  attr(:down_label, :string, default: "Move down")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  slot :item, required: true do
    attr(:id, :string, required: true)
    attr(:label, :string, required: true)
  end

  @spec reorder_list(map()) :: Phoenix.LiveView.Rendered.t()
  def reorder_list(assigns) do
    assigns = assign(assigns, :last_index, length(assigns.item) - 1)

    ~H"""
    <ol
      id={@id}
      class={["jidoka-reorder-list", @class]}
      aria-label={@label}
      phx-hook={@on_drop && "JidokaReorder"}
      data-on-drop={@on_drop}
      data-drop-target={@target}
      {@rest}
    >
      <li
        :for={{item, index} <- Enum.with_index(@item)}
        id={@id <> "-item-" <> item.id}
        data-reorder-id={item.id}
      >
        <span
          :if={@on_drop && !@disabled}
          class="jidoka-reorder-list__grip"
          draggable="true"
          data-reorder-grip
          aria-hidden="true"
        >⠿</span>
        <div class="jidoka-reorder-list__item">
          {if item[:inner_block], do: render_slot(item), else: item.label}
        </div>
        <Button.group label={item.label}>
          <Button.button
            variant="quiet"
            aria-label={"#{@up_label} #{item.label}"}
            disabled={@disabled || index == 0}
            phx-click={@on_move}
            phx-target={@target}
            phx-value-id={item.id}
            phx-value-direction="up"
          >
            <span aria-hidden="true">↑</span>
          </Button.button>
          <Button.button
            variant="quiet"
            aria-label={"#{@down_label} #{item.label}"}
            disabled={@disabled || index == @last_index}
            phx-click={@on_move}
            phx-target={@target}
            phx-value-id={item.id}
            phx-value-direction="down"
          >
            <span aria-hidden="true">↓</span>
          </Button.button>
        </Button.group>
      </li>
    </ol>
    """
  end

  @doc "Groups filters and optional clear or submit actions. Wrap it in the host form."
  attr(:label, :string, default: "Filters")
  attr(:surface, :string, values: ~w(well inline), default: "well")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)
  slot(:actions)

  @spec filter_bar(map()) :: Phoenix.LiveView.Rendered.t()
  def filter_bar(assigns) do
    ~H"""
    <Layout.toolbar
      role="group"
      aria-label={@label}
      class={["jidoka-filter-bar", @class]}
      data-surface={@surface}
      {@rest}
    >
      {render_slot(@inner_block)}
      <div :if={@actions != []} class="jidoka-actions">{render_slot(@actions)}</div>
    </Layout.toolbar>
    """
  end

  @doc "Selects a saved view. The host receives the view ID as `view` and applies its filters."
  attr(:id, :string, required: true)

  attr(:views, :list,
    required: true,
    doc: "List of {label, ID} pairs for views the actor can use."
  )

  attr(:value, :string, default: nil)
  attr(:label, :string, default: "Saved view")
  attr(:prompt, :string, default: "Custom filters")

  attr(:on_select, :string,
    required: true,
    doc: "Sends the selected saved view in the `view` form field."
  )

  attr(:target, :any, default: nil)
  attr(:class, :any, default: nil)

  @spec saved_view_picker(map()) :: Phoenix.LiveView.Rendered.t()
  def saved_view_picker(assigns) do
    ~H"""
    <form id={@id} class={@class} phx-change={@on_select} phx-target={@target}>
      <Field.input
        id={@id <> "-view"}
        type="select"
        name="view"
        label={@label}
        prompt={@prompt}
        options={@views}
        value={@value}
        disabled={@views == []}
      />
    </form>
    """
  end

  @doc "Composes controls, results, and bulk actions. The host owns filters and selected record IDs."
  attr(:count, :integer, required: true)
  attr(:visible, :integer, default: nil)
  attr(:label, :string, default: "Records")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:filters, required: true)
  slot(:summary)
  slot(:inner_block, required: true)
  slot(:actions, required: true)

  @spec record_workbench(map()) :: Phoenix.LiveView.Rendered.t()
  def record_workbench(assigns) do
    ~H"""
    <section aria-label={@label} class={["jidoka-stack", @class]} {@rest}>
      {render_slot(@filters)}
      <p :if={@summary != []} class="jidoka-summary-text" role="status">{render_slot(@summary)}</p>
      {render_slot(@inner_block)}
      <.bulk_action_bar count={@count} visible={@visible}>
        {render_slot(@actions)}
      </.bulk_action_bar>
    </section>
    """
  end

  @doc "Announces the selection count, with an optional count for the current page."
  attr(:count, :integer, required: true)
  attr(:visible, :integer, default: nil)
  attr(:label, :string, default: "selected")
  attr(:class, :any, default: nil)
  attr(:rest, :global)

  @spec selection_summary(map()) :: Phoenix.LiveView.Rendered.t()
  def selection_summary(assigns) do
    ~H"""
    <span role="status" class={["jidoka-selection-summary", @class]} {@rest}>
      <strong>{@count}</strong> {@label}
      <span :if={@visible != nil}>({@visible} on this page)</span>
    </span>
    """
  end

  @doc "Groups bulk actions. Keep it mounted so changes in the selection can be announced."
  attr(:count, :integer, required: true)
  attr(:visible, :integer, default: nil)
  attr(:label, :string, default: "Bulk actions")
  attr(:class, :any, default: nil)
  attr(:rest, :global)
  slot(:inner_block, required: true)

  @spec bulk_action_bar(map()) :: Phoenix.LiveView.Rendered.t()
  def bulk_action_bar(assigns) do
    ~H"""
    <Layout.toolbar
      role="group"
      aria-label={@label}
      class={["jidoka-bulk-action-bar", @class]}
      {@rest}
    >
      <.selection_summary count={@count} visible={@visible} />
      <div class="jidoka-actions">{render_slot(@inner_block)}</div>
    </Layout.toolbar>
    """
  end
end
