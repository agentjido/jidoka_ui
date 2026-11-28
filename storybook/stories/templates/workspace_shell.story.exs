defmodule JidokaUIStorybook.WorkspaceShellStory do
  use PhoenixStorybook.Story, :example

  alias Jidoka.UI
  alias Jidoka.UI.Chelekom.{Breadcrumb, Drawer, Tabs}
  alias Phoenix.LiveView.JS

  @layouts [
    {"Sidebar and header", "sidebar"},
    {"Two rails", "two_rails"},
    {"Stacked tabs", "tabs"},
    {"Stacked navigation", "stacked"},
    {"Collapsible sidebar", "collapsible"}
  ]
  @routes [
    {"queue", "Queue", "Review checks that need an operator."},
    {"runs", "Runs", "Inspect completed and active runs."},
    {"settings", "Settings", "Set the schedule and notification defaults for this workspace."}
  ]
  @workspaces [
    {"release", "Release desk", "Active"},
    {"operations", "Operations desk", "Active"},
    {"training", "Training", "Read only"}
  ]
  @footers [
    {"Status", "status"},
    {"Pagination", "pagination"},
    {"Progress", "progress"},
    {"Action", "action"},
    {"Language", "locale"}
  ]

  def doc, do: "Set a workspace, switch routes, and compare responsive page shells."

  @impl Phoenix.LiveView
  def mount(_, _, socket) do
    {:ok,
     assign(socket,
       layout: "sidebar",
       collapsed: false,
       drawer: false,
       workspace: hd(@workspaces),
       route: hd(@routes),
       footer: "status",
       page: 1,
       locale: "en",
       nav_query: "",
       action: nil,
       notifications: ["Release checks finished.", "Review window opens Monday."]
     )}
  end

  @impl Phoenix.LiveView
  def handle_event("shell-layout", %{"layout" => layout}, socket) do
    if Enum.any?(@layouts, &(elem(&1, 1) == layout)),
      do: {:noreply, assign(socket, layout: layout, collapsed: false, drawer: false)},
      else: {:noreply, socket}
  end

  def handle_event("collapse-rail", _, socket),
    do: {:noreply, update(socket, :collapsed, &(!&1))}

  def handle_event("shell-drawer", %{"open" => open}, socket) when is_boolean(open),
    do: {:noreply, assign(socket, :drawer, open)}

  def handle_event("shell-route", %{"route" => id}, socket),
    do: {:noreply, select_route(socket, id)}

  def handle_event("shell-command", %{"value" => id}, socket),
    do: {:noreply, select_route(socket, id)}

  def handle_event("shell-workspace", %{"value" => id}, socket) do
    case Enum.find(@workspaces, &(elem(&1, 0) == id)) do
      nil -> {:noreply, socket}
      workspace -> {:noreply, assign(socket, workspace: workspace, page: 1, action: nil)}
    end
  end

  def handle_event("read-notifications", _, socket),
    do: {:noreply, assign(socket, :notifications, [])}

  def handle_event("filter-navigation", %{"nav_query" => query}, socket) when is_binary(query),
    do: {:noreply, assign(socket, :nav_query, query)}

  def handle_event("shell-footer", %{"footer" => footer}, socket) do
    if Enum.any?(@footers, &(elem(&1, 1) == footer)),
      do: {:noreply, assign(socket, :footer, footer)},
      else: {:noreply, socket}
  end

  def handle_event("footer-page", %{"page" => page}, socket) when page in 1..3,
    do: {:noreply, assign(socket, :page, page)}

  def handle_event("footer-action", %{"action" => "export"}, socket),
    do: {:noreply, assign(socket, :action, "Sample export requested.")}

  def handle_event("footer-locale", %{"locale" => locale}, socket) when locale in ~w(en es fr),
    do: {:noreply, assign(socket, :locale, locale)}

  def handle_event(_, _, socket), do: {:noreply, socket}

  defp select_route(socket, id) do
    case Enum.find(@routes, &(elem(&1, 0) == id)) do
      nil -> socket
      route -> assign(socket, route: route, drawer: false, page: 1, action: nil)
    end
  end

  defp route_action(id), do: JS.push("shell-route", value: %{route: id})

  @impl Phoenix.LiveView
  def render(assigns) do
    assigns =
      assign(assigns,
        layouts: @layouts,
        routes: @routes,
        workspaces: @workspaces,
        footers: @footers,
        side_navigation:
          assigns.layout in ["sidebar", "two_rails", "collapsible"] && !assigns.collapsed
      )

    ~H"""
    <section id="workspace-shell-example" class="jidoka-preview jidoka-stack">
      <UI.Layout.toolbar>
        <form id="shell-layout-form" phx-change="shell-layout">
          <UI.Field.input
            id="shell-layout"
            type="select"
            name="layout"
            label="Layout"
            value={@layout}
            options={@layouts}
          />
        </form>
        <form id="shell-footer-form" phx-change="shell-footer">
          <UI.Field.input
            id="shell-footer"
            type="select"
            name="footer"
            label="Footer controls"
            value={@footer}
            options={@footers}
          />
        </form>
      </UI.Layout.toolbar>
      <UI.Layout.shell class="workspace-example">
        <:brand>
          <strong id="active-workspace">{elem(@workspace, 1)}</strong>
          <UI.Button.button
            :if={@layout == "collapsible"}
            id="collapse-workspace-rail"
            class="workspace-example__wide-navigation"
            type="button"
            variant="quiet"
            aria-expanded={to_string(!@collapsed)}
            phx-click="collapse-rail"
          >{if @collapsed, do: "Expand sidebar", else: "Collapse sidebar"}</UI.Button.button>
        </:brand>
        <:navigation>
          <.route_links
            :if={@layout in ["tabs", "stacked"]}
            label="Header navigation"
            class="workspace-example__wide-navigation"
            current={elem(@route, 0)}
            routes={@routes}
          />
        </:navigation>
        <:actions>
          <UI.Navigation.link
            :if={@layout == "stacked" && elem(@route, 0) != "queue"}
            href="#workspace-work-area"
            variant="primary"
            phx-click={route_action("queue")}
          >Open review queue</UI.Navigation.link>
          <Drawer.drawer
            id="workspace-navigation-drawer"
            side="left"
            class={
              (@side_navigation || @layout in ["tabs", "stacked"]) &&
                "workspace-example__narrow-drawer"
            }
            trigger_class="jidoka-button workspace-example__menu-trigger"
            open={@drawer}
            on_open_change="shell-drawer"
          >
            <:trigger><span aria-hidden="true">☰</span> Menu</:trigger>
            <:title>Workspace menu</:title>
            <.sidebar
              id="drawer-sidebar"
              routes={@routes}
              current={elem(@route, 0)}
              workspace={@workspace}
              query={@nav_query}
              notifications={length(@notifications)}
            />
            <:close>
              <UI.Button.button type="button" variant="quiet" data-close>Close menu</UI.Button.button>
            </:close>
          </Drawer.drawer>
          <UI.Navigation.popover id="choose-workspace-popover" title="Choose workspace">
            <:trigger>Switch workspace</:trigger>
            <UI.Controls.combobox
              id="choose-workspace"
              name="workspace"
              label="Find a workspace"
              value={elem(@workspace, 0)}
              on_change="shell-workspace"
            >
              <:option :for={{id, name, status} <- @workspaces} value={id} group={status}>
                {name}
              </:option>
            </UI.Controls.combobox>
          </UI.Navigation.popover>
          <UI.Navigation.popover id="workspace-notifications" title="Notifications">
            <:trigger>Notifications ({length(@notifications)})</:trigger>
            <div class="jidoka-stack">
              <ul :if={@notifications != []}>
                <li :for={notification <- @notifications}>{notification}</li>
              </ul>
              <UI.Button.button
                :if={@notifications != []}
                type="button"
                variant="quiet"
                phx-click="read-notifications"
              >Mark all read</UI.Button.button>
              <p :if={@notifications == []} role="status">No unread notifications.</p>
            </div>
          </UI.Navigation.popover>
          <UI.Navigation.popover id="workspace-account" title="Account">
            <:trigger>Account</:trigger>
            <div class="jidoka-stack">
              <p>Sam Lee · Reviewer</p>
              <UI.Navigation.link href="#workspace-work-area" phx-click={route_action("settings")}>
                Workspace settings
              </UI.Navigation.link>
            </div>
          </UI.Navigation.popover>
          <UI.Command.palette id="workspace-command" on_select="shell-command" shortcut>
            <:action :for={{id, label, _} <- @routes} value={id} label={label} group="Go to" />
          </UI.Command.palette>
        </:actions>
        <UI.Layout.workspace>
          <:navigation :if={@side_navigation}>
            <.sidebar
              id="wide-sidebar"
              routes={@routes}
              current={elem(@route, 0)}
              workspace={@workspace}
              query={@nav_query}
              notifications={length(@notifications)}
            />
          </:navigation>
          <:rail :if={@layout == "two_rails"}>
            <UI.Layout.panel title="Project status" surface="well">
              <p>{elem(@workspace, 1)} · {elem(@workspace, 2)}</p>
              <.route_links
                label="Project tools"
                current={elem(@route, 0)}
                routes={Enum.drop(@routes, 1)}
              />
            </UI.Layout.panel>
          </:rail>
          <div id="workspace-work-area" class="jidoka-stack">
            <Breadcrumb.breadcrumb>
              <:item
                :for={{name, current} <- [{elem(@workspace, 1), false}, {elem(@route, 1), true}]}
                href={if !current, do: "#workspace-work-area"}
                current={current}
              >
                {name}
              </:item>
            </Breadcrumb.breadcrumb>
            <UI.Layout.page_header title={elem(@route, 1)} description={elem(@route, 2)}>
              <:meta>
                <UI.Badge.badge tone="neutral">{elem(@workspace, 2)}</UI.Badge.badge>
              </:meta>
            </UI.Layout.page_header>
            <.route_links
              :if={@layout == "stacked"}
              label="Secondary navigation"
              current={elem(@route, 0)}
              routes={@routes}
            />
            <UI.Layout.panel title={elem(@workspace, 1) <> " activity"}>
              <Tabs.tabs id="workspace-route-tabs" default_value="summary">
                <:tab value="summary">Summary</:tab>
                <:tab value="details">Details</:tab>
                <:panel value="summary">Showing page {@page} for {elem(@route, 1)}.</:panel>
                <:panel value="details">Two sample checks ran for this workspace.</:panel>
              </Tabs.tabs>
            </UI.Layout.panel>
            <.route_links
              label="Phone navigation"
              class="workspace-example__phone-navigation"
              current={elem(@route, 0)}
              routes={@routes}
            />
          </div>
        </UI.Layout.workspace>
        <:footer>
          <.utility_footer footer={@footer} page={@page} locale={@locale} action={@action} />
        </:footer>
      </UI.Layout.shell>
    </section>
    """
  end

  attr :id, :string, required: true
  attr :routes, :list, required: true
  attr :current, :string, required: true
  attr :workspace, :any, required: true
  attr :query, :string, required: true
  attr :notifications, :integer, required: true

  defp sidebar(assigns) do
    query = String.trim(String.downcase(assigns.query))
    routes = Enum.filter(assigns.routes, &String.contains?(String.downcase(elem(&1, 1)), query))
    assigns = assign(assigns, :shown_routes, routes)

    ~H"""
    <UI.Navigation.sidebar label="Workspace navigation">
      <:header>
        <div class="jidoka-stack">
          <div>
            <strong>{elem(@workspace, 1)}</strong>
            <UI.Badge.badge tone="neutral">{elem(@workspace, 2)}</UI.Badge.badge>
          </div>
          <form id={@id <> "-filter"} phx-change="filter-navigation" phx-submit="filter-navigation">
            <UI.Field.input
              id={@id <> "-query"}
              type="search"
              name="nav_query"
              label="Find a route"
              value={@query}
            />
          </form>
          <p :if={@shown_routes == []} class="jidoka-field__help" role="status">
            No matching routes.
          </p>
        </div>
      </:header>
      <:item
        :for={{id, label, _} <- @shown_routes}
        label={label}
        group={if id == "settings", do: "Admin", else: "Work"}
        href="#workspace-work-area"
        current={id == @current}
        action={route_action(id)}
      />
      <:footer>
        <p>Sam Lee · Reviewer</p>
        <p class="jidoka-field__help">Unread notifications: {@notifications}</p>
      </:footer>
    </UI.Navigation.sidebar>
    """
  end

  attr :label, :string, required: true
  attr :class, :string, default: nil
  attr :current, :string, required: true
  attr :routes, :list, required: true

  defp route_links(assigns) do
    ~H"""
    <UI.Navigation.nav label={@label} variant="tabs" class={@class}>
      <:item :for={{id, label, _} <- @routes}>
        <UI.Navigation.link
          href="#workspace-work-area"
          variant="nav"
          current={id == @current}
          phx-click={route_action(id)}
        >{label}</UI.Navigation.link>
      </:item>
    </UI.Navigation.nav>
    """
  end

  attr :footer, :string, required: true
  attr :page, :integer, required: true
  attr :locale, :string, required: true
  attr :action, :string, default: nil

  defp utility_footer(assigns) do
    ~H"""
    <div class="jidoka-toolbar" id="workspace-utility-footer">
      <%= case @footer do %>
        <% "status" -> %>
          <span role="status">Workspace service available</span>
        <% "pagination" -> %>
          <span>Sample page {@page} of 3</span>
          <UI.Navigation.pagination
            id="workspace-pagination"
            page={@page}
            total={3}
            on_select="footer-page"
          />
        <% "progress" -> %>
          <UI.Feedback.progress id="workspace-progress" label="Review batches" value={2} max={3} />
        <% "action" -> %>
          <form id="workspace-footer-action" phx-submit="footer-action" class="jidoka-toolbar">
            <UI.Field.input
              id="workspace-action"
              type="select"
              name="action"
              label="Workspace action"
              options={[{"Export sample", "export"}]}
            />
            <UI.Button.button type="submit" variant="secondary">Apply</UI.Button.button>
          </form>
          <span :if={@action} role="status">{@action}</span>
        <% "locale" -> %>
          <form id="workspace-locale-form" phx-change="footer-locale">
            <UI.Field.input
              id="workspace-locale"
              type="select"
              label="Language"
              name="locale"
              value={@locale}
              options={[{"English", "en"}, {"Español", "es"}, {"Français", "fr"}]}
            />
          </form>
          <span role="status">Report language: {@locale}</span>
      <% end %>
    </div>
    """
  end
end
