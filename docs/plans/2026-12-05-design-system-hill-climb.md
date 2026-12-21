---
title: Design system hill climb for Jido applications
status: proposal
last-reviewed: 2026-12-05
---

# Design system hill climb for Jido applications

This plan lists the refinements and agentic UI patterns that can make Jidoka
UI the best design system for Jido applications. It is a backlog for review,
not an assignment. Product changes, releases, and remote actions need
separate authority, as the [roadmap](jidoka-ui-roadmap.csv) states.

Sources:

- [Design systems for inspiration](../reference/design-system-inspiration.md)
- The before and after proposal page: the private artifact "Jidoka UI
  refinements", 10 iterations, published 2026-12-05
- The Jido v3 runtime concepts in `jido_core/jido/lib/jido`: agent, action,
  instruction, signal, directive, plugin, thread, trace, telemetry,
  statechart, behavior tree, blackboard, durable, session, and flow
- Hosts: Jidoka (Operator chat and agents), Hozen (inference settings),
  Hancho, Jido Studio, Jido Console, and the Northline spike

Item IDs in this plan are local to this plan. Roadmap IDs have the prefix
"roadmap", for example roadmap D3. Component names use the
`Module.function` form under `Jidoka.UI`. Headless components use
`Chelekom.Module`.

## How to climb

Each step changes one thing, measures it, and keeps it only when the score
improves without lowering another score.

| Score | Measure | Evidence |
| --- | --- | --- |
| Contrast | Text 4.5:1 and borders, focus, and icons 3:1 in every mode and palette. The high-contrast palette reaches 7:1. | The contrast script from step 0 |
| Keyboard | Each interactive component meets its row in the [keyboard contracts](../reference/keyboard-contracts.md). | The interaction tests from step 0 |
| Screen reader | Names, roles, states, and live-region announcements are correct. | A VoiceOver pass on each changed story |
| Density | Rows visible at 1280×800 in compact density | Screenshot measurement of Table, RecordList, and Timeline |
| Host fit | Lines of host markup removed or kept when a host adopts a block | A diff in Hozen, Jidoka, or Hancho |
| Agent clarity | A reviewer who has not seen the story says who acted, what changed, on what evidence, and what needs a decision. Pass: three of three reviewers answer all four within 10 seconds. | A timed task check on the run review and approval stories |
| Consistency | One token per role. Component CSS has no raw colors. Palette and token blocks are exempt. | The raw-color lint from step 0 |
| Weight | CSS and JS bytes per page | Build output |

### Score conflicts

An approved change can lower one score to raise another. Record the trade in
the item and in the score log. Use these priorities when two scores
disagree: Contrast, Keyboard, and Screen reader come first. Then Agent
clarity, Host fit, Consistency, Density, and Weight.

Measure Density in compact density. R7 made default rows 2.5rem high on
purpose. Compact rows stay 2rem high.

### Step 0: measure first

Do this step before any other step. A score without a baseline cannot show
an improvement.

| ID | Task | Done when | State | Evidence |
| --- | --- | --- | --- | --- |
| M1 | A contrast script that reads the token and palette blocks in `priv/static/jidoka_ui.css` and checks every text, border, focus, and icon pair in light and dark | The script runs in `mix test` or a Mix task, and writes a table per palette | Done | `mix jidoka_ui.contrast`, `test/foundations/tokens_test.exs`, [contrast report](../reference/contrast-report.md) |
| M2 | A raw-color lint for `priv/static` that skips the base token block and the palette blocks | The lint runs locally. Today's count of raw colors outside those blocks is recorded. | Done. Baseline 5. | `mix jidoka_ui.lint_colors`, `test/foundations/tokens_test.exs` |
| M3 | A browser test runner for the keyboard contracts and Storybook stories | One contract row passes. Roadmap D5 names the release check owner. | Partly done. The runner works. Roadmap D5 (owner: Mike) still must name the release check owner. | `storybook/priv/static/preview/contracts.js`, `scripts/contracts/run.mjs`. Tabs: 4 of 4 rows pass in the Storybook pane. Headless Chromium cannot start in the agent sandbox. |
| M4 | A score log with today's values for each score | A dated table in this plan or a linked lesson | Done | [Score log](2026-12-05-design-system-score-log.md) |

### Host order

