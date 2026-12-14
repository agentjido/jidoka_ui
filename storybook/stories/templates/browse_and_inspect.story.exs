defmodule JidokaUIStorybook.BrowseAndInspectStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI

  alias Jidoka.UI.Chelekom.{
    Breadcrumb,
    Calendar,
    Menu,
    ScrollArea,
    Tabs,
    Tree,
    TreeSelect
  }

  alias JidokaUIStorybook.Catalog

  @cases [
    %{
      id: "sync",
      label: "Release sync",
      group: "release",
      state: "Needs review",
      kind: "Release log",
      path: "release/sync.log",
      date: ~D[2026-11-24],
      evidence: "The sync stopped before the index was published."
    },
    %{
      id: "pack",
      label: "Package build",
      group: "release",
      state: "Ready",
      kind: "Build report",
      path: "release/package-build.txt",
      date: ~D[2026-11-26],
      evidence: "The package and its checksums are available."
    },
    %{
      id: "jobs",
      label: "Queue recovery",
      group: "operations",
      state: "Complete",
      kind: "Worker log",
      path: "operations/queue-recovery.log",
      date: ~D[2026-11-25],
      evidence: "The worker recovered all three pending jobs."
    }
  ]
  @groups [%{value: "release", label: "Release"}, %{value: "operations", label: "Operations"}]

  def doc, do: "Filter cases and inspect evidence in a split workbench or a narrow-screen drawer."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       selected: hd(@cases),
       group: nil,
       groups: @groups,
       nodes: source_nodes(@cases),
       records: @cases,
       request: nil,
       source_state: "ready",
       month: ~D[2026-11-01],
       range: {nil, nil},
       drawer_open: false,
       form:
         to_form(
           %{
             "palette" => Jidoka.UI.Theme.default_palette(),
             "mode" => "light",
             "density" => "compact"
           },
           as: :appearance
         ),
       palettes: for({id, opts} <- Catalog.config(:themes), do: {opts[:name], to_string(id)})
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("appearance", %{"appearance" => values}, socket),
    do: {:noreply, assign(socket, :form, to_form(values, as: :appearance))}

  def handle_event("source", %{"values" => values}, socket),
    do: {:noreply, socket |> assign(:group, List.first(values)) |> filter()}

  def handle_event("month", %{"month" => month}, socket),
    do: {:noreply, assign(socket, :month, Date.from_iso8601!(month))}

  def handle_event("date", %{"date" => value}, socket) do
    date = Date.from_iso8601!(value)

    range =
      case socket.assigns.range do
        {%Date{} = start, nil} ->
          if Date.before?(date, start), do: {date, start}, else: {start, date}

        _ ->
          {date, nil}
      end

    {:noreply, socket |> assign(:range, range) |> filter()}
  end

  def handle_event("clear-filters", _, socket),
    do: {:noreply, socket |> assign(group: nil, range: {nil, nil}) |> filter()}

  def handle_event("inspect", %{"values" => [id]}, socket),
    do: {:noreply, inspect_source(socket, id)}

  def handle_event("retry-source", %{"id" => id}, socket),
    do: {:noreply, inspect_source(socket, id)}

  def handle_event("source-error", _, %{assigns: %{selected: %{}}} = socket),
    do: {:noreply, assign(socket, source_state: "error", request: nil)}

  def handle_event("drawer", %{"open" => open}, socket) when is_boolean(open),
    do: {:noreply, assign(socket, :drawer_open, open)}

  def handle_event(_, _, socket), do: {:noreply, socket}

  @impl Phoenix.LiveView
  def handle_async({:inspect, request}, result, %{assigns: %{request: request}} = socket) do
    state = if match?({:ok, :ready}, result), do: "ready", else: "error"
    {:noreply, assign(socket, source_state: state, request: nil)}
  end

  def handle_async({:inspect, _request}, _, socket), do: {:noreply, socket}

  defp inspect_source(socket, id) do
    case Enum.find(socket.assigns.records, &(&1.id == id)) do
      nil ->
        socket

      record ->
        request = make_ref()

        socket
        |> assign(selected: record, source_state: "loading", request: request)
        |> start_async({:inspect, request}, fn ->
          Process.sleep(350)
          :ready
        end)
    end
  end

  defp filter(socket) do
    %{group: group, range: {from, to}, selected: selected} = socket.assigns

    records =
      Enum.filter(@cases, fn record ->
        (is_nil(group) || record.group == group) &&
          (is_nil(from) || Date.compare(record.date, from) != :lt) &&
          (is_nil(to) || Date.compare(record.date, to) != :gt)
      end)

    socket = assign(socket, records: records, nodes: source_nodes(records))

    if selected && selected not in records do
      assign(socket, selected: nil, drawer_open: false, source_state: "ready", request: nil)
    else
      socket
    end
  end

  defp source_nodes(records) do
    for group <- @groups,
        entries = Enum.filter(records, &(&1.group == group.value)),
        entries != [] do
      %{
        value: group.value,
        label: group.label,
        selectable: false,
        children: Enum.map(entries, &%{value: &1.id, label: &1.label})
      }
    end
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="jidoka-preview jidoka-workbench-preview">
      <.form for={@form} id="workbench-appearance" phx-change="appearance">
        <UI.Collection.filter_bar label="Preview appearance">
          <UI.Field.input field={@form[:palette]} type="select" label="Palette" options={@palettes} />
          <UI.Field.input
            field={@form[:mode]}
            type="select"
            label="Color mode"
            options={~w(light dark system)}
          />
          <UI.Field.input
            field={@form[:density]}
            type="select"
            label="Density"
            options={~w(default compact)}
          />
        </UI.Collection.filter_bar>
      </.form>
      <UI.Theme.scope
        id="workbench-scope"
        palette={@form[:palette].value}
        mode={@form[:mode].value}
        density={@form[:density].value}
      >
        <UI.Layout.shell>
          <:brand><strong>Release desk</strong></:brand>
          <div class="jidoka-stack browse-workbench">
            <Breadcrumb.breadcrumb>
              <:item href="/storybook/start_here">Workbench</:item>
              <:item current>Cases</:item>
            </Breadcrumb.breadcrumb>
            <UI.Layout.page_header
              title="Cases"
              description="Filter cases and inspect the evidence for each one."
            />
            <UI.Collection.filter_bar label="Case filters">
              <TreeSelect.tree_select
                id="case-source-filter"
                placeholder="All sources"
                label={Enum.find_value(@groups, &(&1.value == @group && &1.label))}
              >
                <Tree.tree
                  id="case-sources"
                  aria_label="Case sources"
                  nodes={@groups}
                  selected={List.wrap(@group)}
                  on_select="source"
                />
              </TreeSelect.tree_select>
              <UI.Navigation.popover id="case-date-filter" title="Date range">
                <:trigger>Date range</:trigger>
                <Calendar.calendar
                  id="case-calendar"
                  mode="range"
                  month={@month}
                  value={@range}
                  on_select="date"
                  on_month_change="month"
                />
              </UI.Navigation.popover>
              <UI.Button.button variant="secondary" phx-click="clear-filters">Clear filters</UI.Button.button>
            </UI.Collection.filter_bar>
            <p :if={elem(@range, 0)} role="status">
              From {elem(@range, 0)}<span :if={elem(@range, 1)}> to {elem(@range, 1)}</span>
            </p>
            <UI.Sources.browser
              :let={detail_id}
              id="case-source-browser"
              nodes={@nodes}
              source={@selected}
              state={@source_state}
              message="The sample evidence service is unavailable."
              drawer_open={@drawer_open}
              on_drawer_change="drawer"
              on_select="inspect"
              on_retry="retry-source"
            >
              <.inspector id={detail_id} record={@selected} />
            </UI.Sources.browser>
            <UI.Button.button
              :if={@selected}
              variant="quiet"
              phx-click="source-error"
              disabled={@source_state == "loading"}
            >
              Simulate source error
            </UI.Button.button>
          </div>
        </UI.Layout.shell>
      </UI.Theme.scope>
    </div>
    """
  end

  attr(:id, :string, required: true)
  attr(:record, :map, default: nil)

  defp inspector(assigns) do
    ~H"""
    <div :if={@record} class="jidoka-stack">
      <Tabs.tabs id={@id <> "-tabs"} default_value="evidence">
        <:tab value="evidence">Evidence</:tab>
        <:tab value="record">Record</:tab>
        <:panel value="evidence">
          <ScrollArea.scroll_area id={@id <> "-scroll"} style="height: 6rem">
            <p>{@record.evidence}</p>
          </ScrollArea.scroll_area>
        </:panel>
        <:panel value="record">
          <p>{@record.state} · {@record.date}</p>
        </:panel>
      </Tabs.tabs>
      <Menu.menu id={@id <> "-menu"} trigger_class="jidoka-button">
        <:trigger>Record actions</:trigger>
        <Menu.menu_item phx-click="retry-source" phx-value-id={@record.id}>
          Refresh evidence
        </Menu.menu_item>
      </Menu.menu>
    </div>
    """
  end
end
