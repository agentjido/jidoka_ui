# Jidoka UI

[![CI](https://github.com/agentjido/jidoka_ui/actions/workflows/ci.yml/badge.svg)](https://github.com/agentjido/jidoka_ui/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](https://github.com/agentjido/jidoka_ui/blob/main/LICENSE)
[![Ecosystem](https://img.shields.io/badge/ecosystem-jido.run-0ea5e9.svg)](https://jido.run/ecosystem)
[![Discord](https://img.shields.io/badge/discord-join-5865F2.svg?logo=discord&logoColor=white)](https://jido.run/discord)

Jidoka UI is a Phoenix LiveView component library for Elixir teams building
agent workspaces, review queues and chat on Jido. It ships themed HEEx
components and blocks, plus programmable screens: an Agent or a model describes
a screen as data, and your server checks it against a trusted catalog before it
renders.

Jidoka UI requires Jido 3.0.0-beta.3 but not Jidoka, the separate agent
framework, and its HEEx components work in any LiveView without Agents.
[Documentation](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/README.md) · [Jido ecosystem](https://jido.run/ecosystem)

> **Status:** Not yet published on Hex. This README documents the
> [v0.7.0 Git tag](https://github.com/agentjido/jidoka_ui/tree/v0.7.0), a pre-1.0
> release for evaluation. Any 0.x tag can change the API, and `main` has
> unreleased changes. Moving from the standalone `Jido.UI` package? Follow the
> [upgrade guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/programmable-ui.md#choose-a-provider).

## Why Jidoka UI?

Agent products need many screens, such as run inspectors, approvals, chat and
settings. Built by hand, each one needs its own theming and keyboard handling.
Showing a screen that an agent proposed is riskier: model output must not pick
your components, events or data. Jidoka UI handles both:

- **One theme wrapper**: 13 palettes, three color modes, two densities and two typography settings. See the [Quick start](#quick-start).
- **Application blocks**: dashboards, streamed tables and an Easel flow editor. See [Examples](#examples).
- **Screens as data**: one definition renders as HTML or text. See [Describe a screen as data](#describe-a-screen-as-data).
- **Checked proposals**: a host policy rejects what you did not allow. See [Check an agent proposal](#check-an-agent-proposal-before-rendering-it).
- **Safe clicks**: each click routes to the Agent that owns it, and stale ones fail. See [Route a click](#route-a-click-to-the-agent-that-owns-it).
- **Keyboard access**: controls follow written [keyboard contracts](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/reference/keyboard-contracts.md).

## Requirements

- Elixir 1.18 or later and a Phoenix 1.8 application with LiveView 1.2.
  A project from `mix phx.new` 1.8 qualifies.
- Jido 3.0.0-beta.3, which Mix installs with Jidoka UI. A host that pins Jido
  2.x can't use this release.

## Add the Git dependency

Add Jidoka UI to `deps/0` in your application's `mix.exs`, pinned to the tag:

```elixir
{:jidoka_ui, github: "agentjido/jidoka_ui", tag: "v0.7.0"}
```

Run `mix deps.get` and commit `mix.lock`. The Quick start loads the
stylesheet, fonts and browser hooks.

## Quick start

This adds a task list to a new Phoenix 1.8 application named `my_app`. It needs
no Agent, database or API key.

In `assets/css/app.css`, import the stylesheet right after the Tailwind import:

```css
@import "../../deps/jidoka_ui/priv/static/jidoka_ui.css";
```

In `lib/my_app_web/endpoint.ex`, serve the bundled fonts next to the compiled
stylesheet. Put this plug before the existing `Plug.Static`:

```elixir
plug Plug.Static,
  at: "/assets/css",
  from: {:jidoka_ui, "priv/static/jidoka_ui"},
  only: ~w(fonts)
```

In `assets/js/app.js`, import the hooks and add them to the `LiveSocket`
options, so its `hooks:` line becomes `hooks: {...jidokaHooks, ...colocatedHooks},`:

```js
import {hooks as jidokaHooks} from "../../deps/jidoka_ui/priv/static/jidoka_ui/hooks.js"
```

Save this as `lib/my_app_web/live/tasks_live.ex`, and add
`live "/tasks", TasksLive` to the `scope "/"` block in
`lib/my_app_web/router.ex`:

```elixir
defmodule MyAppWeb.TasksLive do
  use MyAppWeb, :live_view

  alias Jidoka.UI

  def mount(_params, _session, socket), do: {:ok, assign(socket, done: false)}

  def handle_event("complete", _params, socket), do: {:noreply, assign(socket, done: true)}

  def render(assigns) do
    ~H"""
    <UI.Theme.scope mode="system">
      <UI.Layout.panel title="Release tasks">
        <UI.Data.record_list aria-label="Tasks">
          <UI.Data.record_row>
            <:title>Review the release notes</:title>
            <:meta>
              <UI.Badge.badge tone={if @done, do: "success", else: "neutral"}>
                {if @done, do: "Complete", else: "Ready"}
              </UI.Badge.badge>
            </:meta>
            <:actions>
              <UI.Button.button phx-click="complete" disabled={@done}>
                Mark complete
              </UI.Button.button>
            </:actions>
          </UI.Data.record_row>
        </UI.Data.record_list>
      </UI.Layout.panel>
    </UI.Theme.scope>
    """
  end
end
```

Run `mix phx.server` and open `http://localhost:4000/tasks`. A "Release tasks"
panel shows one row with a **Ready** badge and a **Mark complete** button in
the Inter font. Click the button: the badge changes to **Complete** and the
button is disabled. Stop the server with Ctrl+C twice.

The local checkout lets you set typography independently of palette, mode
and density. Use `<UI.Theme.scope palette="slate" typography="compact">`
to set body text to the control size (13px at the default browser size).
The default body size is 14px. Controls and spacing keep their sizes.
Use `density="compact"` to reduce spacing separately.

## How it works

Jidoka UI has two layers. Use the components alone, or add programmable
screens when Agents or models decide what a screen shows.

**Components** are Phoenix function components, such as `UI.Button.button` and
`UI.Table.data_table`. `UI.Theme.scope` writes `data-jidoka-theme`,
`data-jidoka-palette`, `data-jidoka-density` and `data-jidoka-typography` on a wrapper, and the
stylesheet reads its design tokens from those attributes. Interactive controls
use the LiveView hooks you registered. Your LiveView owns the state and handles
every event, as in the Quick start.

**Programmable screens** travel as data and become HTML only at the edge:

```text
Spark DSL, map or JSON
  -> Definition    nodes, bindings and intents, checked against a SurfaceCatalog
  -> Projection    the Definition plus the runtime data for its bindings
  -> Region        adds the owning Agent's address and committed revision
  -> Surface       composes one or more Regions into a screen
  -> Renderer      Jidoka.UI.LiveView.surface/1 or Jidoka.UI.Renderer.Text
  -> Interaction   a click, routed back to the Region's owner as a Jido Signal
```

- **SurfaceCatalog**: the trusted list of components and capabilities. A
  capability names the event an intent sends and the input fields a browser
  may add.
- **Definition**: a tree of nodes. Each node names a component, its props and
  its children. `bind("/path")` reads a value from the Projection's data, and
  an event names an intent, which names a capability.
- **Region and Surface**: a Region is one Agent's part of a screen at one
  revision. A Surface composes Regions from one or more Agents.
- **Interaction**: `Jidoka.UI.route/3` turns a click into the owner's address
  and a Signal. It rejects unknown actions, stale revisions and browser values
  outside the capability.
- **Authoring policy**: narrows a catalog for one task before you accept a
  model's proposal.

Your application owns the data, the access checks, the Agents and the decision
to act on a routed Signal, which is only a request. Jidoka UI owns validation,
binding, rendering and routing. The
[`Jidoka.UI` module](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/lib/jidoka_ui.ex)
documents the full path, including freezing a Definition into a Release.

## Components, catalogs and integrations

v0.7.0 groups its component modules by the screens you build. The
[component index](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/reference/component-index.json)
lists every public function, and the gallery shows each one.

| Area | Modules under `Jidoka.UI` |
| --- | --- |
| Layout and navigation | `Layout`, `Navigation`, `Workspace`, `Overlay`, `Command` |
| Forms and input | `Button`, `Field`, `Controls`, `DatePicker`, `Upload`, `RecordEditor` |
| Records and data | `Table`, `Data`, `Collection`, `RecordDetail`, `Chart`, `Directory`, `Files` |
| Agents and review | `Chat`, `Agent`, `Run`, `Review`, `Evidence`, `Oversight`, `Inference`, `Sources`, `Activity`, `Discussion`, `Operations`, `Release` |
| Product pages | `Auth`, `Billing`, `Marketing`, `Content` |
| Status | `Badge`, `Feedback`, `Icon` |

Programmable screens can use two catalogs. `jido.ui.basic/v1`
(`Jidoka.UI.SurfaceCatalog.Basic`) has stack, action bar, heading, text,
button, choice group, notice and key-value nodes. The opt-in
`jidoka.ui.blocks/v1` (`Jidoka.UI.Blocks`) adds seven compound controls for
review, records, chat and model selection, rendered by `Jidoka.UI.BlockSet`.
The [programmable UI guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/programmable-ui.md#try-the-compound-controls)
lists their data paths and events.

Integrations and limits:

- **Easel** (optional): `{:easel, "~> 0.3.4"}` enables the Flow Builder. Other
  blocks work without it.
- **Gervaz** (optional): Gervaz tables and forms for Ash resources can render
  with Jidoka UI controls. See [Compose a Gervaz layout](#compose-a-gervaz-layout).
- **Mishka Chelekom**: many controls are generated from Chelekom and live under
  `Jidoka.UI.Chelekom`. If your host already registers Chelekom hooks, check
  the shared names in
  [hooks.js](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/priv/static/jidoka_ui/hooks.js)
  and register one compatible implementation of each.
- **CSS**: the stylesheet is plain CSS that Tailwind 4 can import. The
  generated component skin uses CSS `@scope` to stay inside the theme wrapper.
  The bundled Inter and JetBrains Mono fonts cover Latin only.
- **Static pages**: you can use the CSS and browser JavaScript without Phoenix.
  See the [static prototype guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/static-prototype.md).

### Wire interactive controls in the host

Some controls keep state in the browser, so the host must keep them in step:

- For dependent selects and number fields, change the component `id` when the
  server resets the value, so the hook restarts with the new value. Keep the
  `id` stable during normal edits.
- For tabs that must stay selected across LiveView updates, bind `value` and
  `on_change`.
- For a tooltip that describes a real button or link, set
  `focusable_trigger={false}` and put `aria-describedby="<tooltip-id>-popup"`
  on that control.
- For long source lists, set `search_sources` on
  `Jidoka.UI.Inference.selector/1`. It sends the same form fields and events.
- The [command palette](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/storybook/stories/components/actions/command_palette.story.exs)
  binds command IDs to host actions. The
  [reorder list](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/storybook/stories/components/collections/reorder_list.story.exs)
  offers keyboard moves and optional drag, and the host owns the order. For
  dates, use the [date picker](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/storybook/stories/components/forms/date_picker.story.exs)
  or a [date range](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/storybook/stories/components/forms/date_range.story.exs)
  of two native dates.

### Compose a Gervaz layout

Install Gervaz in the application that uses Ash, and keep the adapter next to
that application's resources and layouts. Write a module with
`use MishkaGervaz.Behaviours.UIAdapter` that overrides only the callbacks your
layout needs; Gervaz delegates the rest to its Tailwind adapter. Then select
the adapter in the resource's table or form:

```elixir
presentation do
  ui_adapter MyAppWeb.GervazUI
end
```

The gallery app contains a working setup, run against `mishka_gervaz` 0.0.13:

- [The adapter](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/storybook/lib/demo/gervaz.ex)
  maps Gervaz text buttons, badges and basic form fields to Jidoka UI.
- [The table template](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/storybook/lib/demo/release_table.ex)
  passes the Gervaz stream and its DOM ID to `data_table/1`. Sort events go to
  the Gervaz LiveComponent, which handles filtering, sorting and row actions.
- [The form story](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/storybook/stories/templates/declarative_form.story.exs)
  puts a Gervaz group in `UI.Layout.panel` with a `UI.Button` submit button.
  Gervaz validates and runs the Ash action.
- [The Ash resource](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/storybook/lib/demo/release_task.ex)
  declares both interfaces with in-memory data. See the
  [Gervaz adapter docs](https://mishka.tools/gervaz#adapters).

Load the Gervaz styles and hooks for the features that use them.

## Examples

Each example runs in the Quick start application against v0.7.0. None needs a
database, an API key or a network call. For each LiveView, add its route to the
`scope "/"` block in `lib/my_app_web/router.ex`. Run each script with
`mix run <file>`.

### Group content on a dashboard

Use `UI.Data.metric_group` to put related metrics on one surface with thin
dividers. Use `surface="inline"` on `UI.Layout.panel` and `UI.Table.table` to
place a section directly on the page, and let the parent's gap separate the
sections. Save as `lib/my_app_web/live/dashboard_live.ex` and route
`live "/dashboard", DashboardLive`.

```elixir
defmodule MyAppWeb.DashboardLive do
  use MyAppWeb, :live_view

  alias Jidoka.UI

  def mount(_params, _session, socket) do
    orders = [%{id: "1042", customer: "Ada", total: "$120.00"}, %{id: "1043", customer: "Grace", total: "$64.50"}]
    {:ok, assign(socket, orders: orders)}
  end

  def render(assigns) do
    ~H"""
    <UI.Theme.scope class="flex flex-col gap-6 p-6">
      <UI.Data.metric_group label="Today">
        <UI.Data.metric label="Orders" value="42" />
        <UI.Data.metric label="Revenue" value="$3,180" />
        <UI.Data.metric label="Open tickets" value="5" />
      </UI.Data.metric_group>
      <UI.Layout.panel surface="inline" title="Recent orders">
        <UI.Table.table label="Recent orders" surface="inline">
          <thead><tr><th scope="col">Order</th><th scope="col">Customer</th><th scope="col">Total</th></tr></thead>
          <tbody>
            <tr :for={order <- @orders}><td>{order.id}</td><td>{order.customer}</td><td>{order.total}</td></tr>
          </tbody>
        </UI.Table.table>
      </UI.Layout.panel>
    </UI.Theme.scope>
    """
  end
end
```

`/dashboard` shows three metrics side by side in one bordered group, then a
"Recent orders" heading and a borderless table with two rows. The `flex` and
`gap-6` classes come from the Tailwind setup that `mix phx.new` generates. The
[Application UI section](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/storybook-catalog.md#application-ui)
of the Storybook guide lists complete screens built from these parts.

### Render a data table

`UI.Table.data_table/1` takes a list or a LiveView stream, and `:col` slots
declare the columns. The host keeps the sort and selection state and handles
their events; a sortable header sends its `sort_key` as `column`. Save as
`lib/my_app_web/live/orders_live.ex` and route `live "/orders", OrdersLive`.

```elixir
defmodule MyAppWeb.OrdersLive do
  use MyAppWeb, :live_view

  alias Jidoka.UI
  @orders [%{id: 3, customer: "Lin", total: 42}, %{id: 1, customer: "Ada", total: 120}, %{id: 2, customer: "Grace", total: 64}]

  def mount(_params, _session, socket) do
    {:ok, socket |> assign(sort: nil) |> stream(:orders, @orders)}
  end

  def handle_event("sort", %{"column" => "total"}, socket) do
    dir = if socket.assigns.sort == "ascending", do: "descending", else: "ascending"
    orders = Enum.sort_by(@orders, & &1.total, if(dir == "ascending", do: :asc, else: :desc))
    {:noreply, socket |> assign(sort: dir) |> stream(:orders, orders, reset: true)}
  end

  def render(assigns) do
    ~H"""
    <UI.Theme.scope class="p-6">
      <UI.Table.data_table label="Orders" rows={@streams.orders} stream_id="orders" on_sort="sort">
        <:col :let={{_id, order}} label="Order" row_header>#{order.id}</:col>
        <:col :let={{_id, order}} label="Customer">{order.customer}</:col>
        <:col :let={{_id, order}} label="Total" type="number" sort_key="total" sort_direction={@sort}>
          ${order.total}
        </:col>
      </UI.Table.data_table>
    </UI.Theme.scope>
    """
  end
end
```

The table lists orders 3, 1 and 2. Click **Total**: the rows reorder to $42,
$64, $120 and the header's `aria-sort` becomes `ascending`. Click again for
descending. Add `:selection` and `:select_all` slots with
`UI.Table.selection_checkbox/1` for row selection;
[Operations Records](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/storybook/stories/templates/collection_tools.story.exs)
adds selection, bulk actions and pagination.

### Edit a flow with Easel

The Flow Builder is an editable workflow board. Add `{:easel, "~> 0.3.4"}` to
your dependencies and run `mix deps.get`; Mix recompiles Jidoka UI with the
board enabled. Easel provides its canvas hook at runtime, so the Quick start
stylesheet and hooks are enough. Restart the server after changing
dependencies. Save as `lib/my_app_web/live/flow_live.ex` and route
`live "/flow", FlowLive`.

```elixir
defmodule MyAppWeb.FlowLive do
  use MyAppWeb, :live_view

  alias Jidoka.UI.FlowBuilder.Graph

  def mount(_params, _session, socket) do
    read = %{id: "read", kind: "step", label: "Read changes"}
    check = %{id: "check", kind: "map", label: "Check files", data: "read"}
    {:ok, assign(socket, graph: Graph.new!("review", [read, check]), error: nil)}
  end

  def handle_event("edit", event, socket) do
    # Check that the user may edit this draft before you accept the change.
    case Graph.change(socket.assigns.graph, event) do
      {:ok, graph} -> {:noreply, assign(socket, graph: graph, error: nil)}
      {:error, reason} -> {:noreply, assign(socket, error: reason)}
    end
  end

  def render(assigns) do
    ~H"""
    <Jidoka.UI.Theme.scope class="p-6">
      <Jidoka.UI.FlowBuilder.board graph={@graph} on_change="edit" error={@error} />
    </Jidoka.UI.Theme.scope>
    """
  end
end
```

`/flow` shows a "Flow builder" board with two connected steps and an inspector.
Click **Add step** and the count changes from "2 steps" to "3 steps".
`Graph.change/2` checks step IDs, ports and dependencies, and returns an error
instead of a cycle. The draft keeps steps in `graph.nodes` and positions in
`graph.layout`; the host owns storage, conversion to a Jido Flow and execution.
Use one board ID per draft on a page. The
[Flow Builder guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/storybook-catalog.md#connect-a-flow-builder)
explains **Data**, **Needs** and **Result** connections.

### Describe a screen as data

A catalog lists the components and capabilities you trust, and a definition
written with the Spark DSL uses only those. This script defines both, fills
the bindings with data, assigns the screen to an Agent at revision 3 and
renders it as text. Save it as `screen.exs`.

```elixir
defmodule MyApp.ReviewCatalog do
  alias Jidoka.UI.SurfaceCatalog
  alias Jidoka.UI.SurfaceCatalog.{Basic, Capability}

  def catalog do
    basic = Basic.catalog()
    approve = Capability.new!(%{id: "release.approve", event: "release.approve", accepts: ["note"]})
    SurfaceCatalog.new!(basic.id, basic.components, %{"release.approve" => approve})
  end
end

defmodule MyApp.ReviewScreen do
  use Jidoka.UI, name: "release_review", catalog: MyApp.ReviewCatalog

  ui do
    root "root"
    node "root", "stack", children: ~w(title status actions)
    node "title", "heading", props: %{"text" => bind("/title"), "level" => 1}
    node "status", "notice", props: %{"title" => "Checks", "text" => bind("/checks")}
    node "actions", "action_bar", children: ["approve"]

    node "approve", "button",
      props: %{"label" => "Approve", "variant" => "primary"},
      events: %{"activate" => "approve"}

    intent "approve", capability: "release.approve", input: %{"release" => bind("/id")}
  end
end

owner = Jido.Agent.Address.new!(namespace: "my_app", id: "release-42")
data = %{"id" => "42", "title" => "Release 42", "checks" => "All 18 checks passed"}

region =
  MyApp.ReviewScreen.definition()
  |> Jidoka.UI.project!(data)
  |> Jidoka.UI.instantiate!(id: "review", owner: owner, revision: 3, catalog: MyApp.ReviewCatalog)

surface = Jidoka.UI.Surface.compose!("release-page", region, [])
{:ok, text} = Jidoka.UI.Renderer.Text.render(surface, catalog: MyApp.ReviewCatalog.catalog())
IO.puts(text)
```

It prints:

```text
# Release 42

Checks: All 18 checks passed

[Approve]
```

A component, prop or capability that the catalog lacks fails at compile time.
The same definition can come from a map with `Jidoka.UI.define/2` or from JSON,
as in [Check an agent proposal](#check-an-agent-proposal-before-rendering-it).
The [programmable UI guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/programmable-ui.md#render-a-control)
compares the same screen written in HEEx, the Spark DSL and JSON.

### Route a click to the Agent that owns it

`Jidoka.UI.route/3` turns a click into the owning Agent's address and a Signal
built from the trusted intent. Append this to `screen.exs` and run it again:

```elixir
click = %{surface_id: "release-page", region_id: "review", action_id: "approve"}

current = Jidoka.UI.Interaction.new!(Map.merge(click, %{region_revision: 3, values: %{"note" => "Ship it"}}))
{:ok, ^owner, signal} = Jidoka.UI.route(current, surface)
IO.inspect({signal.type, signal.data["input"]})

stale = Jidoka.UI.Interaction.new!(Map.put(click, :region_revision, 2))
{:error, error} = Jidoka.UI.route(stale, surface)
IO.inspect(error.code)

forged = Jidoka.UI.Interaction.new!(Map.merge(click, %{region_revision: 3, values: %{"release" => "99"}}))
{:error, error} = Jidoka.UI.route(forged, surface)
IO.inspect(error.code)
```

It adds three lines:

```text
{"release.approve", %{"note" => "Ship it", "release" => "42"}}
:stale_region
:unexpected_values
```

The Signal carries the bound release ID plus the one field the capability
accepts. A click from an older revision and a browser value outside `accepts`
are both rejected. Send the Signal to its owner, for example with `Jido.call/3`,
only after your own access check. The
[lifecycle example](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/examples/lifecycle/README.md)
delivers a routed Signal to a running Agent and rebuilds the screen at the new
revision.

### Show a programmable screen in a LiveView

`Jidoka.UI.LiveView.surface/1` renders a Surface, and its buttons send the
`jido_ui.action` event. Move the two modules from `screen.exs` into
`lib/my_app/review_catalog.ex` and `lib/my_app/review_screen.ex`. In v0.7.0 the
DSL looks up a catalog module from the same project before Mix has compiled it,
so add `Code.ensure_compiled!(MyApp.ReviewCatalog)` as the first line inside
`defmodule MyApp.ReviewScreen`. Then save this as
`lib/my_app_web/live/review_live.ex` and route `live "/review", ReviewLive`.

```elixir
defmodule MyAppWeb.ReviewLive do
  use MyAppWeb, :live_view
  alias Jidoka.UI

  def mount(_params, _session, socket) do
    owner = Jido.Agent.Address.new!(namespace: "my_app", id: "release-42")
    data = %{"id" => "42", "title" => "Release 42", "checks" => "All 18 checks passed"}
    projection = UI.project!(MyApp.ReviewScreen.definition(), data)
    region = UI.instantiate!(projection, id: "review", owner: owner, revision: 3, catalog: MyApp.ReviewCatalog)
    {:ok, assign(socket, surface: UI.Surface.compose!("release-page", region, []), routed: nil)}
  end

  def handle_event("jido_ui.action", params, socket) do
    with {:ok, interaction} <- UI.Interaction.from_params(params),
         {:ok, owner, signal} <- UI.route(interaction, socket.assigns.surface) do
      {:noreply, assign(socket, routed: "#{signal.type} → #{owner.id}")}
    else
      {:error, error} -> {:noreply, assign(socket, routed: "Rejected: #{error.code}")}
    end
  end

  def render(assigns) do
    ~H"""
    <UI.Theme.scope class="p-6">
      <UI.LiveView.surface surface={@surface} components={UI.ComponentSet} />
      <p :if={@routed} role="status">{@routed}</p>
    </UI.Theme.scope>
    """
  end
end
```

`/review` shows the "Release 42" heading, a "Checks" notice and a styled
**Approve** button. Click it and the page shows `release.approve → release-42`.
The example only displays the routed Signal. In your application, check that
the user may act, then send the Signal to its owner. `components={UI.ComponentSet}`
selects the themed Jidoka UI components; without it the default renderer emits
plain HTML. [Configuration essentials](#configuration-essentials) shows how to
make it the default, and the
[programmable UI guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/programmable-ui.md#render-a-control)
covers theme scopes around generated views.

### Check an agent proposal before rendering it

An authoring policy allows a subset of a catalog for one task: which
components, which bound data paths and which events. Send `policy.schema` to
the model, then check its answer with `Authoring.from_json/2`. Save as
`proposal.exs`.

```elixir
alias Jidoka.UI.Authoring

policy =
  Authoring.new!(Jidoka.UI.SurfaceCatalog.Basic,
    components: ~w(stack heading button),
    bindings: %{{"heading", ["text"]} => ["/case/title"]},
    events: %{{"button", "activate"} => "ui.inspect"}
  )

proposal = %{
  "name" => "case_view",
  "catalog" => "jido.ui.basic/v1",
  "root" => "root",
  "nodes" => %{
    "root" => %{"component" => "stack", "children" => ["title", "open"]},
    "title" => %{"component" => "heading", "props" => %{"text" => %{"$path" => "/case/title"}}},
    "open" => %{"component" => "button", "props" => %{"label" => "Open case"}, "events" => %{"activate" => "inspect"}}
  },
  "intents" => %{"inspect" => %{"capability" => "ui.inspect"}}
}

{:ok, definition} = Authoring.from_json(policy, Jason.encode!(proposal))
IO.inspect(Map.keys(definition.nodes))

leaky = put_in(proposal, ["nodes", "title", "props", "text"], %{"$path" => "/case/owner_email"})
{:error, error} = Authoring.from_json(policy, Jason.encode!(leaky))
IO.inspect({error.code, Exception.message(error)})
```

It prints:

```text
["open", "root", "title"]
{:invalid_candidate, "Candidate is outside the host policy"}
```

The second proposal binds a path the policy does not allow, so it never becomes
a Definition. Adding a component outside the policy, such as a notice, fails
the same way. Candidates are limited to 64 KiB, 128 nodes and 32 intents. The
[programmable UI guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/programmable-ui.md#check-a-proposal)
covers freezing, storing and reopening checked definitions, and
[recipes](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/programmable-ui.md#compose-a-block)
for compact agent layouts.

### View the gallery

The Storybook gallery shows every component and block with live previews. It
runs from a checkout of the tag and needs Elixir 1.20 with a compatible
Erlang/OTP release. It uses sample data and no external services.

```sh
git clone --branch v0.7.0 https://github.com/agentjido/jidoka_ui.git
cd jidoka_ui/storybook
mix deps.get
mix phx.server
```

Open `http://localhost:4013/storybook`. Set `JIDOKA_STORYBOOK_PORT` if port
4013 is in use, and restart Storybook after changing Elixir source.

- **Overview** opens in the Mineral palette with live controls in light and
  dark modes. **Reset** restores the shared sample data.
- **Blocks** lists task-sized examples. **Start** shows a short HEEx call;
  **Spark DSL** under **All formats** lists recipes, and **Compare sources**
  previews HEEx, Spark and JSON side by side.
- **Components** shows one public function at a time. Search for
  `Chat.message` or `Button.button`, pick a variation, and select **API** for
  its attributes and slots.
- **Design System** shows visual foundations and one live preview per
  component story. **Examples** links application and marketing pages.

The header switches color mode (Light, Dark or System) and the 13 palettes,
and the palette is kept in the story URL. **Preview density** and **Preview typography** on Design System
let you compare the default and compact settings separately. The preview palette menu in Blocks and Components
includes **Studio (custom)** for checking a custom palette. Templates
under `/storybook/templates/` show complete screens: `advanced_chat`,
`operations_room`, `cases_workbench`, `browse_and_inspect`,
`agent_run_review`, `appearance`, `activity`, `settings_controls`,
`evidence_content`, `declarative_table`, `declarative_form` (both use Gervaz),
`authentication`, `inference`, `marketing` and `release_journal`. The
[Storybook catalog guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/storybook-catalog.md)
explains how to connect each block in a host.

### Try the example applications

The tag's `examples/` directory holds complete apps that use a local copy of
the package. From the checkout above, with Elixir 1.20 and OTP 29:

```sh
cd examples/northline
mix deps.get --check-locked
mix phx.server
```

Northline opens at `http://localhost:4015/`: a LiveView workspace with sample
data where you change the palette, add a product, or open an order and reply
to its support ticket. The
[examples index](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/examples/README.md)
also covers the one-page Phoenix starter, a static HTML page, programmable
blocks, and a lifecycle script that repairs a proposal, freezes a release and
routes an interaction through two Agents.

## Configuration essentials

To make the themed components the default for every `UI.LiveView.surface/1`,
set them once in `config/config.exs`:

```elixir
config :jidoka_ui, Jidoka.UI.LiveView, components: Jidoka.UI.ComponentSet
```

A surface can still pass `components=` or `theme=` to override the default.

Theme settings:

- The defaults are the Mineral palette, system color mode, default density and default typography.
  Use `palette="standard"` to keep the earlier blue palette; the
  [migration log](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/reference/migration-log.md#mineral-defaults)
  lists the visible changes.
- An existing `jidoka-ui` wrapper can set `data-jidoka-theme`,
  `data-jidoka-palette`, `data-jidoka-density` and `data-jidoka-typography` directly from the host's
  appearance settings.
- The [chat and themes guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/chat-and-themes.md)
  covers custom palettes and the theme editor.

Assets:

- The package ships CSS, fonts and JavaScript modules. Let the host's asset
  build bundle and minify them, and keep the Elixir, CSS and JavaScript at the
  same revision.
- A page that renders only static markup can skip the hooks.
- If you compile the CSS somewhere other than `/assets/css/app.css`, set the
  fonts plug's `at:` to the directory that holds the compiled stylesheet.
- To load the modules without a bundler, serve the package's `priv/static`
  with `Plug.Static` and keep its directory structure. Storybook works this way.

## When to use something else

- Use the core components and daisyUI that `mix phx.new` generates when you
  need only generic controls and can't take a Jido 3 prerelease dependency.
- Use [Mishka Chelekom](https://mishka.tools/chelekom/docs/headless) directly
  when you want its generated components without Jido. Many Jidoka UI controls
  start from it.
- Use Gervaz with the adapter above when Ash resources should define your
  tables and forms; Jidoka UI then supplies the controls.
- Use [Jidoka](https://hex.pm/packages/jidoka) or Jido to build the agents
  themselves. Jidoka UI only renders their screens and routes clicks to them.

## Documentation

The documentation lives in the repository; v0.7.0 has no HexDocs site.

- [Programmable UI guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/programmable-ui.md): migrate from `Jido.UI`, check proposals, use blocks and recipes.
- [`Jidoka.UI` module](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/lib/jidoka_ui.ex): the programmable API and its authoring path.
- [Storybook catalog guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/storybook-catalog.md): connect each block and component in a host.
- [Chat and themes guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/chat-and-themes.md): custom palettes and reusable chat rooms.
- [Inference Selector guide](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/guides/inference-selector.md): connect a model picker to discovery, test requests and settings.
- [Keyboard contracts](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/reference/keyboard-contracts.md): keys, roles and focus for each interactive component.
- [Examples index](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/examples/README.md): run Northline, the Phoenix starter and the lifecycle script.
- [Documentation index](https://github.com/agentjido/jidoka_ui/blob/v0.7.0/docs/README.md): every guide, reference and plan.

## Versions and support

- Current release: 0.7.0, installed from the `v0.7.0` Git tag; not published
  on Hex. Jidoka UI is pre-1.0, so any 0.x tag can change the API. Upgrade
  notes are in each changelog entry.
- Supported: Elixir 1.18 or later, as `mix.exs` requires. CI tests Elixir 1.20
  on OTP 29 only.
- Maintenance: fixes land on `main` and ship in the next tag. Earlier tags,
  including 0.6.0, which predates the combined package, get no fixes.
- Security: report a vulnerability through
  [GitHub private vulnerability reporting](https://github.com/agentjido/jidoka_ui/security/advisories/new),
  not in a public issue. The [security policy](https://github.com/agentjido/jidoka_ui/blob/main/SECURITY.md)
  says what to include and what to expect.
- Release notes are in the [changelog](https://github.com/agentjido/jidoka_ui/blob/main/CHANGELOG.md).

## Community and contributing

- [Join the Jido Discord](https://jido.run/discord)
- [Report an issue](https://github.com/agentjido/jidoka_ui/issues)
- [Contributing](https://github.com/agentjido/jidoka_ui/blob/main/CONTRIBUTING.md): checks, design tokens, generated components and release checks
- [Contributors](https://github.com/agentjido/jidoka_ui/blob/main/CONTRIBUTORS.md)

## License

[Apache-2.0](https://github.com/agentjido/jidoka_ui/blob/main/LICENSE). Generated
components, the Jido UI code and the fonts keep their own licenses; see the
[third-party notices](https://github.com/agentjido/jidoka_ui/blob/main/THIRD_PARTY.md).