Order the climb by host need: Hozen first, then Jidoka, then Hancho. Each
step updates the story, the token or CSS, the design system artifact, and
one host check.

## 1. Refinements from the proposal page

All ten are implemented in the working tree, but not committed or released.
Evidence: `test/components/refinement_component_test.exs`, the stories named below, and
the [design standards](../inbox/docs/design-standards.md). Host checks are
not done.

| ID | Refinement | Source | State | Evidence |
| --- | --- | --- | --- | --- |
| R1 | High-contrast palette, as tokens only | Primer | Implemented, not released | `high-contrast` palette, Theme scope story |
| R2 | A shape for each status, plus a color-blind-safe success and danger pair. Stale, incomplete, and unknown each get their own appearance. | Primer, Carbon | Implemented, not released | `--jidoka-shape-*` tokens, `colorblind` palette |
| R3 | Elevation tokens: sunken, raised, and overlay | Atlassian | Implemented, not released | `--jidoka-elevation-*` tokens |
| R4 | Alert with an icon and a tint, and no side stripe | Primer Banner, Atlassian | Implemented, not released | `Feedback.alert` CSS |
| R5 | EmptyState with a visual, the reason it is empty, and next actions | Primer Blankslate | Implemented, not released | `Feedback.empty_state` `visual` slot |
| R6 | Timeline rail badges by object kind, condensed events, and day breaks | Primer Timeline | Implemented, not released | `Activity.audit_event` `kind` and `condensed`, `Activity.timeline_break` |
| R7 | Table row-height tokens, right-aligned tabular numbers, and a sticky header | Carbon | Implemented, not released | `Table.table` `density`, column `type` |
| R8 | AI label, review state, "How this was made", and numbered citations | Carbon for AI, Shape of AI | Implemented, not released | `Content.ai_label`, `Content.provenance`, `Content.citation` `index`, `Chat.message` `generated` |
| R9 | A keyboard contract table for each component | React Aria | Documented and tested. Six known gaps closed. | [Keyboard contracts](../reference/keyboard-contracts.md#known-gaps). Suite `r9-gaps` 6 of 6 pass; suite `tabs` 4 of 4 pass, in the browser pane. |
| R10 | Blocks as recipes with Preview, HEEx, Host events, and Install tabs | shadcn/ui | Implemented, not released | Storybook page Blocks › Recipes |

R6 added five outline icons (agent, evidence, artifact, decision, retry) as
mask tokens. F9 must keep or replace them.

## 2. Remaining refinements

### Foundations

| ID | Refinement | Source | Why | State | Evidence |
| --- | --- | --- | --- | --- | --- |
| F1 | One token source file that writes the CSS custom properties, `tokens.json`, and the design system artifact. It replaces the former D6. It writes literal semantic values for each mode and palette. Runtime `light-dark()` output stays permitted. The generated values must keep the R1 and R2 values and pass M1. | Primer primitives, Atlassian tokens, Style Dictionary | One source of truth. The design system page, Figma, and agents can read and edit values. | Implemented, not released | `priv/tokens/source.json`, `mix jidoka_ui.tokens`, `tokens.css`, `tokens.json`, `docs/reference/design-tokens.html`. 0 value changes at extraction. Foundations › Tokens story. |
| F2 | A numeric spacing scale (2, 4, 6, 8, 12, 16, 24, 32) under the existing role tokens | Carbon, Primer | Hosts compose layouts without new magic values. | Implemented, not released | `--jidoka-space-2` to `--jidoka-space-32`. Foundations › Spacing story. |
| F3 | A motion token family: duration (instant, fast, medium) and easing (standard, enter, exit), with reduced-motion rules | Carbon, Fluent 2 | Consistent streaming, toast, and drawer motion | Implemented, not released | Duration and easing tokens, reduced-motion block. Foundations › Motion story. |
| F4 | A size scale for icons and avatars (12, 16, 20, 24, 32) | Primer | Rail badges, avatars, and status shapes line up. | Implemented, not released | `--jidoka-size-*`, `.jidoka-icon`. Foundations › Sizes story. |
| F5 | Type: add `caption` and `display` styles. Use the Inter `tnum` and `ss01` features for numbers and IDs. | Carbon, Linear-style product UI | Metrics, costs, and token counts read cleanly. | Implemented, not released | `.jidoka-caption`, `.jidoka-display`, `.jidoka-numeric`, `.jidoka-id`. Foundations › Type story. |
| F6 | Focus ring tokens for width, offset, and an inset variant on table cells and list rows | Atlassian, Primer | Focus stays visible inside dense rows. | Implemented, not released | Focus tokens and inset rings. Foundations › Focus story. |
| F7 | Breakpoint and container-query tokens. Components respond to their container, not the viewport. | Primer, Ark UI | The same block works in a chat panel, a split rail, or a full page. | Implemented, not released | `Layout.container`, `@container jidoka`. Foundations › Container story. |
| F8 | A dark-mode surface ramp with four or more steps and documented use | Fluent 2, Atlassian | Nested panels in dark mode stop flattening. | Implemented, not released | `--jidoka-surface-1` to `-4`. Foundations › Surfaces story. |
| F9 | An icon set decision: one outline set at 16 and 20 px, with a mapping for each object kind and action. Start from the five R6 icons. | Primer Octicons, Carbon icons | Consistent icons replace ad hoc inline SVG. | Implemented, decision proposed | `Icon.icon`, 29 mask icons, [icon set decision](../decisions/2026-12-05-icon-set.md). Foundations › Icons story. |
| F10 | Data visualization palette: categorical, sequential, and diverging colors checked for color blindness | Carbon charts | `Chart.bar_chart`, `Chart.line_chart`, `Chelekom.Sparkline`, and `Chelekom.Meter` use them. | Implemented, not released | `--jidoka-data-cat-*`, `-seq-*`, `-div-*`, chart `series`. CVD check in `test/foundations/foundation_test.exs`. Foundations › Data visualization story. |

### Components

| ID | Refinement | Source | State | Evidence |
| --- | --- | --- | --- | --- |
| C1 | Button hierarchy: one primary per area, an icon-only size with a tooltip, a split button, and a loading state that keeps its width | Primer, Atlassian | Implemented, not released | `Button.icon_button`, `Button.split`, `stable` attr; story `blocks/components/button_hierarchy`; test C1 |
| C2 | Badge: a counter variant, a removable label, and outline and solid weights | Primer Label and CounterLabel | Implemented, not released | `weight` attr, `Badge.counter`, `Badge.label`; story `badge_variants`; test C2 |
| C3 | Form validation: inline errors with an icon, an error summary with links to fields, and a required or optional convention | GOV.UK, Carbon | Implemented, not released | Error icon, `optional` mark, `validation_summary focus`; story `form_validation`; test C3/C4 |
| C4 | Inputs: leading and trailing visuals, a character counter, and a loading state | Primer TextInput | Implemented, not released | `leading`/`trailing` slots, `counter`, `loading` on `Field.input`; story `input_adornments`; test C3/C4 |
| C5 | Select and Combobox: a multi-select with tokens, grouped options, a creatable option, and an async loading row | React Aria, Ark UI | Implemented, not released | `loading` row on `Controls.combobox`; token, group, and create styles; story `combobox_async`; test C5 |
| C6 | Data table: column resize, column visibility, row expansion, an inline row action menu, a selection bar, and a narrow-layout cue (see roadmap D3) | Carbon, TanStack-style tables, Blueprint | Partly done | `hidden_columns`, `resizable`, `<:expansion>`, `Table.column_menu`, `Table.row_menu`, scroll cue; story `data_table_tools`; test C6. Roadmap D3 (narrow layout) is still Mike's decision. |
| C7 | Tree and file browser: lazy loading, a selected path, keyboard type-ahead | React Aria, Blueprint | Implemented, not released | `Files.file_tree` with lazy load, selected path, `JidokaTypeahead`; story `file_tree`; test C7; type-ahead checked in the browser |
| C8 | Command palette: scopes, recent items, a nested command, and a shortcut hint for each item | Blueprint Omnibar, Linear | Implemented, not released | Palette `scopes`, `recent`, `keys`, `nested`, `parent`; story `command_scopes`; test C8 |
| C9 | Toast: actions, a stack limit, pause on hover and focus, and a polite or assertive live region | Atlassian Flag, Primer | Implemented, not released | `Feedback.toast_region` with action, limit, `urgency`; headless toast `politeness` attr; story `toast_actions`; test C9 |
| C10 | Dialog sizes and a sheet: full-height side sheet for inspectors, and a confirm pattern that types the target name | Atlassian, Primer | Implemented, not released | `Overlay.dialog` sizes, `Overlay.sheet`, `Overlay.confirm_dialog` (pattern); story `dialog_sheet`; test C10 |
| C11 | Skeleton shapes that match each component, plus a delay before they show | Carbon | Implemented, not released | Skeleton shapes row, avatar, card, message, table, and `delay`; story `skeleton_shapes`; test C11/C12 |
| C12 | Pagination and infinite scroll with a "load newer" control for streams | Primer | Implemented, not released | `Feedback.load_more` older and newer; story `load_newer`; test C11/C12 |
| C13 | Tabs with overflow, counters, and lazy panels | Primer UnderlineNav | Implemented, not released | `Navigation.tabs` with counters, overflow scroll, `lazy`; story `tabs_overflow`; test C13 |
| C14 | Code block: line numbers, highlighted lines, a diff view, wrapping control, and copy | Primer, GitHub diff | Implemented, not released | `Content.code_view` with numbers, highlight, diff, wrap, copy; story `code_view`; test C14 |
| C15 | Kbd and shortcut help overlay (`?`) | GitHub, Linear | Implemented, not released | `Overlay.shortcut_help` and `JidokaShortcutHelp`; story `shortcut_help`; test C15; `?` checked in the browser |

### Documentation and tooling

| ID | Refinement | Source | State | Evidence |
| --- | --- | --- | --- | --- |
| T1 | Do and don't examples on every component page | Atlassian, Carbon | Partly done | [Do and do not](../reference/do-and-dont.md): one pair for each of the 37 public modules; `test/foundations/catalog_test.exs` checks coverage. Not yet shown on each Storybook page. Next: render the pair on component pages (owner: Jidoka UI maintainers). |
| T2 | Content guidelines with a word list for agent work: run, step, tool call, approval, evidence, source | Atlassian, Shopify Polaris | Done | [Content guidelines](../reference/content-guidelines.md) with the word list and state labels |
| T3 | A component status label (alpha, beta, stable, deprecated) with an owner | Primer | Implemented, owners pending | `Jidoka.UI.Catalog.status/1` (alpha, beta, stable, deprecated); new modules are beta; `test/foundations/catalog_test.exs`. Every owner is "Jidoka UI maintainers" until Mike names one per module. |
| T4 | Storybook interaction and accessibility tests in CI (see roadmap D5). Builds on M3. | Storybook test runner, axe | Blocked | Runner `scripts/contracts/run.mjs` and suites (`tabs`, `context-menu`, `r9-gaps`) exist and pass in the browser pane. CI wiring needs roadmap D5 (owner: Mike) and a Chrome runner; the sandbox here cannot start headless Chrome. Next: Mike names the D5 owner, then add a job to the CI caller. |
| T5 | Visual regression screenshots for light, dark, compact, and each palette | Chromatic-style snapshots | Blocked | Needs a Chrome runner and a baseline store (roadmap D5, owner: Mike). Next: after D5, extend `scripts/contracts/run.mjs` to save screenshots for light, dark, compact, and each palette. |
| T6 | Merged into F1. | — | Merged into F1 | — |
| T7 | A migration log for each release with changed classes, tokens, and events. The first entry records R1–R10. | Primer changelog | Done | [Migration log](../reference/migration-log.md): Unreleased entry (tokens, classes, attributes, events, visible changes) and the R1–R10 entry |
| T8 | An agent-readable component index: name, purpose, attributes, events, and HEEx for each component. Reuse the R10 recipe builder (`storybook/lib/recipe.ex`). | shadcn registry, MCP registries | Done | `mix jidoka_ui.index` in `storybook/` writes [component-index.json](../reference/component-index.json): 228 components with purpose, status, owner, attributes, slots, events; 44 have HEEx from block recipes. `--check` passes; `test/foundations/catalog_test.exs`. |

## 3. Agentic UI patterns for Jido applications

Each pattern maps to a Jido runtime concept and becomes a Storybook example,
a block, or a template. Existing components are named where they already
cover part of the pattern.

### Agents and identity

| ID | Pattern | Jido concept | Example | Existing parts | State | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| A1 | Agent card: name, role, model, tools, status, owner, and last run | Agent, plugin | Agent directory | `Activity.agent_identity`, `Directory.tool_card` | Implemented, not released | `Agent.card`. Story Blocks › Agentic › Agents › Agent card. `test/blocks/agentic_patterns_test.exs` A1/A2 |
| A2 | Agent presence and state: idle, thinking, running a tool, waiting for input, paused, failed, stopped | Agent server, statechart | Room header, agent list | `Activity.agent_status_row`, `Chat.activity_status` | Implemented, not released | `Agent.presence`, 7 states with text and shape. Story Agents › Presence. Test A1/A2 |
| A3 | Capability and permission sheet: tools, scopes, budget, and limits | Plugin, action | Agent settings | `Review.permission_scope` | Implemented, not released | `Agent.capability_sheet`. Story Agents › Capability sheet. Test A3 |
| A4 | Agent configuration editor: instructions, model, tools, and memory, with a versioned diff | Agent definition | Agent builder | `RecordEditor.record_form`, `Inference.selector` | Implemented, not released | `Agent.config_editor` with a change table against the saved version. Story Agents › Config editor. Test A4 |
| A5 | Multi-agent roster and handoff: who owns the task now, and a handoff brief | Session, thread | Operations room | `Chat.participants`, chat handoff brief | Implemented, not released | `Agent.roster` with owner mark and handoff brief. Story Agents › Roster. Test A5 |

### Runs, steps, and traces

| ID | Pattern | Jido concept | Example | Existing parts | State | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| B1 | Run timeline: instructions and actions as steps with status, duration, input, and output | Instruction, action, exec | Run detail | `Activity.timeline`, `Chat.steps`, `Activity.run_summary` | Implemented, not released | `Run.run_timeline`. Story Blocks › Agentic › Runs › Run timeline. `test/components/agentic_component_test.exs`. |
| B2 | Trace waterfall: nested spans with time bars, token counts, and cost | Trace, telemetry | Trace inspector | None. A new component. | Implemented, not released | `Run.trace_waterfall`. Story Blocks › Agentic › Runs › Trace waterfall. `test/components/agentic_component_test.exs`. |
| B3 | Tool call card: name, arguments, result, error, retry, and elapsed time, collapsed by default | Action | Chat and run detail | `Chat.disclosure`, `Chat.code_sample` | Implemented, not released | `Run.tool_call`. Story Blocks › Agentic › Runs › Tool call. `test/components/agentic_component_test.exs`. |
| B4 | Streaming output: token stream, a stop control, partial results, and a "continue" control | Agent server | Chat message | `Chat.message`, `Chat.receipt` | Implemented, not released | `Run.stream_controls`. Story Blocks › Agentic › Runs › Stream controls. `test/components/agentic_component_test.exs`. |
| B5 | Reasoning and plan disclosure: the plan, the current step, and changes to the plan | Behavior tree, flow | Run detail | `Chat.disclosure`, `Chat.steps` | Implemented, not released | `Run.plan`. Story Blocks › Agentic › Runs › Plan. `test/components/agentic_component_test.exs`. |
| B6 | Behavior tree and statechart view: nodes, the active path, and failed branches | Behavior tree, statechart | Agent debugger | None. A new component. | Implemented, not released | `Run.tree_view`. Story Blocks › Agentic › Runs › Tree view. `test/components/agentic_component_test.exs`. |
| B7 | Signal log: signal type, source, subject, time, and payload, with filters and live follow | Signal | Signal inspector | `Activity.log_viewer`, `Activity.audit_event` | Implemented, not released | `Run.signal_log`. Story Blocks › Agentic › Runs › Signal log. `test/components/agentic_component_test.exs`. |
| B8 | Directive queue: pending, running, and completed directives with cancel and retry | Directive | Agent server view | `Activity.stage_progress`. `Upload.queue` and `Chat.queue` show list patterns only. A new component. | Implemented, not released | `Run.directive_queue`. Story Blocks › Agentic › Runs › Directive queue. `test/components/agentic_component_test.exs`. |
| B9 | Run comparison: two runs side by side with differing steps highlighted | Trace | Evaluation | None. A new block. | Implemented, not released | `Run.run_comparison`. Story Blocks › Agentic › Runs › Run comparison. `test/components/agentic_component_test.exs`. |
| B10 | Replay: step through a past run with a scrubber | Durable, trace | Run review | Advanced chat playback hook in Storybook | Implemented, not released | `Run.replay`. Story Blocks › Agentic › Runs › Replay. `test/components/agentic_component_test.exs`. |

### Human in the loop

| ID | Pattern | Jido concept | Example | Existing parts | State | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| H1 | Approval request: exact target, permission, expected effect, revision, and allow once, always, or deny | Directive, action | Approval inbox | `Review.approval_panel`, `Chat.request_card`, `Review.confirmation_dialog` | Implemented, not released | `Oversight.approval_request`. Story Blocks › Agentic › Oversight › Approval request. `test/components/agentic_component_test.exs`. |
| H2 | Approval inbox: queued decisions across agents with batch actions and stale detection | Session | Operator home | `Data.record_list`, `Collection.bulk_action_bar` | Implemented, not released | `Oversight.approval_inbox`. Story Blocks › Agentic › Oversight › Approval inbox. `test/components/agentic_component_test.exs`. |
| H3 | Ask for input: the agent pauses with a typed form (choice, text, file) | Instruction | Chat | `Chat.request_card` | Implemented, not released | `Oversight.input_request`. Story Blocks › Agentic › Oversight › Input request. `test/components/agentic_component_test.exs`. |
| H4 | Steer and interrupt: add guidance, stop, or redirect a running agent | Agent server | Advanced chat | `Chat.queue`, steer controls | Implemented, not released | `Oversight.steer`. Story Blocks › Agentic › Oversight › Steer. `test/components/agentic_component_test.exs`. |
| H5 | Edit before send: the agent drafts and the person edits, then approves | Action | Email or PR draft | `RecordEditor.record_form`, `RecordEditor.inline` | Implemented, not released | `Oversight.draft_review`. Story Blocks › Agentic › Oversight › Draft review. `test/components/agentic_component_test.exs`. |
| H6 | Undo and rollback for agent actions within a window | Durable | Activity feed | `Chelekom.Toast` with action | Implemented, not released | `Oversight.undo_notice`. Story Blocks › Agentic › Oversight › Undo notice. `test/components/agentic_component_test.exs`. |
| H7 | Feedback on output: rate, correct, and give a reason | Telemetry | Chat message | `Chat.reactions`, `Chelekom.Rating` (headless only) | Implemented, not released | `Oversight.feedback`. Story Blocks › Agentic › Oversight › Feedback. `test/components/agentic_component_test.exs`. |

### Evidence, memory, and artifacts

| ID | Pattern | Jido concept | Example | Existing parts | State | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| E1 | Source panel: numbered markers (done in R8) that link to a source panel with excerpts | Thread | Answer view | `Content.citation`, `Review.evidence_panel` | Implemented, not released | `Evidence.source_panel`. Story Blocks › Agentic › Evidence › Source panel. `test/components/agentic_component_test.exs`. |
| E2 | Freshness and confidence on facts. R2 gives the stale, unknown, and verified shapes. This item adds the fact-level use. | Blackboard | Evidence panel | `Badge`, R2 status shapes | Implemented, not released | `Evidence.fact`, `Evidence.freshness`. Story Blocks › Agentic › Evidence › Fact. `test/components/agentic_component_test.exs`. |
| E3 | Memory inspector: what the agent remembers, where it came from, and forget or edit controls | Blackboard, `jido_memory` | Agent settings | `Data.facts`, `Data.record_list` | Implemented, not released | `Evidence.memory_inspector`. Story Blocks › Agentic › Evidence › Memory inspector. `test/components/agentic_component_test.exs`. |
| E4 | Artifact viewer and versions: diff between versions, with the run that made each one | Durable | Artifact library | `Chat.preview_card`, Northline artifact library | Implemented, not released | `Evidence.artifact_versions`. Story Blocks › Agentic › Evidence › Artifact versions. `test/components/agentic_component_test.exs`. |
| E5 | Context window meter: tokens used by system, history, tools, and files | AI, telemetry | Composer | `Chelekom.Meter`, `Chelekom.SemiCircleProgress` | Implemented, not released | `Evidence.context_meter`. Story Blocks › Agentic › Evidence › Context meter. `test/components/agentic_component_test.exs`. |
| E6 | Attachment and context chips in the composer, with scope (this turn or this thread) | Thread | Composer | `Chat.draft_items`, `Content.attachments` | Implemented, not released | `Evidence.context_chips`. Story Blocks › Agentic › Evidence › Context chips. `test/components/agentic_component_test.exs`. |

### Operations and cost

| ID | Pattern | Jido concept | Example | Existing parts | State | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| O1 | Usage and cost dashboard: tokens, cost, latency, and errors per agent and model | Telemetry | Operator dashboard | `Data.metric_group`, `Chart` | Implemented, not released | `Operations.usage_summary` (metric group, bar chart, table). Story Operations › Usage summary. Test O1 |
| O2 | Budget and rate limits: progress to a limit, with a warning before a stop | Plugin | Agent settings | `Feedback.progress`, `Feedback.alert` | Implemented, not released | `Operations.budget_meter` (`role=meter`, striped warning). Story Operations › Budget meter. Test O2 |
| O3 | Health and incidents: agent server crashes, restarts, and supervisor tree state | Agent server | Console | `Feedback.status_indicator`, `Feedback.diagnostic_card` | Implemented, not released | `Operations.health_tree`. Story Operations › Health tree. Test O3 |
| O4 | Scheduled and background work: next run, last result, and pause | Durable | Jobs page | `Table.table`, `Controls.switch` | Implemented, not released | `Operations.schedule_list` with a pause switch. Story Operations › Schedule list. Test O4 |
| O5 | Evaluation results: test cases, pass rate, regressions, and a link to failed traces | `jido_eval` | Eval report | `Table.table`, `Chart.distribution_chart` | Implemented, not released | `Operations.eval_results`. Story Operations › Eval results. Test O5 |
| O6 | Model and inference source selection with test, scan, and fallback | AI | Settings | `Inference.selector` | Implemented, not released | `Operations.model_fallback` with Up and Down keyboard reorder. Story Operations › Model fallback. Test O6 |

### Workspace and tools

| ID | Pattern | Jido concept | Example | Existing parts | State | Evidence |
| --- | --- | --- | --- | --- | --- | --- |
| W1 | Virtual file system browser with agent changes marked | `jido_vfs` | Workspace | `Chelekom.Tree`. No source browser exists. | Implemented, not released | `Files.file_tree` (shared with C7). Story Blocks › Components › File tree. Test C7 |
| W2 | Shell session view: commands, output, exit codes, and approval for risky commands | `jido_shell` | Agent terminal | `Activity.log_viewer`, `Content.code_block` | Implemented, not released | `Workspace.shell_session`. Story Workspace › Shell session. Test W2 |
| W3 | Browser tool view: the page the agent sees, its actions, and screenshots | Browser tools | Run detail | `Marketing.media_frame` | Implemented, not released | `Workspace.browser_view`. Story Workspace › Browser view. Test W3 |
| W4 | Connector and MCP server list: connected services, scopes, and health | `jido_connect`, `jido_mcp` | Integrations | `Directory.tool_card`, Northline integrations | Implemented, not released | `Workspace.connector_list`. Story Workspace › Connector list. Test W4 |
| W5 | Workflow canvas: steps, branches, and live state for a Runic or flow graph | `jido_runic`, flow | Workflow editor | None. A new component. | Implemented, not released | `Workspace.workflow_canvas` (ranked columns, text edges). Story Workspace › Workflow canvas. Test W5 |

## 4. Suggested order

1. Step 0: M1–M4. Record the baseline before any other change.
2. Foundations, because they change every later screenshot: F1, F3, F6.
   R1–R3 are done, so F1 must keep their values.
3. Core agent loop, because every Jido host needs it: B3, B4, H1, H3, H4,
   E1. These cover tool calls, streaming, approval, input requests,
   steering, and sources.
4. Run inspection, for Jido Studio and Console: B1, B2, B7, B8, O3.
5. Data and density, for operator workflows: C6, C8, C9.
6. Ecosystem views as hosts need them: A1–A5, E3–E5, O1–O6, W1–W5.
7. Tooling throughout: T4, T5, T8. Close the R9 known gaps after M3.

Each item becomes one Storybook story or block with HEEx and host events, one
before and after check on the proposal page, and one host adoption check.

## 5. Proposed scope for the first supported release

The roadmap goal `jidoka-ui-first-supported-release` needs a small, checked
set. Proposed scope, for the owner to accept or change:

- R1–R10, with the R9 known gaps and the T7 migration entry
- M1–M4
- F6, C6 narrow-layout cue (roadmap D3), and T4 (roadmap D5)
- B3, H1, and H3, because the Jidoka Operator chat uses them first

All other items stay in the backlog until a host needs them.
