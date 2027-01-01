---
title: Storybook catalog guide
status: current
last-reviewed: 2026-12-21
---

# Storybook catalog guide

Use this guide to place stories in the Jidoka UI catalog.

## Five starting points

| Section | Use it to |
| --- | --- |
| [Overview](http://localhost:4013/storybook/overview) | Compare the same live components in light and dark modes. |
| [Blocks](http://localhost:4013/storybook/block_library) | Choose a task and copy the smallest useful example. |
| [Components](http://localhost:4013/storybook/component_library) | Find a public function, its inputs and its variants. |
| [Examples](http://localhost:4013/storybook/block_examples) | Try complete application and marketing pages. Open **More examples** for the programmable workspace and page list. |
| [Design System](http://localhost:4013/storybook/component_review) | Compare foundations, themes, focus and component states. |

[Overview](../../storybook/stories/overview.story.exs) starts with Mineral.
Use the palette links to try Slate and Paper. Each comparison starts with
new sample data. Select **All themes** to check each palette and density.
Use the same field IDs with a unique mode suffix for side-by-side samples.

Quick search includes all 333 stories. The sidebar uses five links.
Older links to pages, variations, the source gallery and the programmable
comparisons still work.

## Find a block or component

**Blocks** opens with 23 tasks. These include the five approved recipes,
17 HEEx examples and the Inference Selector. Type a query to search all
83 entries, or select **All entries**. Select **Patterns** to see the 15
control demonstrations. The other 45 individual controls link back to
the same stories used in **Components**. The format filter can also show
only HEEx stories or [Spark DSL recipes](programmable-ui.md#compose-a-block).

1. Open **Start** for direct HEEx. Supply the named assigns, handlers and
   unique IDs. This example leaves out the demo LiveView and its fixtures.
2. Open **HEEx** for the preview markup. Select **LiveView** where available
   to see aliases, setup and state changes. Use **Configuration** and
   **Events** to see the selected inputs, hooks and actions. Initial event
   samples can omit later states. Check the complete handler before use.
3. For a recipe, **Both** shows the manual HEEx controls beside the Spark
   DSL. **Compare sources** adds three interactive previews. **JSON** and
   **Schema** show the compact proposal and its allowed structure. The
   **Events** list gives the operations requested by the recipe. A direct
   HEEx example can use local handler names. The host authorizes each action.
4. Select **Hide preview** to make room for code. Select a component link
   below the code to inspect the public API.

In the [Component Library](http://localhost:4013/storybook/component_library),
search by name, purpose or event. Filter by module or status. Try
`Chat.message` or `on_follow_change`. Select a variation to update the preview
and HEEx together. **API** shows attributes, slots and usage guidance.
When several functions share a story, each function has its own example.
Use **Open story** to see the full context.

Use **Preview mode**, **Preview palette**, **Preview density** and **Preview typography** independently. Compare both text sizes in [Appearance](http://localhost:4013/storybook/templates/appearance). Keep density fixed and check that only the body text changes size.
System follows the browser. Studio applies the custom palette in either mode.
For a visual reference, compare the same controls in the
[theme matrix](../../storybook/stories/foundations/theme_matrix.story.exs).
The 13 presets and Studio each have four examples.
Open [Slate Graphite](http://localhost:4013/storybook/overview?theme=slate-graphite)
to compare light and dark modes. Select Slate to compare the original colors.

In either list, use the up and down arrow keys to change the selection.
Home and End select the first and last results. On a narrow screen, use
the selection menu below the filters. Copy the page URL to share the
selected item. The link does not include local edits to sample data.

**Application UI** and **Marketing UI** each open a visual index. Their groups organize the page
examples on the index.

### Maintain an example

Keep the original story path. The [library](../../storybook/lib/library.ex)
classifies the story from its folder and Storybook type. Add a task override
only when a single control covers a complete task. Use the declared attributes
and variation to build its short call. For a multi-control example add a
[short HEEx example](../../storybook/lib/starters.ex) and retain the live
story. The [tests](../../storybook/test/block_library_test.exs) compile
the short calls and check the routes. Review the task counts when adding
an entry.

Register a built-in layout in the [package recipe list](../../lib/jidoka_ui/recipes.ex).
The library reads its trusted definition. It uses the projection group
to select one of the four manual examples. A new layout can reuse an
example if it has the same controls, order, events and binding paths.
A different composition needs its own comparison. Inspect the manual
controls beside both generated views. Never infer permission from a
proposal or pass a proposed module name to the loader.

### Choose the shortest example

| Task | Start here | When to use the other example |
| --- | --- | --- |
| Display a message | `Content.message` for attributed text with sources | Use `Chat.message` in a conversation with row IDs and reply state. |
| Enter text | `Content.composer` for a simple field and actions | Use `Chat.composer` for keyboard send, suggestions or dictation. |
| Show a run | `Activity.run_summary` for progress | Use `Review.run_summary` for a run linked to a review. |
| Confirm an action | `Review.confirmation_dialog` for a review prompt | Use `Overlay.confirm_dialog` when the user must type the target. |
| Inspect a request | `Review.approval_panel` for a specific revision | Use `Oversight.approval_request` for an agent permission. The host must check access and freshness. |
| Post a message | **Small Chat Room** for history and a draft | Use **Chat with Attachments and Retry** to try two independent rooms. |
| Change model settings | **Inference Settings** for an approved source and model | Use **Inference selector** for host discovery and the full HEEx interface. |
| Edit one record | **Record Editor Workspace** for a list and field form | Use **Bulk Record Actions** for selection across filtered rows. |
| Restore a saved decision | **Decision Log** for the existing snapshot | Preserve `decisions`, `list` and `form` when restoring a saved view. |

The recipe names and story paths still work in saved links. For example,
`#record_workbench` selects the editor and `#blocks.application.record_workbench`
selects bulk actions. Storybook also accepts the earlier link with slashes. See [the recipe contracts](programmable-ui.md#compose-a-block).

## Design System

Use one scrolling page with jump links. Link to the
[Component Library](../../storybook/stories/component_library.story.exs)
to inspect a single function. Keep generated primitives in their own section.
Show typography, spacing, surface levels, object and status colors, icons,
and keyboard focus. Let the reviewer change color mode, palette, density and typography
independently.

Follow the foundations with one live preview per component, grouped by family.
The previews load as they come into view. Each preview links to the story with
the full set of variants. Use selected blocks to show the design rules in
context, such as the main work area and evidence rail in an application or the
spacing between sections on a public page.

[Design System](../../storybook/stories/component_review.story.exs) ·
[Appearance](../../storybook/stories/templates/appearance.story.exs) ·
[Jidoka UI design standards](../inbox/docs/design-standards.md)

## Components

Put a reusable UI element with one main purpose here. A button, combobox,
status indicator, or tab set belongs in this section. Group components by
purpose, such as Actions, Forms, Navigation, Feedback, or Data Display.

Show the default example, relevant variants and states, and the public HEEx
API. Include attributes and slots that the developer needs to use the
component. Show Chelekom controls through the supported API and identify their
source on the story. Use the Jidoka theme for previews.

[Button story](../../storybook/stories/components/actions/button.story.exs) ·
[Chelekom tabs story](../../storybook/stories/components/chelekom/tabs.story.exs)

## Blocks

Put a reusable part of a page here when it combines controls, content, or
feedback to serve one task. A block can ship as one Phoenix component or as
HEEx that assembles several components. Classify it by what the developer can
reuse.

- **Application** includes the Inference Selector, a filter bar with bulk
  actions, and an evidence rail with approval controls.
- **Marketing** includes a hero with a product preview, a pricing comparison,
  and a call to action with supporting proof.
- **Shared** includes sections that fit in both application and marketing
  pages, such as a sign-in panel.

Show the block with sample data and provide a copyable HEEx example. For an
interactive block, document the data and events the host supplies. Include
loading, empty, error, or recovery states when they affect how an app uses the
block. The host owns routes, access checks, external calls, and persistence.

**The Inference Selector is an application block.** Find it under **Blocks → Inference**. Its source path stays under `blocks/application`. It combines
source and model selection, reasoning options, and connection feedback. The
combobox and other reusable controls have their own component stories. The
selector has one story for its variants and host contract. The full Inference
Settings page links to that block.

[Inference Selector](../../storybook/stories/blocks/application/inference_selector.story.exs) ·
[Bulk Record Actions](../../storybook/stories/blocks/application/record_workbench.story.exs) ·
[Source Browser](../../storybook/stories/blocks/application/source_browser.story.exs) ·
[Approval Panel](../../storybook/stories/blocks/application/approval_panel.story.exs) ·
[Product hero with preview](../../storybook/stories/blocks/marketing/product_hero.story.exs) ·
[Action toolbar](../../storybook/stories/blocks/shared/action_toolbar.story.exs) ·
[Action menus](../../storybook/stories/blocks/shared/action_menus.story.exs) ·
[Action overlays](../../storybook/stories/blocks/shared/action_overlays.story.exs) ·
[Sign-in panel](../../storybook/stories/blocks/shared/sign_in_panel.story.exs) ·
[Flowbite Blocks reference](../reference/flowbite-blocks.md)

### Connect action menus and overlays

Give icon actions an accessible name. In a context menu trigger that has no
focusable child, give the trigger content `tabindex="0"` and
`aria-keyshortcuts="Shift+F10"`. Provide a visible action that does the same
task. When the action bar hides a control at narrow widths, also offer its
action in the menu.

Give a form dialog a stable ID and preserve its trigger while the form is
open. The sample updates the trigger label after a save. The dialog returns
focus to that trigger when it closes. The host handles validation and data
changes.
[Action menus](../../storybook/stories/blocks/shared/action_menus.story.exs) · [Action overlays](../../storybook/stories/blocks/shared/action_overlays.story.exs)

### Connect structured inputs

Send JSON and masked text to host validation. Return the submitted text and
associate each error with its field. For a list editor, use the host's
current labels when you save.
[Structured settings](../../storybook/stories/templates/structured_inputs.story.exs)

Pass the allowed option IDs to the combobox. Validate selected IDs and new
entries in the host. Give each directory request a reference. Apply its
results only if the reference still matches the current request. Include
the current choice when it falls outside the result set.
[Searchable inputs](../../storybook/stories/templates/searchable_inputs.story.exs)

Use date fields or calendar events to send ISO dates to the host. Keep the
calendar and presets on the same selection. Check range order and date
availability before use. Convert a native time and selected date in the
time zone shown in the form.
[Review scheduling](../../storybook/stories/templates/scheduling.story.exs)

### Connect a Flow Builder

[Install Easel](../../README.md#edit-a-flow-with-easel) and open
[Flow Builder](http://localhost:4013/storybook/block_library#blocks.application.flow_builder).
The [story](../../storybook/stories/blocks/application/flow_builder.story.exs)
shows two sample drafts, undo and reset. Use one unique board ID per draft on the page.

~~~elixir
alias Jidoka.UI.FlowBuilder.Graph

def mount(_, _, socket) do
  graph = Graph.new!("review", [
    %{id: "read", kind: "step", label: "Read changes"},
    %{id: "check", kind: "map", label: "Check files", data: "read"}
  ])

  {:ok, assign(socket, graph: graph, error: nil)}
end

def handle_event("edit", event, socket) do
  # Check access in the host before you accept an edit.
  case Graph.change(socket.assigns.graph, event) do
    {:ok, graph} -> {:noreply, assign(socket, graph: graph, error: nil)}
    {:error, reason} -> {:noreply, assign(socket, :error, reason)}
  end
end
~~~

~~~heex
<Jidoka.UI.FlowBuilder.board graph={@graph} on_change="edit" error={@error} />
~~~

The event includes the board ID, revision and operation. `Graph.change/2`
checks the step IDs, ports and dependencies. If a connection creates a cycle,
keep the old draft and show the error. **Data** replaces the input source.
**Needs** adds an execution dependency. Use the inspector to clear either one.
Wait steps accept only **Needs**. A handoff has no **Result**.

The draft stores steps in `graph.nodes` and positions in `graph.layout`.
The host owns storage, conversion to a Jido Flow, validation and execution.
For a read-only workflow list, use `Workspace.workflow_canvas/1`.

### Connect a workspace shell

Use `Layout.shell/1` for the header, main content, and footer. Use
`Layout.workspace/1` to put navigation and a secondary rail around a work
area. Provide a labeled drawer trigger for narrow screens. Use the same
route list and active route in both menus. Restore focus when the drawer
closes.

Keep the workspace ID and route in the host. Resolve switcher and command
values against the choices that the host offers. Pass real host links
using `href`, `patch`, or `navigate`. The Storybook example uses events
to show changes without leaving the example.
[Workspace Shell](../../storybook/stories/templates/workspace_shell.story.exs) · [Workspace layout](../../storybook/stories/components/layout/workspace.story.exs)

### Connect a records workbench

| Control | Host input and event |
| --- | --- |
| Saved view picker | Pass the allowed view labels and IDs. Select sends `view` with the ID. Resolve it to the stored filters. |
| Source Browser | Pass tree nodes and the selected source. Select sends `values` with the source ID in a list. Retry sends `id` with the source ID. The optional drawer event sends `open` as a Boolean. |
| Bulk Record Actions | Pass totals and provide record and action slots. The Cases example sends `id` from a row. Its bulk action reads the host's current selection instead of accepting posted IDs. |

The host chooses whether selection can span pages. When a filter excludes a
record, remove its ID from the selection and close its evidence. Apply each
loaded result only to the source that requested it.
[Cases Workbench](../../storybook/stories/templates/cases_workbench.story.exs) · [Browse and Inspect](../../storybook/stories/templates/browse_and_inspect.story.exs)

### Connect a filtered collection

Share the facet fields across the filter bar, drawer, and dialog. Keep the
overlay draft separate from the applied filters. Validate the draft before
you update the query. Preserve the active tab while the form shows errors.
Return focus to the trigger after Apply.

Use stable record IDs for streams and selections. Keep selected IDs across
page changes when they still match the current filters. The host owns
column preferences. Capture the current query or selected IDs when the
user requests an export.
[Operations Records](../../storybook/stories/templates/collection_tools.story.exs)

### Connect a record editor

Use `RecordEditor.record_form/1` with a Phoenix form. Pass the same form
to a page, drawer, or dialog. Supply the record reference for display.
The host checks permissions and submitted fields. Keep the draft and
eligible upload entries available until a save succeeds or the user
confirms discard. The sample keeps record data in its LiveView session.
[Record editor block](../../storybook/stories/blocks/application/record_editor.story.exs) · [Record editor example](../../storybook/stories/templates/record_editor.story.exs)

Use the Record Detail block to show a record's status, fields, and actions
in a page, drawer, or dialog. The removal example checks permission in the
host and keeps the selected records visible until the removal completes.
[Record Detail block](../../storybook/stories/blocks/application/record_detail.story.exs) · [Record Details and Removal example](../../storybook/stories/templates/record_details.story.exs)

### Show feedback and recovery

Use a status label for work in progress and give the results region a busy
state. Keep the retry control mounted so it can keep focus. Use a persistent
live region for new notices. Give `Feedback.diagnostic_card/1` the host's
connection status, diagnostic details, and recovery actions. The host starts
and checks each retry.
[Feedback and Diagnostics](../../storybook/stories/templates/async_feedback.story.exs) · [Diagnostic Card](../../storybook/stories/blocks/application/diagnostic_card.story.exs)

### Connect onboarding and access

Use `Auth.screen/1` to place a form and supply the optional aside for
supporting content. Use `reveal?` on `Auth.password_form/1` to add password
visibility controls. Use `segmented?` on `Auth.code_form/1` for six numeric
slots. Change `code_version` when the host sends a new code. The host owns
validation, provider routes, invitations, and the completion route.
[Onboarding and Workspace Access](../../storybook/stories/templates/workspace_access.story.exs) · [Code form](../../storybook/stories/components/authentication/code_form.story.exs)

### Connect uploads to sources

Place `Upload.queue/1` inside a form with change and submit handlers. Pass
the host upload configuration and handle Cancel with its upload name and
entry reference. Use `drop?={false}` for a compact picker. Pass run state
and counts to `Upload.ingestion_run/1`. Keep successful source IDs available
when the host retries failed items.
[Upload Queue](../../storybook/stories/blocks/shared/upload_queue.story.exs) · [Upload and Ingest Sources](../../storybook/stories/templates/source_ingestion.story.exs)

### Show agent operations

Use `Activity.agent_status_row/1` inside a record list. Give each state a
text label and pass the host action in the actions slot. Use the timeline
for dated audit events and link to the run or its evidence. Give quota and
chart values a unit. Keep a table available for the series data.
[Agent Operations and Metrics](../../storybook/stories/templates/agent_operations.story.exs)

### Assemble a public site shell

Give `Marketing.site_header/1` a skip target and one set of site links.
Use the extra menu slot with a different ID for its desktop and mobile
copies. Put secondary navigation in the secondary slot. Compose
`Marketing.site_footer/1` from link groups, and add an announcement only
when it applies. Keep locale, search results, and subscription writes in
the host.
[Public Site Shell](../../storybook/stories/templates/public_site_shell.story.exs)

### Show a product or case study

Use `Marketing.hero/1` for the heading, main action, and optional media.
Use `Marketing.signup_form/1` to put the existing form inside a hero or
another section. Supply your own picture, video, captions, and fallback
link. Keep inactive media out of the keyboard order in a gallery.
[Product Story Sections](../../storybook/stories/templates/product_story.story.exs) · [Release Case Study](../../storybook/stories/templates/marketing_case_study.story.exs)

### Show contributors and events

Use `Marketing.people/1` for a team or contributor list. Supply the person's
name, role, and an optional image. Use `Marketing.event_schedule/1` with a
native timestamp and a clear time-zone label. Start with static logos and
make marquee motion optional.
[Trust and Community](../../storybook/stories/templates/trust_community.story.exs)

### Show pricing, help, and signup

Supply pricing amounts and billing intervals from the host. Use `Marketing.faq/1`
for disclosures, accordion, or columns. Use one `Marketing.signup_form/1`
contract in an inline section, card, or dialog. Keep validation, duplicate
checks, and delivery in the host.
[Pricing](../../storybook/stories/templates/marketing_pricing.story.exs) · [About & Contact](../../storybook/stories/templates/marketing_about.story.exs) · [Email Subscription](../../storybook/stories/templates/marketing_subscription.story.exs)

### Recover a public page

Give `Marketing.recovery/1` a useful next action. Add an appropriate home,
status, or help link for each result. Let the host select the result, retry
service checks, and store preferences. Use the same public shell for each
fallback.
[Public Recovery](../../storybook/stories/templates/public_recovery.story.exs)

### Publish articles and documentation

Choose an article, a guide with a table of contents, a filtered index, or
release notes. Choose a layout for related reading. Supply nested comments,
actions, and a reply form from the host.

[Publishing and Documentation](../../storybook/stories/templates/publishing.story.exs) · [Discussion thread](../../storybook/stories/components/discussion/thread.story.exs)

### Show billing and service history

Show account, invoice, and credit records with Billing summary. Use the same
receipt in a panel and a drawer. Let the host provide the account permission,
download, and support action.

[Billing and Service History](../../storybook/stories/templates/billing_history.story.exs) · [Billing summary](../../storybook/stories/components/billing/summary.story.exs)

### List tools and compare a shortlist

Show capabilities and availability on each tool card. Use the shared
collection filters to narrow the results. Supply details, tool links, and
shortlist actions from the host.

[Tool Directory](../../storybook/stories/templates/tool_directory.story.exs) · [Tool card](../../storybook/stories/components/directory/tool_card.story.exs)

### Connect an approval panel

Pass the current action and the captured review scope to `Review.approval_panel/1`.
On the dialog event `open: true`, capture the action that the user is about to
review. Keep that scope through changes to the current action. On confirmation,
the panel sends `id` and `revision`. Before applying the action, verify the
actor's current permission and compare the submitted and current scope with
the one the user reviewed. Return the result to the panel and keep the evidence
visible so the user can review it before a retry.
[Agent Run Review](../../storybook/stories/templates/agent_run_review.story.exs) · [Sample host checks](../../storybook/lib/demo/approval.ex)

### Connect chat context and recovery

Show the current room or workspace and the selected sources with
`Chat.context_scope/1`. Use a remove event that updates the source IDs and
keeps the draft. When sending or queuing a message, save the source IDs with
that message. If the response stops, use `Chat.recovery/1` beside the partial
response and its source list. On retry, verify the user can still use those
sources, then start a new response with the permitted sources. Keep the
draft, queue, and response history in the host.
[Chat Context and Recovery](../../storybook/stories/blocks/application/chat_context.story.exs) · [Advanced Chat](../../storybook/stories/templates/advanced_chat.story.exs) · [Operations Room](../../storybook/stories/templates/operations_room.story.exs)

### Connect run inspectors

Pass `Activity.log_viewer/1` rows in oldest-first order. Each row needs an ID,
a `DateTime` in `at`, and plain text. Keep the search form and retained history
in the host. The follow button sends `following` as `"true"` or `"false"`.
Set the `following` assign from that event. The viewer shows local time and
its zone. Copy includes the visible lines with their source timestamps.

Pass `Review.artifact_inspector/1` file metadata and any text or revision
comparison the viewer can use. While loading, set `state` to `"loading"`.
Use `"error"` with a retry action when the file is unavailable. Only supply a
file link after the host grants access.
[Operations Inspection](../../storybook/stories/templates/operations_inspection.story.exs)

## Application UI

Index complete screens for people who build tools with Jido. Give each index
card a page preview, a short description of the task, a link to the runnable
story, and links to the main blocks the page uses. Use sample data and show the
host LiveView event handlers for the main flow.

| Group | Existing examples |
| --- | --- |
| Browse & Inspect | [Browse and Inspect](../../storybook/stories/templates/browse_and_inspect.story.exs), [Cases Workbench](../../storybook/stories/templates/cases_workbench.story.exs), [Work Queue](../../storybook/stories/templates/work_queue.story.exs) |
| Review & Approve | [Agent Run Review](../../storybook/stories/templates/agent_run_review.story.exs), [Review Console](../../storybook/stories/templates/review_console.story.exs) |
| Chat & Operations | [Advanced Chat](../../storybook/stories/templates/advanced_chat.story.exs), [Operations Room](../../storybook/stories/templates/operations_room.story.exs), [Operations Inspection](../../storybook/stories/templates/operations_inspection.story.exs) |
| Settings & Access | [Inference Settings](../../storybook/stories/templates/inference.story.exs), [Authentication](../../storybook/stories/templates/authentication.story.exs) |

Use Inference Settings to show the discovery, test, and save flow with sample
data. Link to the Inference Selector for its standalone setup and variants.
Use the Workspace form to see labeled fields, input actions, error links,
and host validation. `Field.password_input/1` starts masked. To clear its
reveal state on a server reset, give the new form and password control new
IDs. `Field.clear_button/1` takes an input ID and dispatches a form input
event. Pass `input` to `Content.copy_button/1` to copy the input's current
value.
[Workspace form](../../storybook/stories/templates/form_fields.story.exs)

[Application UI index](../../storybook/stories/application_ui.story.exs) ·
[Flowbite Application UI demo](https://flowbite.com/application-ui/demo/)

## Marketing UI

Index complete public pages by page type. Use the same card format as
Application UI. Each story should show the page from header to footer and
link to the main blocks. Use realistic sample content and show how the page
fits a narrow screen.

| Group | Examples |
| --- | --- |
| Landing Pages | [Product Landing Page](../../storybook/stories/templates/marketing.story.exs) |
| Pricing & Contact | [Pricing](../../storybook/stories/templates/marketing_pricing.story.exs), [About & Contact](../../storybook/stories/templates/marketing_about.story.exs) |
| Articles & Release Notes | [Release Journal](../../storybook/stories/templates/release_journal.story.exs) |

[Marketing UI index](../../storybook/stories/marketing_ui.story.exs) ·
[Proof band](../../storybook/stories/blocks/marketing/proof_band.story.exs) ·
[Closing section](../../storybook/stories/blocks/marketing/closing_section.story.exs) ·
[Flowbite Marketing UI demo](https://flowbite.com/marketing-ui/demo/)

### Connect a contact form

Pass `Marketing.contact_panel/1` a Phoenix form with `name`, `email`, and
`message`. Set `action` to a POST endpoint or `on_submit` to a LiveView event.
Use `target` when a LiveComponent handles the event. The sample uses a form
named `contact`, so its event sends the three fields in `params["contact"]`.
Validate the input in the host. Return the form with field errors and its
values when validation fails. Show `success_message` after the host accepts
the request. The Storybook example validates sample input and shows feedback.
[Contact block](../../storybook/stories/blocks/marketing/contact.story.exs) · [Sample event handler](../../storybook/lib/demo/contact.ex)

## Choose a home for a story

1. Use **Components** when a developer needs one reusable element and its API.
2. Use **Blocks** when a developer needs a reusable section for one task.
3. Under **Examples**, use **Application UI** or **Marketing UI** when a developer needs a complete
   screen or page as a starting point.
4. Use **Design System** to compare foundations and preview the library on one
   page.

Give each story one home. Link to it from the review page, a block, or a page
index. [All page examples](../../storybook/stories/block_examples.story.exs) lists the
page stories and supporting examples. The URLs under `/storybook/templates/`
still open each story directly. [Start Here](../../storybook/stories/start_here.story.exs)
groups examples by task.
