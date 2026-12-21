---
title: Jidoka UI chat blocks and themes
status: proposed
last-reviewed: 2026-12-12
roadmap-id: jidoka-ui-first-supported-release
baseline: a8daf71
---

# Chat blocks and themes

**Update for the local candidate.** See the [implementation and checks](2026-12-12-implementation.md)
and [integration guide](../guides/chat-and-themes.md). The descriptions
of current behavior below refer to the v0.6.0 baseline.

**Goal.** Let a Phoenix developer put a small conversation in a page,
choose a preset or a custom theme, and add tools as needed. Use the same
blocks for a full agent workspace. Keep the host in control of each action.

[Six milestones](2026-12-12-component-roadmap.md) ·
[Agent assignments](2026-12-12-component-backlog.csv) ·
[Owner decisions](jidoka-ui-roadmap.csv)

## Where to start

1. Give the existing nine palettes one source. Test a tenth, custom
   palette beside Plum. Use one chat and the Inference Selector to check both.
2. Bring the **choice card** from Jidoka into a local Storybook example.
   It occurs in the transcript, the thread root and the full message view.
   It has one small event and a visible result. Compare all three uses.
3. Build the **small room** from the current header, transcript, message
   and composer. Prove a reply, a failed post and a retry in two rooms.
   Then add attachments, threads, search and agent work as separate options.
4. Have a second host use the same examples. Measure the host code that
   goes away. Promote only the parts that need the same behavior in both.
   A good outcome can be a documented recipe with no new public function.

This plan covers the public UI package. No product change or release has
approval here. The counts below describe source at the two local revisions.

## What exists

Jidoka UI v0.6.0 at `a8daf71` exports 24 [Chat functions](../../lib/jidoka_ui/chat.ex).
Jidoka at `ec0a4a6` pins that same tag and revision in `mix.exs` and
`mix.lock`. Its chat components and live template reference 16 directly.
That count includes preview paths. It measures reuse in source only.

| Direct references under `UI.Chat` | Other public functions to compare |
| --- | --- |
| room_header, participants, transcript, divider | room |
| message, rich_content, preview_card, disclosure | receipt, code_sample, reply_context |
| composer, draft_items | context_scope |
| action_menu, reactions, activity_status, queue, steps, request_card | thread_link, panel, recovery |

The [chat hooks](../../priv/static/jidoka_ui/chat.js) and
[hook entry point](../../priv/static/jidoka_ui/hooks.js) already support
scroll position, the editor and suggestions. Use one registration per hook.
Reuse [advanced chat](../../storybook/stories/templates/advanced_chat.story.exs),
[operations room](../../storybook/stories/templates/operations_room.story.exs)
and [chat context](../../storybook/stories/blocks/application/chat_context.story.exs).
Tag each behavior as **host verified**, **host source**, **fixture** or
**proposal**. Queue, Steer, voice, reactions, menu actions and thread
resolution need individual proof. Some examples have disabled controls.

## Block catalog

A **component** has one purpose. A **block** helps a user finish a task.
A **recipe** shows how to assemble existing components and handle events.
A **template** shows how blocks share a page. Keep these labels in one
catalog. Link to the existing function or example from each entry.
Use `UI.Chat`, `UI.Theme` and `UI.Inference` as the entry points.
Avoid a second wrapper namespace for the same functions.

### Chat

Each row describes a candidate for the Blocks catalog. Start with a recipe.
The host files below are relative to `lib/jidoka_web/components/chat/`.
**Live** means `lib/jidoka_web/live/chat_live.html.heex`. The adjacent
`chat_live.ex` handles events. Keep host source and data out of the package.

