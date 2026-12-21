# Jidoka UI

Use `Jidoka.UI` for Phoenix components, themes, reusable blocks and
programmable surfaces. The Mix dependency is `:jidoka_ui`. Use HEEx
directly or build the same controls with Spark DSL and validated JSON.

The development version requires Jido `3.0.0-beta.3`. The standalone
`Jido.UI` modules have moved to `Jidoka.UI`. Read the
[upgrade and authoring guide](docs/guides/programmable-ui.md#choose-a-provider)
before you change a dependency or open a saved UI.

See the [changelog](CHANGELOG.md) for changes since the last tag and the
[documentation index](docs/README.md) for guides and plans.

## Try the examples

Start with [Northline](examples/northline/README.md) to see Jidoka UI in a
complete LiveView workspace. Change the palette, add a product or open an
order and reply to its support ticket. The app uses sample data.

Use the [Phoenix starter](examples/phoenix/README.md) to connect your first
component, stylesheet and hooks. The [examples index](examples/README.md)
also covers static HTML, programmable blocks and the UI lifecycle.

## View the gallery

Use Elixir 1.20 with a compatible Erlang/OTP release to run the gallery.

~~~sh
cd storybook
mix deps.get
mix phx.server
~~~

[**Overview**](http://localhost:4013/storybook) opens with the Mineral palette.
Compare live controls in light and dark modes. Filter the rows, select records,
and enter an unused alias to enable **Save example**. Both panels share the
sample data. **Reset** restores it. Choose **Slate**, **Paper**, or **All themes**
to compare other palettes.

[**Blocks**](http://localhost:4013/storybook/block_library) opens with 23 tasks.
Search all 83 entries by name or select a group. **Start** shows a short
HEEx call. **Configuration** and **Events** explain the example. Select **Spark DSL** under **All formats** to find
recipes. Select **Both** to read HEEx and Spark DSL together. Select
**Compare sources** to try the HEEx, Spark and JSON previews.
See [how to use a recipe](docs/guides/programmable-ui.md#compose-a-block).

[**Components**](http://localhost:4013/storybook/component_library)
shows one of 218 public functions at a time. Search for `Chat.message` or `Button.button`.
Choose a variation to see its preview and HEEx. Select **API** for attributes
and slots. Select **Open story** for the full example.

The [**Design System**](http://localhost:4013/storybook/component_review) shows
visual foundations and one live preview for each component story.
[**Examples**](http://localhost:4013/storybook/block_examples) links to
application and marketing pages. Quick search includes the original stories.

The two libraries share preview controls for mode, palette and density.
Select Studio to check a custom palette. Changing mode keeps the selected palette.

The header has separate controls for color mode and palette. Light, Dark, and
System apply to the gallery and its previews. The palette menu applies one of
the 12 palettes and includes that choice in the story URL. Use
**Preview density** on Design System to compare Default and Compact.

- [Programmable UI](http://localhost:4013/storybook/programmable) compares HEEx, Spark and JSON.
- [Block Examples](http://localhost:4013/storybook/block_examples) groups tasks by chat, settings and review.
- [Custom themes and chat](docs/guides/chat-and-themes.md) explains the local
  editor, two-room example, choice card and conversation search.
- [Advanced chat](http://localhost:4013/storybook/templates/advanced_chat) shows
  room drafts, prompt shortcuts, queue and steer controls, voice controls,
  and a versioned handoff brief. See the [design comparison](docs/inbox/docs/advanced-chat.md).
- [Operations room](http://localhost:4013/storybook/templates/operations_room) shows
  a chat room with agent responses, evidence, approvals, and threads. See the
  [AI Chat component inventory](docs/inbox/docs/chat-components.md).
- [Cases workbench](http://localhost:4013/storybook/templates/cases_workbench) shows
  filters, LiveView streams, selection, evidence, and an approval preview.
- [Browse and inspect](http://localhost:4013/storybook/templates/browse_and_inspect)
  shows date and source filters, a resizable inspector, and a narrow-screen drawer.
- [Agent run review](http://localhost:4013/storybook/templates/agent_run_review)
  shows a revisioned approval, permission scope, failure, and stale approval.
- [Appearance](http://localhost:4013/storybook/templates/appearance) shows the three
  color modes, 12 palettes, and two densities.
- [Activity](http://localhost:4013/storybook/templates/activity),
  [Settings controls](http://localhost:4013/storybook/templates/settings_controls),
  and [Evidence content](http://localhost:4013/storybook/templates/evidence_content)
  show the rest of the shared workbench patterns.
- [Declarative table](http://localhost:4013/storybook/templates/declarative_table) and
  [Declarative form](http://localhost:4013/storybook/templates/declarative_form) use
  Gervaz with the same public components.
- [Authentication](http://localhost:4013/storybook/templates/authentication) shows
  sign-in, registration, password recovery, and verification. See the
  [Ash Authentication integration guide](docs/inbox/docs/authentication.md).
- [Inference settings](http://localhost:4013/storybook/templates/inference) shows
  searchable sources, test and scan results, and bounded run settings. It uses
  the [Inference Selector](lib/jidoka_ui/inference.ex) with sample data.
  See the [integration guide](docs/guides/inference-selector.md) for the
  event mapping and host responsibilities.
- [Marketing landing page](http://localhost:4013/storybook/templates/marketing)
  shows a responsive header, hero, product preview, feature grid, pricing, and
  FAQ. The [release journal](http://localhost:4013/storybook/templates/release_journal)
  shows an article, related guides, and release notes.
  [Marketing components](storybook/stories/components/marketing) also include
  an example signup form.

Set `JIDOKA_STORYBOOK_PORT` if port 4013 is in use. Restart Storybook after
changing Elixir source. See the [component inventory](docs/inbox/docs/hozen-components.md)
and the [design standards](docs/inbox/docs/design-standards.md).

## Add the Git dependency

To try the combined package before the next tag, use the local path below.
For a shared build, pin `ref:` to the full commit ID after the changes are
available in the Git repository. Keep the host lock file with the host code.

Jidoka UI releases use tags in the public
[agentjido/jidoka_ui repository](https://github.com/agentjido/jidoka_ui).
For the last tagged version, add this entry to `deps/0` in the host
project's `mix.exs`. This tag predates the combined package and recipes.

~~~elixir
{:jidoka_ui, github: "agentjido/jidoka_ui", tag: "v0.6.0"}
~~~

Run `mix deps.get` and commit the updated `mix.lock` in the host project.
The package requires Elixir `~> 1.18`, Phoenix `~> 1.8.0`, and Phoenix
LiveView `~> 1.2`.

For local development, use a path dependency.

~~~elixir
{:jidoka_ui, path: "../jidoka_ui"}
~~~

Import the package stylesheet from the host's assets/css/app.css.

~~~css
@import "../../deps/jidoka_ui/priv/static/jidoka_ui.css";
~~~

You can also serve `jidoka_ui.css` and the adjacent `jidoka_ui/` directory
with Plug.Static from the jidoka_ui application. Storybook uses this method.
The stylesheet uses plain CSS and supports Tailwind 4 imports. The generated
component skin uses CSS `@scope` to keep its rules inside the theme wrapper.

The package includes the Latin subsets of Inter and JetBrains Mono with
their SIL Open Font Licenses. If you compile the CSS to `/assets/css/app.css`,
serve the font directory next to that file. Put this plug before the host's
static plug. Set `at` to the directory that contains your compiled stylesheet.

~~~elixir
plug Plug.Static,
  at: "/assets/css",
  from: {:jidoka_ui, "priv/static/jidoka_ui"},
  only: ~w(fonts)
~~~

Alias `Jidoka.UI` as `UI` in your Phoenix module and wrap the area that uses
the components in `UI.Theme.scope`. The defaults are Mineral, system color
mode, and default density. Use `palette="standard"` to retain the previous
blue palette. See the [migration log](docs/reference/migration-log.md#mineral-defaults).

~~~heex
<UI.Theme.scope>
  <UI.Button.button variant="secondary" phx-click="review">Review</UI.Button.button>
  <UI.Badge.badge tone="warning">Needs review</UI.Badge.badge>
</UI.Theme.scope>
~~~

An existing `jidoka-ui` wrapper can use `data-jidoka-theme`,
`data-jidoka-palette`, and `data-jidoka-density` directly. Bind the values
to the host's appearance settings.

Register the package hooks in the host LiveSocket to activate the interactive
controls. For a Git dependency, a standard Phoenix `assets/js/app.js` uses
this import.

~~~js
import { hooks as jidokaHooks } from "../../deps/jidoka_ui/priv/static/jidoka_ui/hooks.js";

const liveSocket = new LiveSocket("/live", Socket, {
  hooks: { ...jidokaHooks, ...colocatedHooks, ...Hooks },
  params: { _csrf_token: csrfToken },
});
~~~

The package ships CSS, fonts and JavaScript modules. Use the host's existing
asset build to bundle and minify them. You can omit the hooks on a page that
only uses static markup. Keep the Elixir, CSS and JavaScript at the same revision.

For a path dependency, use its actual path. For an unbundled module import,
serve the package's `priv/static` through `Plug.Static` and preserve its
directory structure. If the host
already registers Chelekom hooks, check the shared names in
[hooks.js](priv/static/jidoka_ui/hooks.js) and register one compatible
implementation of each name.

## Edit a flow with Easel

Open [Flow Builder](http://localhost:4013/storybook/blocks/application/flow_builder).
Select **Load jury** to edit the deliberation example. Select **Result** on
one step and **Data** or **Needs** on another. **Reset** restores the release
review. The example keeps the draft in the LiveView session.

Use this checkout for the block. Add `{:easel, "~> 0.3.4"}` to the host's
dependencies and run `mix deps.get`. Use the stylesheet and hooks above.
Easel provides its canvas hook at runtime. Other blocks work without Easel.
See [the host example](docs/guides/storybook-catalog.md#connect-a-flow-builder).

## Group content on a dashboard

Use `UI.Layout.panel surface="inline"` for page sections such as recent
orders or activity. Use the parent layout gap to separate the sections.
Use `UI.Data.metric_group` to put related metrics on one surface with thin
dividers, and `UI.Table.table surface="inline"` to place a table directly on
that surface or on the page.

## Render a data table

Use `Jidoka.UI.Table.data_table/1` with a list of records or a LiveView stream.
Declare columns with `:col` slots. Pass the current sort and selection from the
host LiveView, and handle events in that LiveView. Place filter, bulk action,
and pagination controls around the table as needed.

See [Operations Records](storybook/stories/templates/collection_tools.story.exs)
for a streamed table with sorting, selection, and pagination.

## Compose a Gervaz layout

Install Gervaz in the application that uses Ash. Keep the adapter next to that
application's resources and layouts. Use MishkaGervaz.Behaviours.UIAdapter and
override the callbacks the layout needs. Gervaz delegates other callbacks to its
Tailwind adapter. Select the adapter in the resource's table or form.

~~~elixir
presentation do
  ui_adapter MyAppWeb.GervazUI
end
~~~

- [The example adapter](storybook/lib/demo/gervaz.ex) maps Gervaz text
  buttons, badges, and basic form fields to Jidoka UI.
- [The table template](storybook/lib/demo/release_table.ex) passes the Gervaz
  stream and its DOM ID to `data_table/1`. Sort events target the Gervaz
  LiveComponent, which handles filtering, sorting, and row actions.
- [The form story](storybook/stories/templates/declarative_form.story.exs) places a
  Gervaz group in UI.Layout.panel with a UI.Button submit button. Gervaz
  handles validation and runs the Ash action.
- [The Ash resource](storybook/lib/demo/release_task.ex) declares both
  interfaces with in-memory data. See the [Gervaz adapter docs](https://mishka.tools/gervaz#adapters).

Load the Gervaz styles and hooks for features that use them. Phoenix
Storybook, Ash, and Gervaz are dependencies of the separate gallery app.

## Add or upgrade a component

Public component families live in lib/jidoka_ui/. The namespace entry point
is lib/jidoka_ui.ex. Chelekom's generated code lives in
lib/jidoka_ui_web/components/ and uses the Jidoka.UI.Chelekom namespace.
The shared theme is in priv/static/jidoka_ui.css.

Use the [Chelekom stories](storybook/stories/components/chelekom) for the
generated modules and their HEEx. For dependent selects and number fields,
change the component ID on a server reset to replace the hook with the new
value and settings. Keep the ID stable during normal edits. Bind `value` and
`on_change` for tabs that must stay selected across LiveView updates. For tooltip
content that describes a real button or link, set `focusable_trigger={false}`
and put `aria-describedby="<tooltip-id>-popup"` on that control.

Set `search_sources` on `Jidoka.UI.Inference.selector/1` for larger source
lists. It uses the same form fields and events as the native-select version.

Use [Command palette](storybook/stories/components/actions/command_palette.story.exs)
to bind command IDs to host actions. Use [Date picker](storybook/stories/components/forms/date_picker.story.exs)
for a calendar or [Date range](storybook/stories/components/forms/date_range.story.exs)
for two native dates. The [reorder list](storybook/stories/components/collections/reorder_list.story.exs)
shows keyboard move controls and optional pointer drag. The host owns the order.

1. Start with the [Chelekom headless catalog](https://mishka.tools/chelekom/docs/headless)
   for a new shared control. Reuse its markup, slots, and behavior, and apply
   Jidoka UI tokens. Use native HTML for controls that already meet the need.
2. Use the generated API directly when it fits. Add a wrapper when a shared
   default, integration fix, or compatibility contract needs one. Add a story
   under `storybook/stories/components/` and check the keyboard behavior.
   Use `storybook/stories/blocks/` for reusable sections and
   `storybook/stories/templates/` for complete workflows. Include copyable
   HEEx and host event examples. Follow the
   [Storybook catalog guide](docs/guides/storybook-catalog.md).
3. Keep regeneration steps in [scripts/generate](scripts/generate). The
   [asset script](scripts/chelekom_assets.exs) applies the
   [keyboard fixes](scripts/chelekom-hooks.patch) in a temporary directory.
   Keep the local `escape_stack.js` helper. If the patch fails, compare the
   changed upstream hooks and update the patch before retrying. Check slots,
   markup, focus and [keyboard behavior](docs/reference/keyboard-contracts.md)
   before an upgrade. Keep existing tags fixed.

~~~sh
mix deps.get
scripts/generate
mix format --check-formatted
mix compile --warnings-as-errors
mix test
~~~

Run mix format --check-formatted and mix compile --warnings-as-errors in the
Storybook app as well. See [Chelekom source attribution](THIRD_PARTY.md).

## Contribute

Read the [contribution guide](CONTRIBUTING.md) for the test groups, token
source, asset generation and package checks. See the [contributors](CONTRIBUTORS.md).

## License

Jidoka UI uses the [Apache License 2.0](LICENSE). See the
[third-party notices](THIRD_PARTY.md) for Chelekom, Jido UI and the fonts.
