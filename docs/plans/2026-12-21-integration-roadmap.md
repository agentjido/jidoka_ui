---
title: Visual consistency and Easel for the next Jidoka UI tag
status: proposed for owner review
last-reviewed: 2026-12-21
roadmap-id: jidoka-ui-first-supported-release
baseline: df6dffbe8479c424475898e285b3117e8059ca1c
---

# Visual consistency and Easel for the next Jidoka UI tag

## Scope

**Goal.** Install one Git tag in a Phoenix application. Use the shared controls
without local CSS repairs. Enable Easel to edit a workflow and inspect its
state. Update one maintained application and verify that it can roll back.

Mike Hostetler owns the roadmap and accepts the result. On 21 December he
gave small visual inconsistencies priority and requested Easel components
for Flow Builder (D13). This plan covers one candidate, one tag and the
first upgrade. **The proposed tag is `v0.7.0`.** The version, supported hosts
and exact component scope remain open.

**First review.** Show Mike the combobox, table and row menu together.
Review the visual reference (D9), the first editable board (D14) and the
host list (D15). The [decision record](jidoka-ui-roadmap.csv) tracks the
answers. Keep the current namespace and Mineral default for this comparison.
Defer new palettes, a catalog redesign and a full debugger.

## Work in dependency order

These are proposed assignments. Each row has one responsible maintainer.
Use each checked result as input to its successors. A D number in the
input column requires a recorded decision. Start RLS2 and RLS4 independently
when their inputs are ready.

| Task | Inputs | Responsible maintainer | Return for review |
| --- | --- | --- | --- |
| RLS1 | None | UI | Capture the reference and reproduce the first three differences below. Identify intentional differences. Return two repeat captures for D9. |
| RLS2 | RLS1, D9 | UI | Correct shared control styles. Demonstrate the old failure and the fixed result in isolation and in both settings examples. |
| RLS3 | RLS2 | UI | Check tables, dialogs and application screens. Return the Hozen fit, narrow table and embedded selector results for D1, D3 and D4. |
| RLS4 | RLS1, D14, D15 | UI | Supply the optional Easel canvas, node and connection rendering, accessible controls, host events and installation example. |
| RLS5 | RLS4, RLS2 | Flow integration | Demonstrate the editor and state changes in Storybook. Run the board checks below. Return the package and application evidence for D5 with RLS3. |
| RLS6 | RLS3, RLS5, D2, D5 | Release | Test the exact candidate in a fresh host and a maintained host. Return the commit, comparisons, exclusions and rollback evidence for D6. |
| RLS7 | RLS6, D16 | Release | On explicit authority, tag the approved commit and publish the tag as authorized. Verify a clean installation from the tag and the first host upgrade. |

## Visual reference