| Block | Start from | Shared UI and host boundary | Test before use | Tasks |
| --- | --- | --- | --- | --- |
| Choice card | request.ex · request_card, Data.facts | Show a question, facts, choices and the selected answer. The host decides who can respond and confirms the answer. | Answer twice. Reopen a stale view. Preserve the winning answer. | C03, C04 |
| Message row | message.ex · message, receipt, reply_context | Show author, time, quote, status, actions and details. The host supplies identity, ownership and localized labels. | Compare the same message in the room, thread and detail. Distinguish stopped from failed. | C05 |
| Rich reply | rich_text.ex · rich_content, code_sample | Show plain partial text and safe final content. The host parses cards, sanitizes Markdown and permits links. | Split a card fence across chunks. Copy multiline code. Handle denied clipboard access. | C06 |
| Live transcript | Live · transcript, divider | Keep a reading anchor, history control and follow state. The host supplies stream IDs, history and preview replacement. | Prepend while reading. Replace a preview once. Follow only the intended transcript. | C07 |
| Reply composer | composer.ex · composer, draft_items | Show the editor, reply context and Send. The host owns the form, retry key, validation and delivery. | Send once with the keyboard. Keep the draft on failure. Switch rooms during retry. | C08 |
| Composer tools | composer.ex, dictation.ex · composer tools slot | Show suggestions and recording status. The host supplies mentions, skills, device consent, audio limits and transcription. | Pick with arrows. Escape returns to text. Ignore a late transcript after a room change. | C09 |
| File tray | attachments.ex, evidence.ex · draft_items, preview_card | Show upload state, remove, retry and file details. The host owns LiveView uploads, validation, storage and authorized URLs. | Remove one of two files. Retry a file-only post. Check denied and expired previews. | C10 |
| Reply progress | Live, activity.ex · activity_status, steps, recovery | Show current work, Stop and recovery. The host decides which pending turn the user can stop. | Complete while Stop is pending. Keep one final state and explain a failed stop. | C11 |
| Small room | room.ex, Live · room, room_header, participants | Combine a named header, messages and draft. The host supplies members, a closed state and optional tools. | Render two rooms. Close one during a reply. Keep the other draft and focus. | C12 |
| Thread view | thread.ex, message.ex · room_header, thread_link | Show root, reply count, conversation and return action. The host owns patch paths and browser history. | Check zero, one and many replies. Go Back and restore the trigger and scroll. | C13 |
| Conversation list | Live · navigation and list controls | Show grouped rooms and direct messages, current item and empty list. The host owns membership and creation. | Filter while a room disappears. Check the active item and narrow drawer focus. | C14 |
| Message search | room.ex, Live · field, results and message row | Show query, hits and the full message. The host scopes the search and loads the target. | Reverse the result order. Ignore stale hits. Clear, open and return with the keyboard. | C15 |
| Activity and evidence | activity.ex, evidence.ex, lua_calls.ex · disclosure, steps | Show progress, files and expandable details. The host selects safe fields and authorized links. | Interrupt a step. Reopen details after a patch. Withhold private content. | C16 |
| Agent work panel | operator_work.ex, Live · draft, diff, test and result slots | Use a template for the work beside chat. Keep Operator commands, approvals, revision checks and execution in Jidoka. | Change the draft during review. Reject stale approval. Show a failed test and rerun. | C17 |

### Other advanced blocks

Keep the Inference Selector in the first pilot. Use the short list below
to compare later work. D7 still selects one next operator workflow.
These entries include existing implementations and examples.

