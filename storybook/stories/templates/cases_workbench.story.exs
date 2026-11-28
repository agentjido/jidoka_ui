defmodule JidokaUIStorybook.CasesWorkbenchStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Phoenix.LiveView.JS

  @cases [
    %{
      id: "ci",
      title: "Review failed CI checks",
      repo: "example/tooling",
      state: "current",
      ref: "ci-run-42"
    },
    %{
      id: "release",
      title: "Check release notes",
      repo: "example/runner",
      state: "stale",
      ref: "release-draft-15"
    },
    %{
      id: "audit",
      title: "Review package audit",
      repo: "example/tooling",
      state: "incomplete",
      ref: "audit-run-68"
    },
    %{
      id: "update",
      title: "Check dependency update",
      repo: "example/rules",
      state: "unknown",
      ref: "pull-request-12"
    },
    %{
      id: "docs",
      title: "Check generated docs",
      repo: "example/runner",
      state: "current",
      ref: "docs-build-23"
    }
  ]
  @page_size 2
  @empty_filters %{"search" => "", "state" => ""}
  @saved_views [
    {"All cases", "all", @empty_filters},
    {"Needs evidence", "needs-evidence", %{"search" => "", "state" => "incomplete"}},
    {"Current evidence", "current", %{"search" => "", "state" => "current"}}
  ]

  def doc,
    do:
      "Filter, sort, and select a paged LiveView stream. Inspect evidence and preview an action."

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(
        filters: @empty_filters,
        views: for({label, id, _} <- @saved_views, do: {label, id}),
        direction: "ascending",
        page: 1,
        selected: MapSet.new(),
        inspected: nil,
        preview: false,
        notice: nil,
        load_state: "ready"
      )
      |> refresh()

    {:ok, socket}
  end

  @impl Phoenix.LiveView
  def handle_event("filter", %{"filters" => filters}, socket) do
    {:noreply, apply_filters(socket, Map.take(filters, ["search", "state"]))}
  end

  def handle_event("choose-view", %{"view" => id}, socket) do
    case Enum.find(@saved_views, fn {_, view, _} -> view == id end) do
      {_, _, filters} -> {:noreply, apply_filters(socket, filters)}
      nil -> {:noreply, socket}
    end
  end

  def handle_event("clear-filters", _params, socket) do
    {:noreply, apply_filters(socket, @empty_filters)}
  end

  def handle_event("sort", %{"column" => "title"}, socket) do
    direction = if socket.assigns.direction == "ascending", do: "descending", else: "ascending"
    {:noreply, socket |> assign(direction: direction, page: 1) |> refresh()}
  end

  def handle_event("page", %{"page" => page}, socket) when is_integer(page) do
    {:noreply, socket |> assign(:page, page) |> refresh()}
  end

  def handle_event("select-row", %{"id" => id}, socket) do
    selected = socket.assigns.selected

    selected =
      if MapSet.member?(selected, id),
        do: MapSet.delete(selected, id),
        else: MapSet.put(selected, id)

    {:noreply, socket |> assign(:selected, selected) |> refresh()}
  end

  def handle_event("select-visible", _params, socket) do
    selected = socket.assigns.selected
    visible = socket.assigns.visible

    selected =
      if MapSet.subset?(visible, selected),
        do: MapSet.difference(selected, visible),
        else: MapSet.union(selected, visible)

    {:noreply, socket |> assign(:selected, selected) |> refresh()}
  end

  def handle_event("clear-selection", _params, socket) do
    {:noreply, socket |> assign(:selected, MapSet.new()) |> refresh()}
  end

  def handle_event("inspect", %{"id" => id}, socket) do
    {:noreply, assign(socket, :inspected, Enum.find(@cases, &(&1.id == id)))}
  end

  def handle_event("review", _params, socket) do
    {:noreply, assign(socket, preview: MapSet.size(socket.assigns.selected) > 0, notice: nil)}
  end

  def handle_event("dialog-change", %{"open" => open}, socket) when is_boolean(open) do
    {:noreply, assign(socket, :preview, open)}
  end

  def handle_event("confirm", _params, %{assigns: %{preview: true}} = socket) do
    notice = "Recorded a sample decision for #{socket.assigns.targets}."

    {:noreply,
     socket |> assign(preview: false, notice: notice, selected: MapSet.new()) |> refresh()}
  end

  def handle_event("load-state", %{"state" => state}, socket)
      when state in ~w(ready loading error) do
    {:noreply, assign(socket, :load_state, state)}
  end

  defp apply_filters(socket, filters) do
    socket
    |> assign(filters: filters, page: 1, preview: false, notice: nil)
    |> refresh()
  end

  defp refresh(socket) do
    %{filters: filters, direction: direction, page: requested_page, selected: selected} =
      socket.assigns

    query = filters |> Map.get("search", "") |> String.trim() |> String.downcase()
    state = Map.get(filters, "state", "")
    order = if direction == "ascending", do: :asc, else: :desc

    rows =
      @cases
      |> Enum.filter(fn row ->
        (state == "" or row.state == state) and
          String.contains?(String.downcase(row.title <> " " <> row.repo), query)
      end)
      |> Enum.sort_by(& &1.title, order)

    pages = max(1, ceil(length(rows) / @page_size))
    page = min(max(requested_page, 1), pages)
    page_rows = Enum.slice(rows, (page - 1) * @page_size, @page_size)
    visible = MapSet.new(page_rows, & &1.id)
    result_ids = MapSet.new(rows, & &1.id)
    selection = MapSet.intersection(selected, result_ids)
    inspected = socket.assigns.inspected

    active_view =
      Enum.find_value(@saved_views, fn {_, id, saved_filters} ->
        if filters == saved_filters, do: id
      end)

    socket
    |> assign(
      form: to_form(filters, as: :filters),
      active_view: active_view,
      inspected: if(inspected && MapSet.member?(result_ids, inspected.id), do: inspected),
      total: length(rows),
      page: page,
      pages: pages,
      visible: visible,
      selected: selection,
      selected_count: MapSet.size(selection),
      visible_count: MapSet.size(MapSet.intersection(visible, selection)),
      targets:
        @cases
        |> Enum.filter(&MapSet.member?(selection, &1.id))
        |> Enum.map_join(", ", &"#{&1.title} (#{&1.ref})")
    )
    |> stream(:cases, page_rows, reset: true)
  end

  defp case_filter_summary(filters, total) do
    search = String.trim(Map.get(filters, "search", ""))
    state = Map.get(filters, "state", "")

    [
      "#{total} #{if total == 1, do: "case", else: "cases"}",
      state != "" && "#{String.capitalize(state)} evidence",
      search != "" && "Search: #{search}"
    ]
    |> Enum.filter(& &1)
    |> Enum.join(" · ")
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <UI.Layout.shell id="cases-workbench" header_tone="contrast">
      <:brand><strong>Maintenance desk</strong></:brand>
      <UI.Layout.page_header
        title="Cases"
        description="Review case evidence and record a sample decision."
      />
      <UI.Navigation.disclosure
        variant="section"
        id="cases-evidence-coverage"
        summary_attrs={%{id: "cases-evidence-coverage-toggle"}}
      >
        <:summary>Evidence coverage · 1 stale, 1 incomplete, 1 unknown</:summary>
        <p>Open a case to find its evidence state and source reference.</p>
      </UI.Navigation.disclosure>
      <UI.Layout.split rail_label="Case evidence">
        <UI.Collection.record_workbench
          count={@selected_count}
          visible={@visible_count}
          label="Case records"
        >
          <:filters>
            <UI.Collection.saved_view_picker
              id="case-saved-view"
              views={@views}
              value={@active_view}
              on_select="choose-view"
            />
            <.form for={@form} id="case-filters" phx-change="filter" phx-submit="filter">
              <UI.Collection.filter_bar label="Case filters" surface="inline">
                <UI.Field.input
                  field={@form[:search]}
                  label="Search cases"
                  type="search"
                  phx-debounce="200"
                />
                <UI.Field.input
                  field={@form[:state]}
                  label="Evidence status"
                  type="select"
                  prompt="All statuses"
                  options={[
                    {"Current", "current"},
                    {"Stale", "stale"},
                    {"Incomplete", "incomplete"},
                    {"Unknown", "unknown"}
                  ]}
                />
                <:actions>
                  <UI.Button.button variant="quiet" phx-click="clear-filters">Clear filters</UI.Button.button>
                </:actions>
              </UI.Collection.filter_bar>
            </.form>
          </:filters>
          <:summary>
            {case_filter_summary(@filters, @total)}
          </:summary>
          <UI.Feedback.alert
            :if={@notice}
            id="case-notice"
            tone="success"
            urgency="polite"
            tabindex="-1"
            phx-mounted={JS.focus()}
          >
            {@notice}
          </UI.Feedback.alert>
          <UI.Feedback.workspace_state
            id="cases-results"
            state={if @load_state == "ready" and @total == 0, do: "empty", else: @load_state}
            title={if @load_state == "ready" and @total == 0, do: "No matching cases"}
          >
            <:actions>
              <UI.Button.button
                :if={@load_state == "error"}
                variant="secondary"
                phx-click="load-state"
                phx-value-state="ready"
              >Retry</UI.Button.button>
              <UI.Button.button
                :if={@load_state == "ready"}
                variant="secondary"
                phx-click="clear-filters"
              >Clear filters</UI.Button.button>
            </:actions>
            <UI.Table.table label="Review cases">
              <thead>
                <tr>
                  <th scope="col">
                    <UI.Table.selection_checkbox
                      id="cases-select-visible"
                      label="Select visible cases"
                      checked={@visible_count > 0 and @visible_count == MapSet.size(@visible)}
                      mixed={@visible_count > 0 and @visible_count < MapSet.size(@visible)}
                      phx-click="select-visible"
                    />
                  </th>
                  <UI.Table.sort_header
                    on_sort="sort"
                    sort_key="title"
                    control_id="cases-sort-title"
                    direction={@direction}
                  >
                    Case
                  </UI.Table.sort_header>
                  <th scope="col">Evidence</th>
                </tr>
              </thead>
              <tbody id="cases-stream" phx-update="stream">
                <tr
                  :for={{id, row} <- @streams.cases}
                  id={id}
                  data-selected={MapSet.member?(@selected, row.id)}
                >
                  <td>
                    <UI.Table.selection_checkbox
                      id={id <> "-select"}
                      label={"Select " <> row.title}
                      checked={MapSet.member?(@selected, row.id)}
                      phx-click="select-row"
                      phx-value-id={row.id}
                    />
                  </td>
                  <th scope="row">
                    <UI.Data.record_identity>
                      <:title>
                        <UI.Button.button
                          id={"inspect-#{row.id}"}
                          variant="quiet"
                          phx-click={
                            JS.push("inspect", value: %{id: row.id})
                            |> JS.focus(to: "#case-evidence-#{row.id}")
                          }
                        >{row.title}</UI.Button.button>
                      </:title>
                      <:meta>{row.repo}</:meta>
                    </UI.Data.record_identity>
                  </th>
                  <td><UI.Feedback.status_indicator state={row.state} /></td>
                </tr>
              </tbody>
            </UI.Table.table>
            <UI.Navigation.pagination
              id="case-pagination"
              label="Case pages"
              page={@page}
              total={@pages}
              on_select="page"
            />
          </UI.Feedback.workspace_state>
          <:actions>
            <UI.Button.button
              variant="quiet"
              disabled={@selected_count == 0}
              phx-click="clear-selection"
            >Clear selection</UI.Button.button>
            <UI.Button.button
              variant="secondary"
              id="review-selected"
              disabled={@selected_count == 0}
              phx-click="review"
            >Review selected</UI.Button.button>
          </:actions>
        </UI.Collection.record_workbench>
        <:rail>
          <UI.Review.evidence_panel>
            <p :if={!@inspected} class="jidoka-summary-text">Open a case to see its source.</p>
            <div :if={@inspected} class="jidoka-stack">
              <h3
                id={"case-evidence-#{@inspected.id}"}
                tabindex="-1"
                class="jidoka-case-evidence"
                phx-mounted={JS.focus()}
              >
                {@inspected.title}
              </h3>
              <UI.Feedback.status_indicator state={@inspected.state} />
              <UI.Data.facts>
                <:item label="Repository">{@inspected.repo}</:item>
                <:item label="Reference">{@inspected.ref}</:item>
              </UI.Data.facts>
              <UI.Layout.toolbar>
                <UI.Content.copy_button
                  id="copy-case-ref"
                  text={@inspected.ref}
                  label="Copy reference"
                />
                <UI.Navigation.link
                  :if={MapSet.member?(@visible, @inspected.id)}
                  href={"#inspect-#{@inspected.id}"}
                >Back to case</UI.Navigation.link>
              </UI.Layout.toolbar>
            </div>
            <:source :if={@inspected} href="#sample-case-sources">Sample source records</:source>
          </UI.Review.evidence_panel>
          <UI.Navigation.disclosure id="sample-case-sources">
            <:summary>Sample source records</:summary>
            <p class="jidoka-summary-text">This story uses local sample data.</p>
          </UI.Navigation.disclosure>
        </:rail>
      </UI.Layout.split>
      <UI.Review.confirmation_dialog
        id="case-approval"
        title="Review selected cases"
        description="Check the scope before recording this sample decision."
        open={@preview}
        on_open_change="dialog-change"
      >
        <UI.Review.permission_scope
          target={@targets}
          permission="Case review"
          source="Sample Storybook case list"
          effect="Record the review in this preview session"
        />
        <:actions>
          <UI.Review.action_bar>
            <UI.Button.button variant="secondary" data-close>Cancel</UI.Button.button>
            <UI.Button.button phx-click="confirm" phx-disable-with="Recording…">Record decision</UI.Button.button>
          </UI.Review.action_bar>
        </:actions>
      </UI.Review.confirmation_dialog>
      <:footer>
        <UI.Layout.toolbar role="group" aria-label="Preview result states">
          <UI.Button.button
            :for={
              {state, label} <- [{"ready", "Results"}, {"loading", "Loading"}, {"error", "Error"}]
            }
            variant="quiet"
            phx-click="load-state"
            phx-value-state={state}
          >{label}</UI.Button.button>
        </UI.Layout.toolbar>
      </:footer>
    </UI.Layout.shell>
    """
  end
end
