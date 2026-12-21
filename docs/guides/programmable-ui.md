# Use programmable UI

Unreleased, reviewed 2026-12-13. Use these steps to render the same
controls from HEEx, Spark or an agent proposal.

## Choose a provider

Use `:jidoka_ui` for all UI code. The combined package requires Jido
3.0.0-beta.3, Spark, Zoi and JSV, including for HEEx hosts. The `v0.6.0`
tag predates this change. Pin a tested revision that includes the new
namespace. Existing component calls such as `Jidoka.UI.Button.button/1`
stay the same.

1. Save the host revision, configuration and lock file. Use `mix deps.tree`
   to find direct and indirect dependencies on `:jido_ui`.
2. Remove `:jido_ui` and change the `:jidoka_ui` dependency in one step.
   Check that the host supplies a compatible Jido version. Use a fresh build
   directory to detect references to old modules.
3. Update aliases, struct matches, DSL calls and renderer configuration.
   The table gives the exact changes. Build a new trusted context with
   `Jidoka.UI.Builder.catalog_context!/2` for each catalog.
4. Run `mix deps.get` and check the lock file. Compile and run the host
   tests. `Application.get_application(Jidoka.UI.LiveView)` and
   `Application.get_application(Jidoka.UI.Button)` must both return
   `:jidoka_ui` after the application loads.
5. Run the [v1 fixture checks](../../test/programmable/compatibility_test.exs)
   in this package. Check a real host action, a denied action and a stale
   revision. Keep data and decisions about access in the host.

| Old Elixir API | Current API |
| --- | --- |
| `Jido.UI` and `use Jido.UI` | `Jidoka.UI` and `use Jidoka.UI` |
| `Jido.UI.Catalog`, `.Basic` and `.Capability` | `Jidoka.UI.SurfaceCatalog`, `.Basic` and `.Capability` |
| `Jido.UI.Definition` and other `Jido.UI.*` modules | Replace the prefix with `Jidoka.UI.` |
| `config :jido_ui, Jido.UI.LiveView` | `config :jidoka_ui, Jidoka.UI.LiveView` |

Keep `Jido.Codec`, `Jido.Catalog`, agent addresses and signals in Jido.
The v1 identifiers `jido.ui.definition`, `jido.ui.release` and
`jido.ui.snapshot` stay the same. Keep the original catalog IDs and
digests. Keep LiveView events `jido_ui.action` and `jido_ui.selector`.
Reopen saved documents through the codec. Rebuild runtime structs from
those documents when changing versions.

To roll back, restore the host revision, configuration and lock file.
Rebuild in a clean directory and repeat the checks. Keep records and
the previous catalog. Only activate snapshots that the restored host
can open.

## Render a control

Use `<Jidoka.UI.Button.button>Save</Jidoka.UI.Button.button>` directly.
This call requires no agent or surface. For generated views, keep the same
[theme scope](chat-and-themes.md) around the LiveView renderer.

~~~heex
<Jidoka.UI.Theme.scope mode="light" palette="plum">
  <Jidoka.UI.LiveView.surface surface={@surface} components={Jidoka.UI.ComponentSet} />
</Jidoka.UI.Theme.scope>
~~~

Use `Jidoka.UI.Catalog` for support status and ownership. Use
`Jidoka.UI.SurfaceCatalog` for schemas and capabilities and `Jido.Catalog` for
codec registration. The Basic ID is still `jido.ui.basic/v1`.
The [comparison](../../storybook/stories/programmable.story.exs) shows
the [handwritten HEEx](../../storybook/lib/demo/manual_review.ex),
[Spark DSL](../../storybook/lib/demo/review_surface.ex) and
[JSON candidate](../../storybook/priv/fixtures/review.json). Radio groups
use a separate name per node. Keep the selected value in projection
metadata under `%{"choices" => %{node_id => value}}` when a patch replaces
the controls.

## Check a proposal

Build the [policy](../../lib/jidoka_ui/authoring.ex) in server code. The
default allows no components. Supply only the components, event pairs and
binding paths for this actor and task. Use `:item` for a list item in the
property path. Build the policy once and send only `policy.schema` to the
model. The general `Jidoka.UI.Builder.output_schema/1` has no host policy.

- Use `Jidoka.UI.Authoring.from_json(policy, json)` for candidate JSON.
  Use `validate(policy, module.definition())` for Spark. Both return the
  same canonical definition. Candidates have a 64 KiB limit, 128 nodes,
  32 intents and one parent per child.
- Use `freeze(policy, definition, application_id: id, goal: goal)` to
  validate again and run the Jidoka UI Builder. Keep the resulting Release
  and its digest. Group routes with `Jidoka.UI.Snapshot.freeze/2`.
- Open stored v1 definitions with `decode(policy, document)`. This operation
  uses Jido.Codec, checks the trusted catalog and applies the host policy.
  A successful codec read alone cannot authorize a screen. Existing trusted
  documents outside the candidate subset still use their original catalog
  and `Release.open/2` or `Snapshot.open/3`.
- Project only the data the actor can see. Bindings resolve at instantiation.
  Supply the committed revision and owner address on the server. Check
  resolved values before rendering. Route the event with
  `Jidoka.UI.Interaction.route/2` against the server-held surface. Check the
  owner, current access, current revision, permitted fields and request key
  again before acting. A routed signal is a request. The host decides
  whether to run it.

## Try the compound controls

The opt-in catalog `jidoka.ui.blocks/v1` adds seven controls. Use
`Jidoka.UI.BlockSet` for this renderer. Keep the host data separate from
the definition. The [example DSL](../../examples/blocks/definition.ex),
[JSON](../../examples/blocks/candidate.json) and
[projection](../../examples/blocks/data.json) use the same fields as the
[tests](../../test/programmable/block_set_test.exs).