| Block | Start from | Shared UI and host boundary | Test before use | Tasks |
| --- | --- | --- | --- | --- |
| Inference Selector | [Existing selector](../../storybook/stories/blocks/application/inference_selector.story.exs) | Pick, test, save and clear a source. The host owns credentials, probes and persistence. | Switch choices during a probe. Keep the last saved value on failure. | P01–P08 |
| Appearance editor | [Appearance example](../../storybook/stories/templates/appearance.story.exs) | Select a preset, edit a copy and preview it. The host owns permissions and saved settings. | Reject low contrast. Cancel and restore. Reopen the saved version. | T01–T08 |
| Approval review | [Approval panel](../../storybook/stories/blocks/application/approval_panel.story.exs) | Show actor, scope, effect and evidence. The host grants or denies against a revision. | Reject a stale grant. Keep a simple choice distinct from permission. | R03, V39, V41 |
| Run inspector | [Operations inspection](../../storybook/stories/templates/operations_inspection.story.exs) | Show event history, evidence and failure. The host loads the trace. | Keep selection when follow stops or a source disappears. | C16, L01 |
| Record workbench | [Record workbench](../../storybook/stories/blocks/application/record_workbench.story.exs) | Search, filter, select and inspect records. The host runs queries and bulk actions. | Show hidden selections and partial failure. Return from detail. | R06, L01 |
| Record editor | [Record editor](../../storybook/stories/blocks/application/record_editor.story.exs) | Group fields, errors and actions. The host validates and saves. | Preserve edits on conflict. Focus the first error. | L01 |
| Source browser | [Source browser](../../storybook/stories/blocks/application/source_browser.story.exs) | Inspect a source and choose context. The host controls access and retrieval. | Remove access during selection. Keep the draft usable. | L01 |
| Import progress | [Ingestion run](../../storybook/stories/blocks/application/ingestion_run.story.exs) | Show input, progress and failed items. The host owns processing and retry. | Resume a partial import without repeating successful work. | L01 |
| Work queue | [Work queue](../../storybook/stories/templates/work_queue.story.exs) | Show owners, pending work and actions. The host controls assignment and transitions. | Two operators claim the same item. Show the confirmed owner. | L01 |

L01 compares candidates. It does not authorize nine implementations.

## The first extraction

Build the choice card in Storybook with invented data. Keep the message
ID opaque. Map the current `Request.interaction` card to a title, body,
facts, options, selected label and allowed actions. Use the existing
`request_card` slots first. This example shows the existing event shape.

~~~heex
<UI.Chat.request_card id={@dom_id} title={@title} kind="decision" status={@status}>
  <p>{@body}</p>
  <:actions :if={@can_respond && is_nil(@selected)}>
    <div role="group" aria-label="Reply options">
      <UI.Button.button :for={option <- @options} variant="secondary"
        phx-click="respond-to-card" phx-value-message={@message_id}
        phx-value-option={option.id}>
        {option.label}
      </UI.Button.button>
    </div>
  </:actions>
  <:feedback :if={@selected}>Selected {@selected}</:feedback>
</UI.Chat.request_card>
~~~

Add facts and pending, denied and already answered examples. The host
receives `message` and `option`, checks access again and calls
`chat.card.respond`. Show the confirmed answer after refresh. A summary
has no reply action. A request for permission needs a separate review.
Use the same message data with different DOM IDs in each location.
Measure repeated markup, custom selectors, required inputs and state tests
before and after. Keep the recipe if abstraction adds more configuration
than it removes.

### Small room

The basic composition can use the current API. This sketch assumes the
host supplies a Phoenix form and a stream of display records. It omits
history, retry and optional tools. Use C07 and C08 before host adoption.

~~~heex
<UI.Theme.scope mode="system" palette="plum" density="default">
  <UI.Chat.room label={@title}>
    <:header><UI.Chat.room_header title={@title} /></:header>
    <UI.Chat.transcript id={@transcript_id}>
      <div id={@stream_id} phx-update="stream">
        <UI.Chat.message :for={{id, row} <- @streams.messages}
          id={id} author={row.author} role={row.role} text={row.text} />
      </div>
    </UI.Chat.transcript>
    <:composer>
      <.form for={@form} id={@form_id} phx-submit="post">
        <UI.Chat.composer id={@composer_id} field={@form[:text]}>
          <:actions>
            <UI.Button.button type="submit" variant="primary" data-chat-send>
              Send
            </UI.Button.button>
          </:actions>
        </UI.Chat.composer>
      </.form>
    </:composer>
  </UI.Chat.room>
</UI.Theme.scope>
~~~

### Contracts to preserve in Jidoka

