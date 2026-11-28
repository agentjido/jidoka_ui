defmodule JidokaUIStorybook.CollectionToolsStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.{Dialog, Drawer, Tabs}
  alias Phoenix.LiveView.JS

  @records [
    %{
      id: "agent",
      name: "Agent release review",
      category: "release",
      state: "ready",
      date: ~D[2026-11-21]
    },
    %{
      id: "docs",
      name: "Documentation checks",
      category: "release",
      state: "complete",
      date: ~D[2026-11-22]
    },
    %{
      id: "storage",
      name: "Storage recovery",
      category: "operations",
      state: "warning",
      date: ~D[2026-11-23]
    },
    %{
      id: "queue",
      name: "Review queue audit",
      category: "operations",
      state: "complete",
      date: ~D[2026-11-24]
    },
    %{
      id: "runner",
      name: "Runner access",
      category: "operations",
      state: "ready",
      date: ~D[2026-11-25]
    },
    %{
      id: "package",
      name: "Package checks",
      category: "release",
      state: "warning",
      date: ~D[2026-11-26]
    },
    %{
      id: "sync",
      name: "Case sync review",
      category: "operations",
      state: "ready",
      date: ~D[2026-11-27]
    },
    %{
      id: "catalog",
      name: "Catalog update",
      category: "release",
      state: "complete",
      date: ~D[2026-11-28]
    }
  ]
  @users [
    %{
      id: "sam",
      name: "Sam Lee",
      category: "release",
      state: "ready",
      role: "Reviewer",
      date: ~D[2026-11-27]
    },
    %{
      id: "jo",
      name: "Jo Patel",
      category: "operations",
      state: "warning",
      role: "Operator",
      date: ~D[2026-11-24]
    },
    %{
      id: "alex",
      name: "Alex Morgan",
      category: "operations",
      state: "complete",
      role: "Observer",
      date: ~D[2026-11-25]
    }
  ]
  @collections [{"Operations records", "operations"}, {"Workspace users", "users"}]
  @categories [{"All categories", ""}, {"Release", "release"}, {"Operations", "operations"}]
  @sources [{"Any source", ""}, {"Runner", "runner"}, {"Manual review", "manual"}]
  @details %{
    "agent" => {"runner", 35},
    "docs" => {"manual", 50},
    "storage" => {"runner", 90},
    "queue" => {"manual", 70},
    "runner" => {"manual", 20},
    "package" => {"runner", 45},
    "sync" => {"runner", 25},
    "catalog" => {"manual", 15},
    "sam" => {"manual", 10},
    "jo" => {"runner", 30},
    "alex" => {"manual", 5}
  }
  @states [
    {"All records", ""},
    {"Ready", "ready"},
    {"Warning", "warning"},
    {"Complete", "complete"}
  ]
  @columns [{"Name", "name"}, {"Date", "date"}, {"Category", "category"}, {"Status", "state"}]
  @default_columns Enum.map(@columns, &elem(&1, 1))
  @displays [{"Table", "table"}, {"Expandable", "expanded"}, {"Compact list", "compact"}]
  @page_sizes [{"3 records", "3"}, {"6 records", "6"}]
  @default_filters %{
    "search" => "",
    "category" => "",
    "state" => "",
    "source" => "",
    "warning_only" => "false",
    "duration" => "",
    "dates" => %{}
  }

  def doc,
    do: "Filter and sort an operations stream, change the page size, and request a sample export."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    socket =
      assign(socket,
        filters: @default_filters,
        page: 1,
        page_size: 3,
        sort: {"date", "descending"},
        collection: "operations",
        display: "table",
        column_order: @default_columns,
        hidden_columns: [],
        saved_columns: nil,
        selected: MapSet.new(),
        expanded: MapSet.new(),
        column_notice: nil,
        selection_notice: nil,
        export: nil,
        filter_surface: nil,
        closed_surface: nil,
        facet_draft: @default_filters,
        facet_version: 0,
        facet_tab: "type",
        facet_error: []
      )

    {:ok, stream_results(socket)}
  end

  @impl Phoenix.LiveView
  def handle_event("collection-query", %{"query" => %{"search" => search}}, socket)
      when is_binary(search),
      do: {:noreply, apply_filters(socket, %{"search" => search})}

  def handle_event("collection-tabs", %{"state" => state}, socket)
      when state in ["", "ready", "warning", "complete"],
      do: {:noreply, apply_filters(socket, %{"state" => state})}

  def handle_event("collection-facets", %{"facets" => facets}, socket) when is_map(facets),
    do: {:noreply, apply_filters(socket, allowed_facets(facets))}

  def handle_event("collection-drawer", %{"open" => open}, socket) when is_boolean(open),
    do: {:noreply, filter_surface(socket, "drawer", open)}

  def handle_event("collection-dialog", %{"open" => open}, socket) when is_boolean(open),
    do: {:noreply, filter_surface(socket, "dialog", open)}

  def handle_event(
        "collection-facet-tab",
        %{"value" => tab},
        %{assigns: %{filter_surface: "dialog"}} = socket
      )
      when tab in ~w(type range),
      do: {:noreply, assign(socket, :facet_tab, tab)}

  def handle_event(
        "collection-draft",
        %{"facets" => facets},
        %{assigns: %{filter_surface: surface}} = socket
      )
      when is_map(facets) and not is_nil(surface) do
    draft = Map.merge(socket.assigns.facet_draft, allowed_facets(facets))
    {:noreply, assign(socket, facet_draft: draft, facet_error: date_errors(draft["dates"]))}
  end

  def handle_event(
        "collection-apply",
        %{"facets" => facets},
        %{assigns: %{filter_surface: surface}} = socket
      )
      when is_map(facets) and not is_nil(surface) do
    draft = Map.merge(socket.assigns.facet_draft, allowed_facets(facets))

    case date_errors(draft["dates"]) do
      [] ->
        {:noreply,
         socket |> assign(filter_surface: nil, closed_surface: surface) |> apply_filters(draft)}

      errors ->
        {:noreply, assign(socket, facet_error: errors, facet_draft: draft)}
    end
  end

  def handle_event("collection-clear", _, socket),
    do: {:noreply, apply_filters(socket, @default_filters)}

  def handle_event("collection-sort", %{"column" => column}, socket)
      when column in ~w(name date) do
    direction =
      if socket.assigns.sort == {column, "ascending"}, do: "descending", else: "ascending"

    {:noreply, socket |> assign(sort: {column, direction}, page: 1) |> stream_results()}
  end

  def handle_event("collection-display", %{"display" => mode}, socket)
      when mode in ~w(table expanded compact),
      do: {:noreply, socket |> assign(:display, mode) |> stream_results()}

  def handle_event("collection-data", %{"collection" => collection}, socket)
      when collection in ~w(operations users) do
    {:noreply,
     socket
     |> assign(collection: collection, export: nil)
     |> apply_filters(@default_filters)}
  end

  def handle_event("select-record", %{"id" => id}, socket) do
    if MapSet.member?(socket.assigns.page_ids, id) do
      {:noreply, socket |> update(:selected, &toggle_member(&1, id)) |> stream_results()}
    else
      {:noreply, socket}
    end
  end

  def handle_event("select-visible", _, socket) do
    %{selected: selected, page_ids: page_ids} = socket.assigns

    selected =
      if MapSet.subset?(page_ids, selected),
        do: MapSet.difference(selected, page_ids),
        else: MapSet.union(selected, page_ids)

    {:noreply, socket |> assign(:selected, selected) |> stream_results()}
  end

  def handle_event("clear-selection", _, socket),
    do:
      {:noreply,
       socket |> assign(selected: MapSet.new(), selection_notice: nil) |> stream_results()}

  def handle_event("preview-selection", _, socket) do
    {:noreply, assign(socket, :selection_notice, MapSet.size(socket.assigns.selected))}
  end

  def handle_event("expand-record", %{"id" => id}, socket) do
    if MapSet.member?(socket.assigns.page_ids, id) do
      {:noreply, socket |> update(:expanded, &toggle_member(&1, id)) |> stream_results()}
    else
      {:noreply, socket}
    end
  end

  def handle_event("toggle-column", %{"id" => id}, socket)
      when id in @default_columns and id != "name" do
    hidden = socket.assigns.hidden_columns
    hidden = if id in hidden, do: List.delete(hidden, id), else: [id | hidden]
    {:noreply, socket |> assign(hidden_columns: hidden, column_notice: nil) |> stream_results()}
  end

  def handle_event("move-column", %{"id" => id, "direction" => direction}, socket)
      when direction in ~w(up down) and id in @default_columns do
    order = socket.assigns.column_order
    index = Enum.find_index(order, &(&1 == id))
    offset = if direction == "up", do: -1, else: 1
    position = min(max(index + offset, 0), length(order) - 1)
    order = order |> List.delete(id) |> List.insert_at(position, id)
    {:noreply, socket |> assign(column_order: order, column_notice: nil) |> stream_results()}
  end

  def handle_event(
        "drop-column",
        %{"id" => id, "target_id" => target, "placement" => placement},
        socket
      )
      when placement in ~w(before after) and id in @default_columns and
             target in @default_columns and id != target do
    order = List.delete(socket.assigns.column_order, id)
    index = Enum.find_index(order, &(&1 == target))
    position = if placement == "after", do: index + 1, else: index

    {:noreply,
     socket
     |> assign(column_order: List.insert_at(order, position, id), column_notice: nil)
     |> stream_results()}
  end

  def handle_event("save-columns", _, socket) do
    %{column_order: order, hidden_columns: hidden} = socket.assigns
    {:noreply, assign(socket, saved_columns: {order, hidden}, column_notice: "Columns saved.")}
  end

  def handle_event("restore-columns", _, %{assigns: %{saved_columns: {order, hidden}}} = socket) do
    {:noreply,
     socket
     |> assign(
       column_order: order,
       hidden_columns: hidden,
       column_notice: "Saved columns restored."
     )
     |> stream_results()}
  end

  def handle_event("collection-page", %{"page" => page}, socket) when is_integer(page),
    do: {:noreply, socket |> assign(:page, page) |> stream_results()}

  def handle_event("collection-page-size", %{"page_size" => size}, socket) when size in ~w(3 6),
    do:
      {:noreply,
       socket |> assign(page: 1, page_size: String.to_integer(size)) |> stream_results()}

  def handle_event("collection-export", _, %{assigns: %{export: nil, total: total}} = socket)
      when total > 0 do
    request = make_ref()
    Process.send_after(self(), {:collection_export_ready, request, total}, 850)
    {:noreply, assign(socket, :export, {:pending, request})}
  end

  def handle_event("collection-export", _, %{assigns: %{export: {:ready, _}}} = socket),
    do: handle_event("collection-export", %{}, assign(socket, :export, nil))

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_info(
        {:collection_export_ready, request, count},
        %{assigns: %{export: {:pending, request}}} = socket
      ),
      do: {:noreply, assign(socket, :export, {:ready, count})}

  def handle_info({:collection_export_ready, _, _}, socket), do: {:noreply, socket}

  defp apply_filters(socket, change) do
    socket
    |> update(:filters, &Map.merge(&1, change))
    |> assign(page: 1, selection_notice: nil)
    |> stream_results()
  end

  defp filter_surface(socket, surface, true) do
    socket
    |> assign(filter_surface: surface, closed_surface: nil)
    |> reset_facet_draft()
  end

  defp filter_surface(%{assigns: %{filter_surface: surface}} = socket, surface, false),
    do: socket |> assign(:filter_surface, nil) |> reset_facet_draft()

  defp filter_surface(socket, _, false), do: socket

  defp reset_facet_draft(socket) do
    socket
    |> assign(
      facet_draft: socket.assigns.filters,
      facet_error: socket.assigns.date_error,
      facet_tab: "type"
    )
    |> update(:facet_version, &(&1 + 1))
  end

  defp allowed_facets(params) do
    for {key, value} <- params, allowed_facet?(key, value), into: %{}, do: {key, value}
  end

  defp allowed_facet?("search", value), do: is_binary(value)
  defp allowed_facet?("category", value), do: Enum.any?(@categories, &(elem(&1, 1) == value))
  defp allowed_facet?("state", value), do: Enum.any?(@states, &(elem(&1, 1) == value))
  defp allowed_facet?("source", value), do: Enum.any?(@sources, &(elem(&1, 1) == value))
  defp allowed_facet?("warning_only", value), do: value in ~w(true false)
  defp allowed_facet?("duration", value), do: value == "" || parse_duration(value) != nil
  defp allowed_facet?("dates", value), do: is_map(value)
  defp allowed_facet?(_, _), do: false

  defp date_errors(dates) do
    from = parse_date(dates["start"])
    to = parse_date(dates["end"])

    if from && to && Date.after?(from, to),
      do: ["End date must be on or after the start date."],
      else: []
  end

  defp parse_duration(value) when is_binary(value) do
    case Integer.parse(value) do
      {minutes, ""} when minutes in 0..120 -> minutes
      _ -> nil
    end
  end

  defp parse_duration(_), do: nil

  defp stream_results(socket) do
    %{filters: filters, sort: {column, direction}, page_size: size, page: page} = socket.assigns
    query = filters["search"] |> String.trim() |> String.downcase()
    from = parse_date(filters["dates"]["start"])
    to = parse_date(filters["dates"]["end"])
    date_error = date_errors(filters["dates"])
    max_duration = parse_duration(filters["duration"])

    entries = if socket.assigns.collection == "users", do: @users, else: @records

    records =
      entries
      |> Enum.filter(fn record ->
        {source, duration} = Map.fetch!(@details, record.id)

        String.contains?(String.downcase(record.name), query) &&
          filters["category"] in ["", record.category] &&
          filters["state"] in ["", record.state] &&
          filters["source"] in ["", source] &&
          (filters["warning_only"] == "false" || record.state == "warning") &&
          (is_nil(max_duration) || duration <= max_duration) &&
          (date_error != [] || is_nil(from) || !Date.before?(record.date, from)) &&
          (date_error != [] || is_nil(to) || !Date.after?(record.date, to))
      end)
      |> sort_records(column, direction)

    total = length(records)
    pages = max(ceil(total / size), 1)
    page = min(max(page, 1), pages)
    offset = (page - 1) * size
    page_rows = Enum.slice(records, offset, size)
    result_ids = MapSet.new(records, & &1.id)
    page_ids = MapSet.new(page_rows, & &1.id)
    selected = MapSet.intersection(socket.assigns.selected, result_ids)

    socket
    |> assign(
      filter_count: active_filter_count(filters),
      page: page,
      pages: pages,
      total: total,
      page_ids: page_ids,
      selected: selected,
      page_selected: MapSet.size(MapSet.intersection(selected, page_ids)),
      expanded: MapSet.intersection(socket.assigns.expanded, result_ids),
      first: if(total > 0, do: offset + 1, else: 0),
      last: min(offset + size, total),
      date_error: date_error
    )
    |> stream(:records, page_rows, reset: true)
  end

  defp toggle_member(values, id) do
    if MapSet.member?(values, id), do: MapSet.delete(values, id), else: MapSet.put(values, id)
  end

  defp sort_records(records, "name", direction),
    do: Enum.sort_by(records, & &1.name, order(direction))

  defp sort_records(records, "date", direction),
    do: Enum.sort_by(records, & &1.date, {order(direction), Date})

  defp order("ascending"), do: :asc
  defp order("descending"), do: :desc

  defp parse_date(value) when is_binary(value) do
    case Date.from_iso8601(value) do
      {:ok, date} -> date
      _ -> nil
    end
  end

  defp parse_date(_), do: nil

  defp active_filter_count(filters) do
    [
      String.trim(filters["search"]) != "",
      filters["category"] != "",
      filters["state"] != "",
      filters["source"] != "",
      filters["warning_only"] == "true",
      filters["duration"] != "",
      parse_date(filters["dates"]["start"]) != nil || parse_date(filters["dates"]["end"]) != nil
    ]
    |> Enum.count(& &1)
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    collection_label =
      Enum.find_value(@collections, fn {label, id} -> if id == assigns.collection, do: label end)

    columns =
      if assigns.collection == "users",
        do: [
          {"Name", "name"},
          {"Last reviewed", "date"},
          {"Team", "category"},
          {"Review status", "state"}
        ],
        else: @columns

    labels = Map.new(columns, fn {label, id} -> {id, label} end)

    assigns =
      assign(assigns,
        states: @states,
        collections: @collections,
        collection_label: collection_label,
        columns: for(id <- assigns.column_order, do: {Map.fetch!(labels, id), id}),
        displays: @displays,
        page_sizes: @page_sizes
      )

    ~H"""
    <section class="jidoka-preview jidoka-stack" id="collection-tools-example">
      <UI.Layout.page_header
        title={@collection_label}
        description="Search, apply filters, and prepare the current results for export."
      />
      <UI.Layout.panel title="Collection controls">
        <div class="jidoka-stack">
          <UI.Layout.toolbar>
            <form id="operations-query" phx-change="collection-query" phx-submit="collection-query">
              <UI.Field.input
                id="operations-query-text"
                name="query[search]"
                label="Search records"
                type="search"
                value={@filters["search"]}
              />
            </form>
            <UI.Navigation.popover id="operations-table-actions" title="Table actions">
              <:trigger>Table actions</:trigger>
              <UI.Button.button
                type="button"
                variant="secondary"
                phx-click="collection-export"
                disabled={@total == 0 || match?({:pending, _}, @export)}
              >Request sample export</UI.Button.button>
            </UI.Navigation.popover>
            <Drawer.drawer
              id="operations-facet-drawer"
              open={@filter_surface == "drawer"}
              on_open_change="collection-drawer"
              trigger_class="jidoka-button"
            >
              <:trigger>Filter drawer</:trigger>
              <:title>Filter operations records</:title>
              <.facet_form
                id={"drawer-facets-#{@facet_version}"}
                mode="drawer"
                focus={@filter_surface == "drawer"}
                values={@facet_draft}
                errors={@facet_error}
              />
            </Drawer.drawer>
            <Dialog.dialog
              id="operations-facet-dialog"
              open={@filter_surface == "dialog"}
              on_open_change="collection-dialog"
              trigger_class="jidoka-button"
              class="jidoka-chat-panel"
              data-side="center"
            >
              <:trigger>Filter dialog</:trigger>
              <:title>Advanced filters</:title>
              <.facet_form
                id={"dialog-facets-#{@facet_version}"}
                mode="dialog"
                focus={@filter_surface == "dialog"}
                tab={@facet_tab}
                values={@facet_draft}
                errors={@facet_error}
              />
            </Dialog.dialog>
            <span
              :if={@closed_surface}
              id={"operations-facet-return-#{@facet_version}"}
              phx-mounted={JS.focus(to: "#operations-facet-#{@closed_surface} > [data-part=trigger]")}
              hidden
            />
            <UI.Badge.badge tone="neutral" id="operations-active-filters">
              {@filter_count} active {if @filter_count == 1, do: "filter", else: "filters"}
            </UI.Badge.badge>
          </UI.Layout.toolbar>
          <form id="operations-status-tabs" phx-change="collection-tabs">
            <UI.Controls.segmented_control
              id="operations-status"
              name="state"
              label="Record status"
              value={@filters["state"]}
              options={@states}
            />
          </form>
          <UI.Layout.toolbar>
            <form id="operations-collection-form" phx-change="collection-data">
              <UI.Field.input
                id="operations-collection"
                type="select"
                name="collection"
                label="Collection"
                value={@collection}
                options={@collections}
              />
            </form>
            <form id="operations-display-form" phx-change="collection-display">
              <UI.Field.input
                id="operations-display"
                type="select"
                name="display"
                label="Display"
                value={@display}
                options={@displays}
              />
            </form>
            <UI.Navigation.popover
              :if={@display != "compact"}
              id="operations-column-preferences"
              title="Table columns"
            >
              <:trigger>Columns</:trigger>
              <div class="jidoka-stack">
                <UI.Collection.reorder_list
                  id="operations-column-order"
                  label="Column order"
                  on_move="move-column"
                  on_drop="drop-column"
                >
                  <:item :for={{label, column} <- @columns} id={column} label={label}>
                    <label>
                      <input
                        id={"operations-column-#{column}"}
                        type="checkbox"
                        checked={column not in @hidden_columns}
                        disabled={column == "name"}
                        phx-click="toggle-column"
                        phx-value-id={column}
                      />
                      {label}
                    </label>
                  </:item>
                </UI.Collection.reorder_list>
                <div class="jidoka-actions">
                  <UI.Button.button type="button" variant="secondary" phx-click="save-columns">
                    Save columns
                  </UI.Button.button>
                  <UI.Button.button
                    type="button"
                    variant="quiet"
                    phx-click="restore-columns"
                    disabled={@saved_columns == nil}
                  >Restore saved columns</UI.Button.button>
                </div>
                <p :if={@column_notice} role="status">{@column_notice}</p>
              </div>
            </UI.Navigation.popover>
          </UI.Layout.toolbar>
          <UI.Navigation.disclosure id="operations-facets" phx-mounted={JS.ignore_attributes("open")}>
            <:summary>Extra filters</:summary>
            <.facet_form
              id="operations-facet-form"
              mode="inline"
              values={@filters}
              errors={@date_error}
            />
          </UI.Navigation.disclosure>

          <UI.Feedback.empty_state
            :if={@total == 0}
            title="No matching records"
            description="Clear a filter or try a different phrase."
          >
            <:actions>
              <UI.Button.button type="button" variant="secondary" phx-click="collection-clear">
                Clear filters
              </UI.Button.button>
            </:actions>
          </UI.Feedback.empty_state>
          <UI.Table.data_table
            :if={@total > 0 && @display != "compact"}
            label={@collection_label}
            rows={@streams.records}
            stream_id="operations-stream"
            on_sort="collection-sort"
            row_selected={fn record -> MapSet.member?(@selected, record.id) end}
          >
            <:select_all>
              <UI.Table.selection_checkbox
                id="operations-select-visible"
                label="Select records on this page"
                phx-click="select-visible"
                checked={@page_selected > 0 && @page_selected == MapSet.size(@page_ids)}
                mixed={@page_selected > 0 && @page_selected < MapSet.size(@page_ids)}
              />
            </:select_all>
            <:selection :let={{id, record}}>
              <.record_checkbox id={id <> "-select"} record={record} selected={@selected} />
            </:selection>
            <:col
              :let={{_id, record}}
              :for={{label, column} <- @columns}
              :if={column not in @hidden_columns}
              label={label}
              row_header={column == "name"}
              sort_key={if column in ["name", "date"], do: column}
              sort_direction={if elem(@sort, 0) == column, do: elem(@sort, 1)}
            >
              <%= case column do %>
                <% "name" -> %>
                  {record.name}
                  <span :if={Map.has_key?(record, :role)} class="jidoka-field__help">
                    {record.role}
                  </span>
                  <.record_details
                    :if={@display == "expanded"}
                    record={record}
                    expanded={@expanded}
                  />
                <% "date" -> %>
                  <time datetime={Date.to_iso8601(record.date)}>{record.date}</time>
                <% "category" -> %>
                  {String.capitalize(record.category)}
                <% "state" -> %>
                  <UI.Feedback.status_indicator state={record.state} />
              <% end %>
            </:col>
          </UI.Table.data_table>
          <UI.Data.record_list
            :if={@total > 0 && @display == "compact"}
            id="operations-compact-stream"
            aria-label={"Compact #{String.downcase(@collection_label)}"}
            phx-update="stream"
          >
            <UI.Data.record_row :for={{id, record} <- @streams.records} id={id}>
              <:title>{record.name}</:title>
              <:meta>
                <span :if={Map.has_key?(record, :role)}>{record.role} ·</span>
                {String.capitalize(record.category)} ·
                <time datetime={Date.to_iso8601(record.date)}>{record.date}</time>
              </:meta>
              <UI.Feedback.status_indicator state={record.state} />
              <:actions>
                <.record_checkbox id={id <> "-select"} record={record} selected={@selected} />
              </:actions>
            </UI.Data.record_row>
          </UI.Data.record_list>
          <UI.Collection.bulk_action_bar
            id="operations-selection"
            count={MapSet.size(@selected)}
            visible={@page_selected}
          >
            <UI.Button.button
              type="button"
              variant="quiet"
              phx-click="clear-selection"
              disabled={MapSet.size(@selected) == 0}
            >Clear selection</UI.Button.button>
            <UI.Button.button
              type="button"
              variant="secondary"
              phx-click="preview-selection"
              disabled={MapSet.size(@selected) == 0}
            >Preview selection</UI.Button.button>
          </UI.Collection.bulk_action_bar>
          <p :if={@selection_notice} id="operations-selection-notice" role="status">
            Review requested for {@selection_notice} {if @selection_notice == 1,
              do: "record",
              else: "records"}.
          </p>

          <UI.Layout.toolbar id="operations-footer">
            <p role="status">
              Showing {if @first == @last, do: @first, else: "#{@first}–#{@last}"} of {@total} {if @total ==
                                                                                                     1,
                                                                                                   do:
                                                                                                     "record",
                                                                                                   else:
                                                                                                     "records"}.
            </p>
            <form id="operations-page-size-form" phx-change="collection-page-size">
              <UI.Field.input
                id="operations-page-size"
                type="select"
                name="page_size"
                label="Page size"
                value={to_string(@page_size)}
                options={@page_sizes}
              />
            </form>
            <UI.Navigation.pagination
              id="operations-pages"
              label="Operations record pages"
              page={@page}
              total={@pages}
              on_select="collection-page"
            />
          </UI.Layout.toolbar>
          <%= case @export do %>
            <% {:pending, _} -> %>
              <UI.Feedback.progress id="operations-export" label="Preparing sample export" />
            <% {:ready, count} -> %>
              <p id="operations-export-ready" role="status">
                Sample export ready for {count} {if count == 1, do: "record", else: "records"}.
              </p>
            <% nil -> %>
          <% end %>
        </div>
      </UI.Layout.panel>
    </section>
    """
  end

  attr :id, :string, required: true
  attr :record, :map, required: true
  attr :selected, :any, required: true

  defp record_checkbox(assigns) do
    ~H"""
    <UI.Table.selection_checkbox
      id={@id}
      label={"Select " <> @record.name}
      checked={MapSet.member?(@selected, @record.id)}
      phx-click="select-record"
      phx-value-id={@record.id}
    />
    """
  end

  attr :record, :map, required: true
  attr :expanded, :any, required: true

  defp record_details(assigns) do
    {source, duration} = Map.fetch!(@details, assigns.record.id)

    assigns =
      assign(assigns,
        source: if(source == "runner", do: "Runner", else: "Manual review"),
        duration: duration,
        open: MapSet.member?(assigns.expanded, assigns.record.id)
      )

    ~H"""
    <UI.Button.button
      type="button"
      variant="quiet"
      aria-label={"#{if @open, do: "Hide", else: "Show"} details for #{@record.name}"}
      aria-expanded={to_string(@open)}
      aria-controls={"operations-details-#{@record.id}"}
      phx-click="expand-record"
      phx-value-id={@record.id}
    >{if @open, do: "Hide details", else: "Show details"}</UI.Button.button>
    <div id={"operations-details-#{@record.id}"} hidden={!@open}>
      <UI.Data.facts>
        <:item label="Source">{@source}</:item>
        <:item label="Duration">{@duration} min</:item>
      </UI.Data.facts>
    </div>
    """
  end

  attr :id, :string, required: true
  attr :mode, :string, values: ~w(inline drawer dialog), required: true
  attr :values, :map, required: true
  attr :errors, :list, required: true
  attr :focus, :boolean, default: false
  attr :tab, :string, default: "type"

  defp facet_form(assigns) do
    ~H"""
    <form
      id={@id}
      phx-change={if @mode == "inline", do: "collection-facets", else: "collection-draft"}
      phx-submit={if @mode == "inline", do: "collection-facets", else: "collection-apply"}
      phx-mounted={if @focus, do: JS.focus(to: "##{@id}-keyword")}
      class="jidoka-stack"
    >
      <%= case @mode do %>
        <% "inline" -> %>
          <UI.Collection.filter_bar label="Extra filters" surface="inline">
            <.general_facets id={@id} values={@values} />
            <.range_facets id={@id} values={@values} errors={@errors} />
            <:actions>
              <UI.Button.button type="button" variant="quiet" phx-click="collection-clear">
                Clear filters
              </UI.Button.button>
            </:actions>
          </UI.Collection.filter_bar>
        <% "drawer" -> %>
          <.query_facets id={@id} values={@values} />
          <UI.Navigation.disclosure
            id={@id <> "-general"}
            open
            phx-mounted={JS.ignore_attributes("open")}
          >
            <:summary>Category and source</:summary>
            <.general_facets id={@id} values={@values} />
          </UI.Navigation.disclosure>
          <UI.Navigation.disclosure
            id={@id <> "-ranges"}
            open={@errors != []}
            phx-mounted={JS.ignore_attributes("open")}
          >
            <:summary>Dates and duration</:summary>
            <.range_facets id={@id} values={@values} errors={@errors} />
          </UI.Navigation.disclosure>
        <% "dialog" -> %>
          <.query_facets id={@id} values={@values} />
          <Tabs.tabs id={@id <> "-tabs"} value={@tab} on_change="collection-facet-tab">
            <:tab value="type">Category and source</:tab>
            <:tab value="range">Dates and duration</:tab>
            <:panel value="type"><.general_facets id={@id} values={@values} /></:panel>
            <:panel value="range">
              <.range_facets id={@id} values={@values} errors={@errors} />
            </:panel>
          </Tabs.tabs>
      <% end %>
      <div :if={@mode != "inline"} class="jidoka-actions">
        <UI.Button.button type="button" variant="secondary" data-close>Cancel</UI.Button.button>
        <UI.Button.button type="submit">Apply filters</UI.Button.button>
      </div>
      <p :if={@mode != "inline" && @errors != []} role="alert" class="jidoka-field__errors">
        Check the dates before you apply the filters.
      </p>
    </form>
    """
  end

  attr :id, :string, required: true
  attr :values, :map, required: true

  defp query_facets(assigns) do
    assigns = assign(assigns, :states, @states)

    ~H"""
    <UI.Layout.toolbar>
      <UI.Field.input
        id={@id <> "-keyword"}
        type="search"
        name="facets[search]"
        label="Keyword"
        value={@values["search"]}
      />
      <UI.Field.input
        id={@id <> "-status"}
        type="select"
        name="facets[state]"
        label="Status"
        value={@values["state"]}
        options={@states}
      />
    </UI.Layout.toolbar>
    """
  end

  attr :id, :string, required: true
  attr :values, :map, required: true

  defp general_facets(assigns) do
    assigns = assign(assigns, categories: @categories, sources: @sources)

    ~H"""
    <UI.Layout.toolbar>
      <UI.Field.input
        id={@id <> "-category"}
        name="facets[category]"
        type="select"
        label="Category"
        options={@categories}
        value={@values["category"]}
      />
      <UI.Field.input
        id={@id <> "-source"}
        name="facets[source]"
        type="select"
        label="Source"
        options={@sources}
        value={@values["source"]}
      />
      <UI.Field.input
        id={@id <> "-warnings"}
        name="facets[warning_only]"
        type="checkbox"
        label="Warnings only"
        checked={@values["warning_only"] == "true"}
      />
    </UI.Layout.toolbar>
    """
  end

  attr :id, :string, required: true
  attr :values, :map, required: true
  attr :errors, :list, required: true

  defp range_facets(assigns) do
    ~H"""
    <UI.Layout.toolbar>
      <UI.Field.date_range
        id={@id <> "-dates"}
        name="facets[dates]"
        label="Date range"
        start_value={@values["dates"]["start"]}
        end_value={@values["dates"]["end"]}
        end_errors={@errors}
      />
      <UI.Field.input
        id={@id <> "-duration"}
        name="facets[duration]"
        label="Maximum duration (minutes)"
        type="number"
        value={@values["duration"]}
        min="0"
        max="120"
      />
    </UI.Layout.toolbar>
    """
  end
end