On `df6dffb`, the Codex in-app browser at 1280 × 720 showed consistent
basic sizes in all 52 [theme samples](http://localhost:4013/storybook/foundations/theme_matrix).
These are 12 presets and Studio, each in two modes and two densities.
The [Mineral migration notes](../reference/migration-log.md#mineral-defaults)
give the current sizes. Use these in place of the older December 12 sizes.

| Single-line example at a 16 px root | Default | Compact |
| --- | ---: | ---: |
| Input and ordinary button height | 30 px | 28 px |
| Table body row with a short badge | 34 px | 32 px |
| Control corner radius | 6 px | 6 px |

### First three comparisons

| Where to look | Observed on the baseline | Proposed check |
| --- | --- | --- |
| [Combobox](http://localhost:4013/storybook/component_library#Controls.combobox), [Settings](http://localhost:4013/storybook/templates/settings_controls) and [Inference](http://localhost:4013/storybook/templates/inference) | Clear and Toggle are 31 px tall. The input is 30 px tall. In the compact component preview the input drops to 28 px while both buttons stay at 31 px. | Match the top and bottom edges in both densities. Check single and multiple selection, chips, clear, loading, errors and keyboard focus. |
| [Cases workbench](http://localhost:4013/storybook/templates/cases_workbench) | The Case sort button adds 10 px of left padding. The row title button adds 6 px. Its detail starts at the cell inset. | Compare the three text edges. Align them unless a hierarchy calls for an indent. Retain the hit area, sort marker and focus ring. |
| [Overview](http://localhost:4013/storybook/overview) | The three dots on the selected Cedar row looked faint in both modes. The icon box was 16 px and the button was 30 px. | Review the actual glyph at normal scale beside other icons. Check selected, hover, keyboard focus, open and touch states before changing the icon. |

The combobox height is a measured defect. The other two observations need
visual judgment. In the [shared CSS](../../priv/static/jidoka_ui.css), the
combobox buttons inherit a 21 px line height and add 8 px of vertical
padding and two 1 px borders. A minimum height alone cannot reduce that
31 px total. Start with the shared style. Allow larger text to increase
the height. Keep generated assets and individual host overrides out of the fix.

### Check the details

1. Use the Codex in-app browser. Fix the data, fonts, zoom and viewport.
   Capture the same state twice. Add a combobox beside a normal input and
   button in the [matrix story](../../storybook/stories/foundations/theme_matrix.story.exs).
   Confirm the comparison detects the current 1 px and 3 px differences.
2. Group the [existing review cases](2026-12-12-component-backlog.csv) by
   shared style. Start with V01–V10. Compare type, baselines, icon weight,
   border width, corners, gaps, badge alignment, field errors and focus
   rings. Check default, hover, selected, disabled, busy and error states.
   Watch for shifts when an icon, spinner or validation message appears.
3. Check Mineral light and dark at 1280 × 800 and 390 × 844. Compare both
   densities at a fixed width. At 320 px and with enlarged text, inspect
   inside panels and scroll regions. Repeat affected controls in Standard
   compact and in the full matrix when a shared token changes. Apply the
   [visual protocol](2026-12-12-component-roadmap.md#visual-checks) to all
   affected exports. Unknown CSS reach requires a full catalog check.
4. Check the [keyboard contracts](../reference/keyboard-contracts.md).
   Tab to the last table action, open it and press Escape. Check focus
   return. In [Agent Run Review](http://localhost:4013/storybook/templates/agent_run_review),
   simulate a new revision. The current dialog permits a stale submission
   and the host rejects it. Show the change in the dialog before submission.
   Retain the host check. Test the permission change separately.

**Proposed acceptance rule.** Flag a repeatable difference of 1 CSS px or
more on edges that should align. Review smaller visible differences too.
For each finding record the revision, story, element, state, viewport,
theme, density, expected and measured values, paired images and reviewer.
Fix or explicitly accept each visible difference in scope. Hold the tag
for clipped content, hidden actions, lost focus, unreadable states or a
missing required check. Keep intentional exceptions with their reasons.

## Easel components

**Local preview on 21 December.** Open [Flow Builder](http://localhost:4013/storybook/blocks/application/flow_builder)
and select **Load jury**. The [block](../../lib/jidoka_ui/flow_builder.ex)
uses Easel 0.3.4 and the [host example](../guides/storybook-catalog.md#connect-a-flow-builder)
shows the edit contract. The release review and jury examples use local drafts.
The editor supports all 13 declaration types. The host still needs to convert
the draft to a Jido Flow, store it and run it. Keep D14 and D15 open for review.

Keep [Workspace.workflow_canvas/1](../../lib/jidoka_ui/workspace.ex) and
its [list story](../../storybook/stories/blocks/agentic/workspace/workflow_canvas.story.exs).
It already exposes steps, states, branches and selection as HTML. Share the
same IDs and selection with the new view. Add the following pieces to the
existing component library and build one editable example from them.
The API names are proposals.

| Piece | Jidoka UI supplies | The host supplies |
| --- | --- | --- |
| `Easel.canvas` | A labeled drawing area, scoped hook, resize handling, pointer coordinates and an HTML alternative | Stable ID, logical bounds, scene and selection |
| Node, port and connection renderers | Title, typed ports, directional links, selection and state marks. Use one geometry calculation for drawing and hit testing. | Node IDs, positions, labels, input and output ports, links and states |
| Workflow board | Palette, toolbar, board, legend, step list and inspector slots. Reuse buttons, fields, status and layout components. | Available actions, editable properties, validation, persistence and execution history |

**Spike evidence.** In the Jido workspace, `spikes/flow_builder/README.md`
and `spikes/flow_builder/examples/gallery.exs` describe 13 declarations.
See `COMPONENTS.md`, `component_board.exs` and `canvas.js` in
`spikes/flow_editor/` at spike revision `6f449b3`. That editor has ten
templates. Its Call example uses a step. Its Wait example uses await.

**Proposed mapping.** Use Call for step and subflow. Use Wait for timer,
await and selection. Keep separate views for map, reduce, parallel, choice,
scope, iterate, invoke and handoff. Show the specific declaration in the
inspector. A shared appearance must not change its meaning.

The spike loads `PhxDemo.Examples.NodeEditor` from the example directory of
[Easel at a2b5026](https://github.com/jeregrine/Easel/tree/a2b5026f971a25a017797e46f15386a082e8a7e6).
Its package file list excludes examples. Use the public drawing and LiveView
interfaces. Test the package as installed. Register the hook once in the
host LiveSocket. Avoid a second socket, private hook fields, absolute asset
paths and fixed spike colors. Keep the main UI usable without Easel.

### Board checks

- **Draw.** Start with the builder's deterministic discussion, beliefs,
  votes and consensus steps. Then show all ten visual kinds with fixtures
  for the 13 declarations. Test empty, selected, running, waiting, failed
  and complete states. Use labels and line patterns to distinguish Data
  from Needs. Match the inspector's type, status icons and spacing.
- **Edit.** Add, select, move and reconnect a node. Allow one Data source,
  several Needs dependencies and multiple destinations for a Result in
  the editor example. Cancel a pending connection with Escape. Reject a
  cycle without losing the previous graph. Show the error near the edit.
  Keep Wait and Handoff restrictions in the Flow adapter.
- **Check the event.** Send board ID, revision, operation and relevant node,
  port or position values. Emit one change per completed edit. The host
  checks IDs, access, revision and graph validity. Reject a stale edit.
  Keep layout separate. Moving a node must leave the saved Flow JSON
  unchanged. Reload and compare connections, layout and selected node.
- **Check access and scale.** Repeat selection and connection changes from
  the HTML list and inspector with the keyboard. Test long labels, two boards
  on one page, a LiveView update, reconnect, theme change and resize. Check
  that each port responds at its drawn center on a scaled board. At narrow
  widths keep scrolling local and the inspector reachable.

Jido owns Flow validation and execution. Use inert data in Storybook.
The builder spike pins Jido `1173f0cc` for `scope`. The [UI package](../../mix.exs)
pins `3.0.0-beta.3`, which lacks that Flow kind. Test a real supported
round trip in a compatible host. Report fixture-only kinds separately.
Require a compatible Jido release before claiming full builder execution.

## Installation and tag

1. **Select the support range.** Propose a Git tag in `agentjido/jidoka_ui`.
   The [previous tag](https://github.com/agentjido/jidoka_ui/tree/v0.6.0)
   predates the combined API. Keep Jido 2 hosts on their tested revisions
   until a separate compatibility decision. Verify the optional Easel
   version and hook path with and without that dependency.
2. **Check the package first.** Run the [CI checks](../../.github/workflows/ci.yml)
   on the versioned candidate. Include locked installs, formatting,
   compilation, tests, generated tokens and index, contrast, color lint
   and Plumbline. Add stories and [catalog status](../../lib/jidoka_ui/catalog.ex)
   for each export. Require beta or stable status for components intended
   for host use. Repeat the affected visual checks on that commit. Record
   a human review of keyboard use, screen reader output and text input.
3. **Check consumers.** Install the candidate by commit in a clean Phoenix
   host. Check CSS, fonts and hooks. Repeat with Easel and edit a graph.
   Propose Hancho as the first maintained host. Its `c635d4b` checkout pins
   UI `df6dffb` and uses Standard compact. Compare search, filters and the
   project form before and after upgrade. Restore the old pin, lock and
   assets and repeat. Record each untested host and unsupported combination.
4. **Return the candidate.** Match the Mix version, install example and
   [migration log](../reference/migration-log.md). Record changed defaults,
   public APIs, asset steps and [rollback](../guides/programmable-ui.md#choose-a-provider).
   Give Mike the full commit, CI link, image comparisons, host results,
   remaining risks and proposed tag. Any changed input invalidates the
   affected checks.
5. **After approval.** Recheck that the tag is free locally and remotely.
   Publish only the authorized tag on the reviewed commit. Verify the remote
   tag resolves to that commit and a fresh install selects it. Update
   authorized consumers one at a time. Restore the previous host pin and
   assets if a check fails. Keep the published tag fixed.

## Decision status

D13 records the owner's priority. D1–D4, D8, D9, D14 and D15 have no
unresolved decision prerequisites. D5 waits for host, control and board
reviews. D6 waits for D2 and D5. D16 waits for D6. D7 and D10–D12 cover
later workflow, API and theme choices. They can proceed on their own paths.
The main unknowns are host CSS overrides, packaged Easel behavior and the
Jido versions needed by real builders. Record each gap against D15 or D6.