| Area | Jidoka UI supplies | Jidoka retains |
| --- | --- | --- |
| Identity and updates | Stable row IDs, `data-chat-message`, scroll anchor, follow indicator and keyboard focus | Room and thread IDs, subscriptions, ordering, pagination, membership, closed rooms and replacement of partial replies. Keep the LiveView stream container inside the transcript. |
| Reading position | Preserve an anchor across prepend. Target `jidoka:chat:follow` to one transcript ID. | Request follow after a successful send. Do not pull a reader away from earlier messages. |
| Draft | Plain field first. Add rich editing, keyboard hints, suggestions and `data-chat-send`. Scope `jidoka:chat:draft` to the editor. | Preserve `post[text]`, `post[mention]`, `post[retry]`, `validate-post`, `post` and the form ID plus composer and retry suffix. Reuse the retry key after uncertain delivery. Replace it only for a new draft. |
| Tools | Per-instance triggers for @ mentions, $ skills, /attach and /dictate. Show unavailable tools clearly. | Supply suggestions and input targets. Replace the fixed attachment selector for multiple instances. Retain `remove-attachment` with `ref`, file constraints, consent, provider choice and cancellation. |
| Content | Receive plain text or safe HEEx in a slot. Preserve quote, time, receipt and status. | Mask partial card syntax. Keep streamed and truncated text plain. Parse only complete text. Keep unsafe HTML disabled. Never infer self from a person role. |
| Links | Retain a native link for navigation and a button for an action. | Preserve prefixed paths and navigation. Current `Chat.thread_link` requires a click. Jidoka uses patch, href or plain text, with “Open thread” for zero replies. Test that difference before sharing code. |
| Work | Show only allowed actions. Display pending, confirmed, failed and interrupted states. | Recheck `stop-reply` with `turn` and `agent` for owned pending replies. Keep Link calls, grants, message delivery, test runs and approval revisions in the host. |

## Themes

**Current behavior.** [Theme.scope](../../lib/jidoka_ui/theme.ex) supports
three independent choices. Mode is system, light or dark. Density is
default or compact. The built-in palettes are Standard, Ocean, Forest,
Amethyst, Ember, Rosewood, Plum, High Contrast and Colorblind.
[Token source](../../priv/tokens/source.json) feeds the
[generator](../../lib/jidoka_ui/tokens/source.ex).
[Stylesheet](../../lib/jidoka_ui/tokens/stylesheet.ex), the scope and
[Storybook](../../storybook/lib/catalog.ex) list palette names separately.
[Contrast](../../lib/jidoka_ui/tokens/contrast.ex) iterates the known list
and skips absent pairs. A new name or a passing count alone cannot prove coverage.

**Proposed change.** Keep preset calls unchanged. A developer can ship
a named palette. A user can make an editable copy of a preset if the host
enables the editor. Both use the same versioned input and resolver.
Keep density and mode independent. Start with five color roles. Defer
new type scales, spacing, radius and status colors until a host needs them.

~~~json
{
  "version": 1,
  "id": "studio",
  "base": "plum",
  "light": {
    "accent": "#005F58", "accent-hover": "#004B45",
    "on-accent": "#FFFFFF", "accent-ink": "#005F58", "focus": "#006B64"
  },
  "dark": {
    "accent": "#007E72", "accent-hover": "#006459",
    "on-accent": "#FFFFFF", "accent-ink": "#78E2D3", "focus": "#78E2D3"
  }
}
~~~

The example is a proposed input. The current scope accepts the built-in
names. Do not pass this map to the current component.

**Local check on 12 December 2026.** A temporary test applied the five
overrides to Plum in memory. The first dark sample used light teal buttons
with dark text. The same text appeared on the danger action at 2.2:1.
The revised sample above keeps white button text. It had zero failures
in 94 required checks. Four decorative pairs were also reported. Repeat
this check with the following expression after decoding the JSON as
`document`. This tests colors only. A custom theme loader is still planned.

