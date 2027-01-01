defmodule JidokaUIStorybook.OverviewStory do
  use PhoenixStorybook.Story, :example
  alias Jidoka.UI.{Badge, Button, Controls, Feedback, Field, Icon, Table, Theme}

  @rows [
    {"A01", "Atlas", "Ready", "2m ago"},
    {"C02", "Cedar", "Pending", "12m ago"},
    {"D03", "Delta", "Failed", "1h ago"},
    {"F04", "Folio", "Draft", "3h ago"},
    {"G05", "Grove", "Ready", "5h ago"},
    {"H06", "Harbor", "Pending", "6h ago"}
  ]
  @tones %{
    "Ready" => "success",
    "Pending" => "warning",
    "Failed" => "danger",
    "Draft" => "neutral"
  }
  @ids Enum.map(@rows, &elem(&1, 0))
  @aliases Enum.map(@rows, &String.downcase(elem(&1, 1)))
  @initial %{
    search: "",
    alias: "atlas",
    mode: "Automatic",
    status: "All",
    selected: ["C02"],
    sync: true,
    saved: nil
  }

  @impl true
  def mount(_, session, socket) do
    palette = to_string(session["theme"] || Theme.default_palette())
    {:ok, socket |> assign(@initial) |> assign(:palette, palette)}
  end

  @impl true
  def handle_event("reset", _, socket), do: {:noreply, assign(socket, @initial)}

  def handle_event("filter", %{"status" => status}, socket) when status in ~w(All Ready Failed) do
    {:noreply, assign(socket, :status, status)}
  end

  def handle_event("toggle", %{"id" => id}, socket) when id in @ids do
    selected = socket.assigns.selected
    ids = if id in selected, do: List.delete(selected, id), else: [id | selected]
    {:noreply, assign(socket, :selected, ids)}
  end

  def handle_event("select-visible", _, socket) do
    visible = Enum.map(records(socket.assigns), &elem(&1, 0))
    selected = socket.assigns.selected

    ids =
      if visible -- selected == [], do: selected -- visible, else: Enum.uniq(selected ++ visible)

    {:noreply, assign(socket, :selected, ids)}
  end

  def handle_event("sync", _, socket), do: {:noreply, update(socket, :sync, &(!&1))}

  def handle_event(event, %{"alias" => name, "mode" => mode, "search" => query}, socket)
      when event in ["change", "save"] and mode in ["Automatic", "Manual"] do
    saved = if event == "save" and errors(name) == [], do: String.trim(name)
    {:noreply, assign(socket, search: query, alias: name, mode: mode, saved: saved)}
  end

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp errors(name) do
    case name |> String.trim() |> String.downcase() do
      "" -> ["Enter an alias"]
      value when value in @aliases -> ["Already in use"]
      _ -> []
    end
  end

  defp records(assigns) do
    query = String.downcase(String.trim(assigns.search))

    for {id, name, state, _} = row <- @rows,
        assigns.status in ["All", state],
        String.contains?(String.downcase(id <> " " <> name), query),
        do: row
  end

  @impl true
  def render(assigns) do
    rows = records(assigns)
    all_selected = rows != [] and Enum.all?(rows, &(elem(&1, 0) in assigns.selected))

    assigns =
      assign(assigns,
        rows: rows,
        all_selected: all_selected,
        errors: errors(assigns.alias),
        tones: @tones
      )

    ~H"""
    <main class="overview">
      <header>
        <h1>Jidoka UI</h1>
        <nav aria-label="Compare palettes">
          <a
            :for={name <- ~w(mineral slate slate-graphite paper)}
            aria-current={name == @palette && "page"}
            href={"/storybook/overview?theme=#{name}"}
          >{Theme.palette_label(name)}</a>
          <a href={"/storybook/foundations/theme_matrix?theme=#{@palette}"}>All themes</a>
        </nav>
      </header>
      <div class="overview-pair">
        <Theme.scope
          :for={scheme <- ~w(light dark)}
          mode={scheme}
          palette={@palette}
          class="overview-panel"
        >
          <h2>{Theme.palette_label(@palette)} <span>{String.capitalize(scheme)}</span></h2>
          <div class="overview-line">
            <Button.group label={"#{scheme} records"}>
              <Button.button
                :for={state <- ~w(All Ready Failed)}
                variant="filter"
                aria-pressed={to_string(state == @status)}
                phx-click="filter"
                phx-value-status={state}
              >
                {state}
              </Button.button>
            </Button.group>
            <Button.button phx-click="select-visible" disabled={@rows == []}>
              {if @all_selected, do: "Clear visible", else: "Select visible"}
            </Button.button>
          </div>
          <Table.table label={"Records in #{scheme} mode"} surface="inline">
            <thead>
              <tr>
                <th scope="col"><span class="jidoka-visually-hidden">Select</span></th>
                <th scope="col">Name</th><th scope="col">State</th><th scope="col">Updated</th>
                <th scope="col"><span class="jidoka-visually-hidden">Actions</span></th>
              </tr>
            </thead>
            <tbody>
              <tr :for={{id, name, state, time} <- @rows} data-selected={id in @selected}>
                <td>
                  <Table.selection_checkbox
                    id={"select-#{scheme}-#{id}"}
                    label={"Select #{name}"}
                    checked={id in @selected}
                    phx-click="toggle"
                    phx-value-id={id}
                  />
                </td>
                <th scope="row"><code>{id}</code>{name}<small>{time}</small></th>
                <td>
                  <Badge.badge tone={@tones[state]}>{state}</Badge.badge>
                </td>
                <td>{time}</td>
                <td>
                  <Table.row_menu
                    id={"actions-#{scheme}-#{id}"}
                    label={"Actions for #{name}"}
                    row_id={id}
                    on_select="toggle"
                  >
                    <:item value="toggle">
                      {if id in @selected, do: "Deselect", else: "Select"} {name}
                    </:item>
                  </Table.row_menu>
                </td>
              </tr>
              <tr :if={@rows == []}>
                <td colspan="5">No matching records</td>
              </tr>
            </tbody>
          </Table.table>
          <div class="overview-line overview-meta">
            <span>{length(@rows)} {if length(@rows) == 1, do: "record", else: "records"}</span>
            <span>{length(@selected)} selected</span>
          </div>

          <form id={"settings-#{scheme}"} phx-change="change" phx-submit="save">
            <h3>Controls</h3>
            <div class="overview-fields">
              <Field.input
                id={"search-#{scheme}"}
                type="search"
                label="Search"
                name="search"
                value={@search}
                placeholder="Name or ID"
              />
              <Field.input
                id={"mode-#{scheme}"}
                type="select"
                label="Mode"
                name="mode"
                value={@mode}
                options={["Automatic", "Manual"]}
              />
              <Field.input
                id={"alias-#{scheme}"}
                label="Alias"
                name="alias"
                value={@alias}
                errors={@errors}
                maxlength="32"
              />
            </div>
            <div class="overview-line">
              <Controls.switch id={"sync-#{scheme}"} label="Sync" checked={@sync} on_change="sync" />
              <Button.group label={"#{scheme} settings"}>
                <Button.button variant="quiet" phx-click="reset">
                  <:start_icon><Icon.icon name="undo" /></:start_icon>
                  Reset
                </Button.button>
                <Button.button type="submit" variant="secondary" disabled={@errors != []}>Save example</Button.button>
              </Button.group>
            </div>
            <output :if={@saved}>Saved {@saved} in this preview.</output>
          </form>
          <h3>Status and feedback</h3>
          <div class="overview-line">
            <div class="jidoka-actions">
              <Badge.badge :for={state <- ~w(Ready Pending Failed Draft)} tone={@tones[state]}>
                {state}
              </Badge.badge>
            </div>
            <Feedback.progress id={"progress-#{scheme}"} label="Progress" value={72} />
          </div>
        </Theme.scope>
      </div>
    </main>
    """
  end
end