~~~elixir
policy = Jidoka.UI.Blocks.policy!(
  ["stack", "review.scope", "review.evidence"],
  [{"review.scope", "inspect"}]
)
~~~

| Node | Host projection | Host can enable |
| --- | --- | --- |
| review.scope | /review/scope | Inspect |
| review.evidence | /review/evidence | Inspect |
| record.list | /record/list | Edit, Next, Previous |
| record.form | /record/form | Create or Update |
| chat.transcript | /chat/transcript | Earlier messages |
| chat.composer | /chat/composer | Send |
| inference.selector | /inference/selector | Change, Test, Save |

Each block requires its data binding. The host supplies the labels, safe
opaque IDs and bounded values. Use a stack to compose a room. Keep drafts,
history, delivery, provider credentials and storage in the host. Enable only
the events required by the task. Use `BlockSet.selector_interaction/2` for
the selector and `Interaction.from_params/1` for the other controls.
Recheck the source and model with `Inference.selection/2` before use.

Use **Compare sources** in the [block comparison](../../storybook/stories/programmable_blocks.story.exs)
to see the [HEEx example](../../storybook/lib/demo/manual_blocks.ex)
beside the Spark and JSON previews. All three use the same test data.
Test an invalid form, a denied action, a failed send and a late probe
result. Keep the last saved setting when a test fails. Give each room its
own draft and retry key. A room uses a stack, transcript and composer.
It adds no new catalog entry.

## Compose a block

Use a recipe when the same task needs a developer layout and an agent proposal.
Keep the markup in the HEEx components. A recipe selects controls and their
order. It adds no component type, operation or saved document format.

| [Built-in recipe](../../lib/jidoka_ui/recipes.ex) | Controls | Host responsibility |
| --- | --- | --- |
| [Small Chat Room](../../lib/jidoka_ui/recipes/small_chat_room.ex) | History and composer | Isolate drafts by room. Check access and deduplicate sends. |
| [Decision Log](../../lib/jidoka_ui/recipes/decision_log.ex) | Page and form | Supply visible and writable fields. Keep the saved name `decisions` and IDs `list` and `form`. |
| [Approval Review](../../lib/jidoka_ui/recipes/approval_review.ex) | Scope and evidence | Allow inspection only. Make approval a separate host decision. |
| [Record Editor Workspace](../../lib/jidoka_ui/recipes/record_workbench.ex) | Heading, page and form | Filter the current page and check that an edited row is still visible. |
| [Inference Settings](../../lib/jidoka_ui/recipes/inference_settings.ex) | Source and model selector | Test and save an allowed pair. Keep keys and test results in the host. |

For an ordinary LiveView, use the HEEx components directly.

~~~heex
<Jidoka.UI.Collection.record_page id="decisions" page={@page}
  on_previous="previous" on_next="next" on_edit="edit" />
<Jidoka.UI.RecordEditor.field_form id="decision" label="New decision"
  fields={@fields} on_submit="save" />
~~~

The list sends the row ID as `id`. The form sends fields under `record`.
Omit the handlers for a read-only view. See the [page and field data](../../examples/blocks/data.json).

For a new layout, declare one stack. This example uses different IDs from
the built-in Decision Log. Keep the original IDs when reopening a saved view.

~~~elixir
defmodule MyLog do
  import Jidoka.UI.Recipe

  block :decision_log do
    stack do
      heading "Decisions"
      record_list :decisions
      record_form :decision
    end
  end
end
~~~

The macro builds a Spark definition. An agent can propose the same layout.

~~~json
{
  "block": "decision_log",
  "children": [
    {"heading": "Decisions"},
    {"record_list": "decisions"},
    {"record_form": "decision"}
  ]
}
~~~

Build the policy on the server. Give the agent the compact schema from
`Recipe.schema(policy)`. Always check the proposal against the policy.
The block name identifies the layout. It cannot select a module or grant access.

~~~elixir
alias Jidoka.UI.{Authoring, Blocks, Recipe}

policy = Blocks.policy!(~w(stack heading record.list record.form), [
  {"record.list", "previous"}, {"record.list", "next"}, {"record.list", "edit"},
  {"record.form", "create"}, {"record.form", "update"}
])

{:ok, definition} = Authoring.validate(policy, MyLog.definition())
json = Jason.encode!(MyLog.recipe())
{:ok, ^definition} = Recipe.from_json(policy, json)
~~~

Handle an error before rendering or saving an agent proposal. Only freeze
the validated definition. Keep using the v1 codec to store or restore it.
Compact input permits up to 16 KiB and 16 children. Use unique IDs. Reserve
`root`, `heading` and `text`. Headings and text accept up to 256 characters.
The seven compound shortcuts use fixed data paths and events. For nested
layouts, a subset of events or different intent names, use the full DSL.

Open [Blocks](http://localhost:4013/storybook/block_library).
Use **Start** for the short HEEx call. It uses local event names. The host
maps those events to its own permitted actions.
Select **Spark DSL** in the format filter to list the approved recipes.
Select **Both** to read and copy the HEEx controls and the Spark definition.
Stories marked **HEEx only** have no published recipe in this catalog.
Use **Compare sources** to try the same operation in all three views.
**HEEx** shows the direct controls. **Configuration** shows their current
sample data. **Events** lists the requested operations. Try light and dark
with one preset and Studio. Check compact spacing, denied actions and a failed send. Changing recipes starts
a fresh example and rejects actions from the old view.