~~~elixir
alias Jidoka.UI.Tokens.{Contrast, Stylesheet}

overrides =
  Map.new(document["light"], fn {role, light} ->
    dark = Map.fetch!(document["dark"], role)
    {"--jidoka-" <> role, "light-dark(#{light}, #{dark})"}
  end)

results =
  Stylesheet.tokens()
  |> Map.update!("plum", &Map.merge(&1, overrides))
  |> Contrast.check()
  |> Enum.filter(&(&1.palette == "plum"))

98 = length(results)
[] = Contrast.failures(results)
~~~

### Theme work

1. **Resolve.** Require a version, unique lowercase slug, known built-in
   base and both mode objects. Reject a reserved ID, unknown field, custom
   base, duplicate key or value outside six-digit hex. Limit the payload
   and key count. Inherit omitted roles from the base in the same mode.
   Map approved role names to fixed CSS variables. Never interpolate
   supplied CSS, selectors, URLs or arbitrary property names.
2. **Verify.** Check every resolved role and required pair in both modes.
   Reject omissions before ratio checks. Keep the 7:1 text floor of a
   high-contrast base. Enforce 4.5:1 for other text and 3:1 for controls
   and focus. List decorative separators separately. Test changes to
   selected, hover and focus states on the actual surface. Check button
   text against the danger action too. An invalid
   edit stays in the form with an error. Keep the last valid preview.
3. **Apply.** Derive the built-in list from one registry. Generate matching
   CSS, JSON, catalog entries and reference data in deterministic order.
   Compile application presets in the host. For user copies, let the
   host serve validated declarations under its style policy. Apply the
   base palette and the override to a unique scope. Resolve system mode
   on first paint and on change. Use the trigger scope for overlays.
   Never add host definitions to the shared package at runtime.
4. **Edit.** Offer preset, duplicate, name, mode preview, density, reset,
   cancel, import, export and save. Show sample text, focus, selected row,
   failed field, picker and chat. Check the other mode before save. The
   host checks the revision, permission and theme ownership on each write.
   Keep the draft after failure. Confirm the saved version on reload.
5. **Recover.** On missing, deleted or incompatible settings, use the last
   valid host choice, then the host default. Keep Plum as Jidoka's default
   and Standard as the package default. Preserve Jidoka's existing
   `jidoka:theme` mode storage. Store the palette reference separately.
   Keep the choice through reconnect, cross-tab changes and server render.
   Revalidate saved copies on a token upgrade.

Jidoka currently sets Plum in `lib/jidoka_web/components/layouts/root.html.heex`.
Trace that file and `assets/css/jidoka_ui.css` together. Test the dark
root selector with a light child and the reverse. Check a dialog, popover
and adjacent app. Remove only an override with a passing comparison.

## Delivery order

| Review | Agent output | Demonstration |
| --- | --- | --- |
| M1 | T01 maps token consumers. C01 maps each event to the host or the package. | Compare current Plum and Standard. Identify fixture-only controls. |
| M2 | T02–T05 unify presets and validate a custom copy. C02 supplies repeatable chat examples. R01 compares simple and room entry points. | Reject a missing role, a low contrast color and a duplicate ID. Show two isolated scopes on one page. |
| M3 | T06 adds the editor example. C03–C12 build and compare the core room. V27–V31 review all 24 chat functions. Keep P01–P08 independent. | Answer a choice in three views. Post, interrupt, retry and switch rooms. Switch themes during a draft. Test the picker in both scopes. |
| M4 | T07 checks style isolation. C13–C17 add optional recipes. C18 compares two real contexts. | Inspect mobile threads, search, evidence, restricted actions and a stale revision. Record one verdict per block. |
| M5 | T08 proves host settings. C19 trials one accepted change per assignment. C20 checks rollback and duplicate removal. | Compare the pinned version and the candidate. Roll back one block and a theme. Record any untested integrations. |
| M6 | L01–L03 evaluate the next operator workflow. | Promote a repeated recipe only with two matching uses and evidence of less host work. |

