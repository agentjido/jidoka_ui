defmodule JidokaUIStorybook.ToolDirectoryStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI.{
    Badge,
    Button,
    Collection,
    Data,
    Directory,
    Feedback,
    Field,
    Layout,
    Marketing,
    Navigation,
    Table
  }

  alias Jidoka.UI.Chelekom.{Accordion, Drawer, Tabs}
  alias JidokaUIStorybook.Demo.ReleaseMedia
  alias JidokaUIStorybook.Icons
  alias Phoenix.LiveView.JS

  @tools [
    %{
      id: "inspector",
      name: "Revision inspector",
      category: "Review",
      availability: "Available",
      state: "ready",
      description: "Check the source and revision before a release decision.",
      capabilities: ["Read evidence", "Compare revisions"],
      runtime: "Phoenix LiveView",
      requirement: "A run with recorded source evidence",
      permission: "Read run evidence",
      route: "/storybook/templates/agent_run_review",
      stage: "dialog"
    },
    %{
      id: "watch",
      name: "Run monitor",
      category: "Operations",
      availability: "Available",
      state: "ready",
      description: "Follow a run from preflight to the recorded result.",
      capabilities: ["Read events", "Inspect artifacts"],
      runtime: "Phoenix LiveView",
      requirement: "A run with artifact records",
      permission: "Read run events and artifacts",
      route: "/storybook/templates/operations_inspection",
      stage: "before"
    },
    %{
      id: "source",
      name: "Source intake",
      category: "Intake",
      availability: "Access required",
      state: "warning",
      description: "Check and queue evidence before it enters the workbench.",
      capabilities: ["Queue evidence", "Retry failed intake"],
      runtime: "Phoenix LiveView",
      requirement: "A file supported by the workspace",
      permission: "Manage uploads",
      route: "/storybook/templates/source_ingestion",
      stage: "before"
    },
    %{
      id: "history",
      name: "Cross-workspace evidence and approval history comparison",
      category: "Review",
      availability: "Access required",
      state: "warning",
      description: "Compare the sequence of decisions and evidence before requesting access.",
      capabilities: ["Read review history", "Compare approvals"],
      runtime: "Phoenix LiveView",
      requirement: "Two reviews with recorded decisions",
      permission: "Read approval history",
      route: "/storybook/templates/review_console",
      stage: "after"
    }
  ]

  @filters %{"search" => "", "category" => "", "availability" => ""}
  @categories [
    {"Review", "Check evidence and decisions", "lucide:search"},
    {"Operations", "Follow events and artifacts", "phosphor:bell"},
    {"Intake", "Prepare evidence for review", "heroicons:check"}
  ]

  def doc, do: "Browse, inspect, compare, and shortlist tools before opening an example."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       filters: @filters,
       presentation: "grid",
       detail: "tabs",
       active: "capabilities",
       selected: hd(@tools),
       saved: MapSet.new(),
       compare?: false,
       drawer?: false,
       stage: hd(@tools).stage
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("directory-filters", %{"filters" => filters}, socket),
    do: {:noreply, assign(socket, :filters, Map.take(filters, Map.keys(@filters)))}

  def handle_event("directory-reset", _, socket),
    do: {:noreply, assign(socket, :filters, @filters)}

  def handle_event("directory-category", %{"category" => category}, socket)
      when category in ~w(Review Operations Intake),
      do: {:noreply, update(socket, :filters, &Map.put(&1, "category", category))}

  def handle_event("directory-view", %{"view" => view}, socket)
      when view in ~w(grid list sidebar),
      do: {:noreply, assign(socket, :presentation, view)}

  def handle_event("directory-detail", %{"detail" => detail}, socket)
      when detail in ~w(tabs accordion),
      do: {:noreply, assign(socket, :detail, detail)}

  def handle_event("directory-tab", %{"value" => tab}, socket)
      when tab in ~w(capabilities requirements),
      do: {:noreply, assign(socket, :active, tab)}

  def handle_event("directory-gallery", %{"stage" => stage}, socket)
      when stage in ~w(before dialog after),
      do: {:noreply, assign(socket, :stage, stage)}

  def handle_event("directory-inspect", %{"id" => id}, socket) do
    case find_tool(id) do
      nil -> {:noreply, socket}
      tool -> {:noreply, assign(socket, selected: tool, stage: tool.stage)}
    end
  end

  def handle_event("directory-shortlist", %{"id" => id}, socket) do
    socket =
      if find_tool(id) do
        saved = socket.assigns.saved

        saved =
          if MapSet.member?(saved, id), do: MapSet.delete(saved, id), else: MapSet.put(saved, id)

        assign(socket, saved: saved, compare?: socket.assigns.compare? && MapSet.size(saved) > 1)
      else
        socket
      end

    {:noreply, socket}
  end

  def handle_event("directory-compare", _, socket) do
    {:noreply,
     assign(socket, compare?: MapSet.size(socket.assigns.saved) > 1 && !socket.assigns.compare?)}
  end

  def handle_event("directory-drawer", %{"open" => open?}, socket),
    do: {:noreply, assign(socket, :drawer?, open?)}

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp find_tool(id), do: Enum.find(@tools, &(&1.id == id))

  defp matching_tools(filters) do
    search = filters |> Map.get("search", "") |> String.trim() |> String.downcase()
    category = Map.get(filters, "category", "")
    availability = Map.get(filters, "availability", "")

    Enum.filter(@tools, fn tool ->
      (category == "" || tool.category == category) &&
        (availability == "" || tool.availability == availability) &&
        String.contains?(
          String.downcase(Enum.join([tool.name, tool.description | tool.capabilities], " ")),
          search
        )
    end)
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns =
      assign(assigns,
        categories: @categories,
        featured: hd(@tools),
        results: matching_tools(assigns.filters),
        shortlist: Enum.filter(@tools, &MapSet.member?(assigns.saved, &1.id)),
        related:
          Enum.filter(
            @tools,
            &(&1.id != assigns.selected.id && &1.category == assigns.selected.category)
          )
      )

    ~H"""
    <div id="tool-directory-example" class="jidoka-preview">
      <Layout.shell>
        <:brand><strong>Release Desk</strong></:brand>
        <:actions>
          <Navigation.link href="#directory-results" variant="quiet">Browse tools</Navigation.link>
          <div class="directory-mobile">
            <Drawer.drawer
              id="directory-shortlist-drawer"
              side="right"
              open={@drawer?}
              on_open_change="directory-drawer"
              trigger_class="jidoka-button"
            >
              <:trigger>Open shortlist</:trigger>
              <:title>Tool shortlist</:title>
              <.shortlist_body
                id="directory-drawer-count"
                items={@shortlist}
                compare?={@compare?}
                table?={false}
              />
              <:close>
                <Button.button variant="secondary" data-close>Close shortlist</Button.button>
              </:close>
            </Drawer.drawer>
          </div>
          <Navigation.link href="#directory-shortlist" variant="quiet" class="directory-desktop">View shortlist</Navigation.link>
        </:actions>
        <Layout.page_header
          title="Tool directory"
          description="Find the right tool and check its access requirements."
        />
        <div class="jidoka-stack">
          <Layout.panel title="Featured tool" surface="well">
            <.tool tool={@featured} saved={@saved} id="featured-tool" />
          </Layout.panel>

          <Layout.panel title="Tool categories">
            <nav class="directory-categories" aria-label="Tool categories">
              <Navigation.link
                :for={{category, description, icon} <- @categories}
                href="#directory-results"
                variant="quiet"
                phx-click="directory-category"
                phx-value-category={category}
                aria-current={@filters["category"] == category && "true"}
                class="directory-category"
                data-featured={category == @featured.category}
              >
                <Icons.icon name={icon} class="icon-preview" aria-hidden="true" />
                <span><strong>{category}</strong><small>{description}</small></span>
              </Navigation.link>
            </nav>
          </Layout.panel>

          <section
            id="directory-results"
            class="jidoka-stack"
            aria-labelledby="directory-results-title"
          >
            <Layout.toolbar>
              <h2 id="directory-results-title" tabindex="-1">Directory results</h2>
              <form phx-change="directory-view">
                <Field.input
                  id="directory-view"
                  label="Result layout"
                  name="view"
                  type="select"
                  value={@presentation}
                  options={[{"Grid", "grid"}, {"List", "list"}, {"Sidebar filters", "sidebar"}]}
                />
              </form>
            </Layout.toolbar>
            <div class="directory-results" data-layout={@presentation}>
              <.filter_form
                filters={@filters}
                categories={@categories}
                vertical?={@presentation == "sidebar"}
              />
              <div class="jidoka-stack">
                <p role="status">
                  {length(@results)} matching {if length(@results) == 1, do: "tool", else: "tools"}
                </p>
                <Feedback.empty_state
                  :if={@results == []}
                  title="No matching tools"
                  description="Clear or change the filters."
                />
                <ul :if={@results != []} class="directory-tools">
                  <li :for={tool <- @results}>
                    <.tool tool={tool} saved={@saved} id={"result-#{tool.id}"} />
                  </li>
                </ul>
              </div>
            </div>
          </section>

          <section id="directory-detail" class="jidoka-stack" aria-labelledby="directory-detail-title">
            <Layout.toolbar>
              <h2 id="directory-detail-title" tabindex="-1">Tool details</h2>
              <form phx-change="directory-detail">
                <Field.input
                  id="directory-detail-layout"
                  label="Detail layout"
                  name="detail"
                  type="select"
                  value={@detail}
                  options={[{"Tabs and gallery", "tabs"}, {"Disclosure and sidebar", "accordion"}]}
                />
              </form>
            </Layout.toolbar>
            <div class="directory-detail" data-layout={@detail}>
              <Layout.panel title={@selected.name} title_level="h3">
                <div class="jidoka-stack">
                  <p>{@selected.description}</p>
                  <Marketing.media_frame caption="Sample workspace that shows the tool in use.">
                    <ReleaseMedia.screenshot stage={@stage} alt={gallery_alt(@stage)} />
                  </Marketing.media_frame>
                  <div class="jidoka-actions" role="group" aria-label="Tool gallery">
                    <Button.button
                      :for={{label, stage} <- gallery()}
                      variant="filter"
                      phx-click="directory-gallery"
                      phx-value-stage={stage}
                      aria-pressed={to_string(@stage == stage)}
                    >{label}</Button.button>
                  </div>
                  <Tabs.tabs
                    :if={@detail == "tabs"}
                    id="directory-tool-tabs"
                    value={@active}
                    on_change="directory-tab"
                  >
                    <:tab value="capabilities">Capabilities</:tab>
                    <:tab value="requirements">Requirements</:tab>
                    <:panel value="capabilities"><.capabilities tool={@selected} /></:panel>
                    <:panel value="requirements"><.specifications tool={@selected} /></:panel>
                  </Tabs.tabs>
                  <Accordion.accordion :if={@detail == "accordion"} id="directory-tool-accordion">
                    <:item value="capabilities" title="Capabilities">
                      <.capabilities tool={@selected} />
                    </:item>
                    <:item value="requirements" title="Requirements">
                      <.specifications tool={@selected} />
                    </:item>
                  </Accordion.accordion>
                </div>
              </Layout.panel>
              <Layout.panel title="Access and related tools" title_level="h3" surface="well">
                <div class="jidoka-stack">
                  <Feedback.status_indicator state={@selected.state} label={@selected.availability} />
                  <Data.facts>
                    <:item label="Required permission">{@selected.permission}</:item>
                    <:item label="Tool category">{@selected.category}</:item>
                  </Data.facts>
                  <p :if={@selected.state == "warning"}>
                    Request the required permission from a workspace owner before use.
                  </p>
                  <Navigation.link href={@selected.route} variant="primary">Open sample tool</Navigation.link>
                  <.shortlist_toggle tool={@selected} saved={@saved} />
                  <div :if={@related != []}>
                    <h4>Related tools</h4>
                    <ul class="jidoka-tool-card__capabilities">
                      <li :for={tool <- @related}>
                        <Button.button variant="quiet" phx-click={inspect_tool(tool.id)}>{tool.name}</Button.button>
                      </li>
                    </ul>
                  </div>
                </div>
              </Layout.panel>
            </div>
          </section>

          <Layout.panel id="directory-shortlist" title="Tool shortlist" class="directory-desktop">
            <.shortlist_body
              id="directory-shortlist-count"
              items={@shortlist}
              compare?={@compare?}
              table?
            />
          </Layout.panel>
        </div>
      </Layout.shell>
    </div>
    """
  end

  defp filter_form(assigns) do
    ~H"""
    <form id="directory-filters" phx-change="directory-filters">
      <Collection.filter_bar label="Tool filters" class={@vertical? && "directory-filters-vertical"}>
        <Field.input
          id="directory-search"
          name="filters[search]"
          label="Search tools"
          type="search"
          value={@filters["search"]}
          phx-debounce="180"
        />
        <Field.input
          id="directory-category"
          name="filters[category]"
          label="Category"
          type="select"
          value={@filters["category"]}
          options={[{"All categories", ""} | Enum.map(@categories, &elem(&1, 0))]}
        />
        <Field.input
          id="directory-availability"
          name="filters[availability]"
          label="Availability"
          type="select"
          value={@filters["availability"]}
          options={[{"All tools", ""}, "Available", "Access required"]}
        />
        <:actions>
          <Button.button variant="quiet" phx-click="directory-reset">Clear filters</Button.button>
        </:actions>
      </Collection.filter_bar>
    </form>
    """
  end

  defp tool(assigns) do
    ~H"""
    <Directory.tool_card
      id={@id}
      name={@tool.name}
      category={@tool.category}
      description={@tool.description}
      capabilities={@tool.capabilities}
      state={@tool.state}
      availability={@tool.availability}
    >
      <:actions>
        <Button.button
          variant="quiet"
          aria-label={"Inspect #{@tool.name}"}
          phx-click={inspect_tool(@tool.id)}
        >Inspect tool</Button.button>
        <.shortlist_toggle tool={@tool} saved={@saved} />
      </:actions>
    </Directory.tool_card>
    """
  end

  defp inspect_tool(id),
    do: JS.push("directory-inspect", value: %{id: id}) |> JS.focus(to: "#directory-detail-title")

  defp shortlist_toggle(assigns) do
    ~H"""
    <Button.button
      variant="filter"
      aria-label={"Shortlist #{@tool.name}"}
      aria-pressed={to_string(MapSet.member?(@saved, @tool.id))}
      phx-click="directory-shortlist"
      phx-value-id={@tool.id}
    >Shortlist</Button.button>
    """
  end

  defp capabilities(assigns) do
    ~H"""
    <ul class="jidoka-tool-card__capabilities" aria-label="Tool capabilities">
      <li :for={capability <- @tool.capabilities}>
        <Badge.badge>{capability}</Badge.badge>
      </li>
    </ul>
    """
  end

  defp specifications(assigns) do
    ~H"""
    <Table.table label="Tool specifications" surface="inline">
      <tbody>
        <tr>
          <th scope="row">Runtime</th><td>{@tool.runtime}</td>
        </tr>
        <tr>
          <th scope="row">Input requirement</th><td>{@tool.requirement}</td>
        </tr>
        <tr>
          <th scope="row">Permission</th><td>{@tool.permission}</td>
        </tr>
      </tbody>
    </Table.table>
    """
  end

  defp shortlist_body(assigns) do
    ~H"""
    <div class="jidoka-stack">
      <Collection.selection_summary
        id={@id}
        tabindex="-1"
        count={length(@items)}
        label={if length(@items) == 1, do: "tool on the shortlist", else: "tools on the shortlist"}
      />
      <Feedback.empty_state
        :if={@items == []}
        title="No tools shortlisted"
        description="Add a tool from the directory to keep it for review."
        variant="inline"
      />
      <Table.table :if={@items != [] && @table?} label="Shortlisted tools">
        <thead>
          <tr>
            <th scope="col">Tool</th><th scope="col">Availability</th><th scope="col">Action</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={tool <- @items}>
            <th scope="row">{tool.name}</th>
            <td><Feedback.status_indicator state={tool.state} label={tool.availability} /></td>
            <td><.remove_tool tool={tool} focus_id={@id} /></td>
          </tr>
        </tbody>
      </Table.table>
      <Data.record_list :if={@items != [] && !@table?} aria-label="Shortlisted tools">
        <Data.record_row :for={tool <- @items}>
          <:title>{tool.name}</:title>
          <:meta><Feedback.status_indicator state={tool.state} label={tool.availability} /></:meta>
          <.remove_tool tool={tool} focus_id={@id} />
        </Data.record_row>
      </Data.record_list>
      <div :if={@items != []} class="jidoka-actions">
        <Button.button
          variant="secondary"
          disabled={length(@items) < 2}
          aria-expanded={to_string(@compare?)}
          phx-click="directory-compare"
        >Compare tools</Button.button>
        <Navigation.link href={hd(@items).route} variant="primary">Open first shortlisted sample</Navigation.link>
      </div>
      <Table.table :if={@compare?} label="Tool comparison" surface="inline">
        <thead>
          <tr>
            <th scope="col">Tool</th><th scope="col">Permission</th><th scope="col">Input</th>
          </tr>
        </thead>
        <tbody>
          <tr :for={tool <- @items}>
            <th scope="row">{tool.name}</th><td>{tool.permission}</td><td>{tool.requirement}</td>
          </tr>
        </tbody>
      </Table.table>
    </div>
    """
  end

  defp remove_tool(assigns) do
    ~H"""
    <Button.button
      variant="quiet"
      aria-label={"Remove #{@tool.name}"}
      phx-click={
        JS.push("directory-shortlist", value: %{id: @tool.id}) |> JS.focus(to: "##{@focus_id}")
      }
    >Remove</Button.button>
    """
  end

  defp gallery,
    do: [{"Before review", "before"}, {"Decision", "dialog"}, {"Recorded result", "after"}]

  defp gallery_alt("before"), do: "Release Desk with run evidence before the decision"
  defp gallery_alt("dialog"), do: "Release Desk decision dialog with the reviewed revision"
  defp gallery_alt("after"), do: "Release Desk with the recorded approval"
end