**Agent handoff.** Assign one CSV row with its prerequisites and one write
area. Give C03 the current events and deterministic data. Give C04 the
unchanged host as a comparison. Separate API edits from host trials.
Return the revision, changed paths, fixture, before and after screenshots,
key sequence, event count and payload, missing checks, residual risks and
rollback. Mike reviews D11 for theme scope and D12 for shared chat behavior.
A failed comparison can leave a recipe local. It need not block unrelated
work. Record exclusions before narrowing a release claim.

### Check each step

- Run the [visual protocol](2026-12-12-component-roadmap.md#visual-checks)
  for each affected export. Compare default and compact at 1280 and 390
  CSS px. Check reflow at 320. Test both sides of the host's 400, 700
  and 850 px layout rules. Inspect overflow, timestamps, nested scrolling,
  keyboard focus and access to Send with long translated text.
- Use 36 preset combinations on the reference strip. Each new custom
  definition adds four explicit combinations. Exercise system mode changes
  separately. Check an adjacent preset, nested opposite mode, hidden then
  opened overlay and two conversations through a LiveView patch.
- Test empty, active, failed, stale, closed and reconnecting states. Use
  Enter, Shift+Enter, input method composition, arrows, Tab and Escape.
  Count each post once. Keep room, thread, draft and turn IDs separate.
  Check announcements with a screen reader. Keep a missing result open.
- Use only the Codex in-app browser for page checks. Record a source-only
  result when a check is unavailable. Static fixtures cannot prove a post,
  navigation, microphone input, delivery, persistence or assistive output.

At the baseline, both HEEx examples rendered with local data. The card
showed reply buttons before selection. It hid them after selection. The
room rendered a draft. The two focused test files passed 14 tests. The
token output check passed. Live host behavior still needs verification.

Run focused package checks first when implementation starts.

~~~sh
mix test test/components/chat_component_test.exs test/foundations/tokens_test.exs
mix jidoka_ui.tokens --check
mix jidoka_ui.contrast
mix jidoka_ui.lint_colors
mix test
~~~

Compare the [component tests](../../test/components/chat_component_test.exs) and
[token tests](../../test/foundations/tokens_test.exs) with the new cases. Keep
[chat guidance](../inbox/docs/chat-components.md) and the
[advanced example](../inbox/docs/advanced-chat.md) marked as examples
until the host tests pass.

### Host trial and rollback

1. Recheck both revisions. Record current host behavior and overrides.
   Use invented messages, local fixtures and simulated provider results.
   Follow each repository's instructions. Keep Jidoka dependencies, routes,
   credentials and service calls out of Jidoka UI.
2. Test the existing pin first. In a separate local dev or test trial set
   `JIDOKA_UI_LOCAL_PATH` to the UI checkout. Check that both the dependency
   and host assets use the candidate. Compare `assets/css/app.css`,
   `assets/css/chat.css`, `assets/css/jidoka_ui.css`, `assets/js/app.js`
   and `assets/js/chat.js`. Keep code copy feedback and test focus intact.
3. From Jidoka run `mix test test/jidoka_web/live/chat*_test.exs`. Check
   chat unit, LiveView, preview, attachment and dictation cases. Add the
   new event cases. Run `mix precommit` for host changes. Repeat the
   browser checks on the real page. Report which hosts and modes ran.
4. Classify existing calls as compatible. Propose new slots as additive.
   Treat a changed event, hook, form, path or focus contract as a migration.
   For a change that needs a release, ship the UI package and matching
   assets first after approval. Change one host call at a time on the
   approved pin. Recheck the install without the local override.
5. Keep the old rendering path until its replacement passes. Roll back
   the host call, CSS, hooks and dependency pin together. Restore the old
   palette preference. Verify a draft, a file and a thread on the old path.
   Remove duplicate wrappers or CSS only after all direct callers migrate.
   Record the owner and removal condition for each temporary adapter.
