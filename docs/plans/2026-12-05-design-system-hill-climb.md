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

| ID | Task | Done when |
| --- | --- | --- |
| M1 | A contrast script that reads the token and palette blocks in `priv/static/jidoka_ui.css` and checks every text, border, focus, and icon pair in light and dark | The script runs in `mix test` or a Mix task, and writes a table per palette |
| M2 | A raw-color lint for `priv/static` that skips the base token block and the palette blocks | The lint runs locally. Today's count of raw colors outside those blocks is recorded. |
| M3 | A browser test runner for the keyboard contracts and Storybook stories | One contract row passes. Roadmap D5 names the release check owner. |
| M4 | A score log with today's values for each score | A dated table in this plan or a linked lesson |

### Host order

Order the climb by host need: Hozen first, then Jidoka, then Hancho. Each
step updates the story, the token or CSS, the design system artifact, and
one host check.

## 1. Refinements from the proposal page

All ten are implemented in the working tree, but not committed or released.
Evidence: `test/refinement_component_test.exs`, the stories named below, and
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
| R9 | A keyboard contract table for each component | React Aria | Documented. Not tested (needs M3). Six known gaps are open. | [Keyboard contracts](../reference/keyboard-contracts.md#known-gaps) |
| R10 | Blocks as recipes with Preview, HEEx, Host events, and Install tabs | shadcn/ui | Implemented, not released | Storybook page Blocks › Recipes |

R6 added five outline icons (agent, evidence, artifact, decision, retry) as
mask tokens. F9 must keep or replace them.

## 2. Remaining refinements

### Foundations

| ID | Refinement | Source | Why |
| --- | --- | --- | --- |
| F1 | One token source file that writes the CSS custom properties, `tokens.json`, and the design system artifact. It replaces the former D6. It writes literal semantic values for each mode and palette. Runtime `light-dark()` output stays permitted. The generated values must keep the R1 and R2 values and pass M1. | Primer primitives, Atlassian tokens, Style Dictionary | One source of truth. The design system page, Figma, and agents can read and edit values. |
| F2 | A numeric spacing scale (2, 4, 6, 8, 12, 16, 24, 32) under the existing role tokens | Carbon, Primer | Hosts compose layouts without new magic values. |
| F3 | A motion token family: duration (instant, fast, medium) and easing (standard, enter, exit), with reduced-motion rules | Carbon, Fluent 2 | Consistent streaming, toast, and drawer motion |
| F4 | A size scale for icons and avatars (12, 16, 20, 24, 32) | Primer | Rail badges, avatars, and status shapes line up. |
| F5 | Type: add `caption` and `display` styles. Use the Inter `tnum` and `ss01` features for numbers and IDs. | Carbon, Linear-style product UI | Metrics, costs, and token counts read cleanly. |
| F6 | Focus ring tokens for width, offset, and an inset variant on table cells and list rows | Atlassian, Primer | Focus stays visible inside dense rows. |
| F7 | Breakpoint and container-query tokens. Components respond to their container, not the viewport. | Primer, Ark UI | The same block works in a chat panel, a split rail, or a full page. |
| F8 | A dark-mode surface ramp with four or more steps and documented use | Fluent 2, Atlassian | Nested panels in dark mode stop flattening. |
| F9 | An icon set decision: one outline set at 16 and 20 px, with a mapping for each object kind and action. Start from the five R6 icons. | Primer Octicons, Carbon icons | Consistent icons replace ad hoc inline SVG. |
| F10 | Data visualization palette: categorical, sequential, and diverging colors checked for color blindness | Carbon charts | `Chart.bar_chart`, `Chart.line_chart`, `Chelekom.Sparkline`, and `Chelekom.Meter` use them. |

### Components

| ID | Refinement | Source |
| --- | --- | --- |
| C1 | Button hierarchy: one primary per area, an icon-only size with a tooltip, a split button, and a loading state that keeps its width | Primer, Atlassian |
| C2 | Badge: a counter variant, a removable label, and outline and solid weights | Primer Label and CounterLabel |
| C3 | Form validation: inline errors with an icon, an error summary with links to fields, and a required or optional convention | GOV.UK, Carbon |
| C4 | Inputs: leading and trailing visuals, a character counter, and a loading state | Primer TextInput |
| C5 | Select and Combobox: a multi-select with tokens, grouped options, a creatable option, and an async loading row | React Aria, Ark UI |
| C6 | Data table: column resize, column visibility, row expansion, an inline row action menu, a selection bar, and a narrow-layout cue (see roadmap D3) | Carbon, TanStack-style tables, Blueprint |
| C7 | Tree and file browser: lazy loading, a selected path, keyboard type-ahead | React Aria, Blueprint |
| C8 | Command palette: scopes, recent items, a nested command, and a shortcut hint for each item | Blueprint Omnibar, Linear |
| C9 | Toast: actions, a stack limit, pause on hover and focus, and a polite or assertive live region | Atlassian Flag, Primer |
| C10 | Dialog sizes and a sheet: full-height side sheet for inspectors, and a confirm pattern that types the target name | Atlassian, Primer |
| C11 | Skeleton shapes that match each component, plus a delay before they show | Carbon |
| C12 | Pagination and infinite scroll with a "load newer" control for streams | Primer |
| C13 | Tabs with overflow, counters, and lazy panels | Primer UnderlineNav |
| C14 | Code block: line numbers, highlighted lines, a diff view, wrapping control, and copy | Primer, GitHub diff |
| C15 | Kbd and shortcut help overlay (`?`) | GitHub, Linear |

### Documentation and tooling

| ID | Refinement | Source |
| --- | --- | --- |
| T1 | Do and don't examples on every component page | Atlassian, Carbon |
| T2 | Content guidelines with a word list for agent work: run, step, tool call, approval, evidence, source | Atlassian, Shopify Polaris |
| T3 | A component status label (alpha, beta, stable, deprecated) with an owner | Primer |
| T4 | Storybook interaction and accessibility tests in CI (see roadmap D5). Builds on M3. | Storybook test runner, axe |
| T5 | Visual regression screenshots for light, dark, compact, and each palette | Chromatic-style snapshots |
| T6 | Merged into F1. | — |
| T7 | A migration log for each release with changed classes, tokens, and events. The first entry records R1–R10. | Primer changelog |
| T8 | An agent-readable component index: name, purpose, attributes, events, and HEEx for each component. Reuse the R10 recipe builder (`storybook/lib/recipe.ex`). | shadcn registry, MCP registries |

## 3. Agentic UI patterns for Jido applications

Each pattern maps to a Jido runtime concept and becomes a Storybook example,
a block, or a template. Existing components are named where they already
cover part of the pattern.

### Agents and identity

| ID | Pattern | Jido concept | Example | Existing parts |
| --- | --- | --- | --- | --- |
| A1 | Agent card: name, role, model, tools, status, owner, and last run | Agent, plugin | Agent directory | `Activity.agent_identity`, `Directory.tool_card` |
| A2 | Agent presence and state: idle, thinking, running a tool, waiting for input, paused, failed, stopped | Agent server, statechart | Room header, agent list | `Activity.agent_status_row`, `Chat.activity_status` |
| A3 | Capability and permission sheet: tools, scopes, budget, and limits | Plugin, action | Agent settings | `Review.permission_scope` |
| A4 | Agent configuration editor: instructions, model, tools, and memory, with a versioned diff | Agent definition | Agent builder | `RecordEditor.record_form`, `Inference.selector` |
| A5 | Multi-agent roster and handoff: who owns the task now, and a handoff brief | Session, thread | Operations room | `Chat.participants`, chat handoff brief |

### Runs, steps, and traces

| ID | Pattern | Jido concept | Example | Existing parts |
| --- | --- | --- | --- | --- |
| B1 | Run timeline: instructions and actions as steps with status, duration, input, and output | Instruction, action, exec | Run detail | `Activity.timeline`, `Chat.steps`, `Activity.run_summary` |
| B2 | Trace waterfall: nested spans with time bars, token counts, and cost | Trace, telemetry | Trace inspector | None. A new component. |
| B3 | Tool call card: name, arguments, result, error, retry, and elapsed time, collapsed by default | Action | Chat and run detail | `Chat.disclosure`, `Chat.code_sample` |
| B4 | Streaming output: token stream, a stop control, partial results, and a "continue" control | Agent server | Chat message | `Chat.message`, `Chat.receipt` |
| B5 | Reasoning and plan disclosure: the plan, the current step, and changes to the plan | Behavior tree, flow | Run detail | `Chat.disclosure`, `Chat.steps` |
| B6 | Behavior tree and statechart view: nodes, the active path, and failed branches | Behavior tree, statechart | Agent debugger | None. A new component. |
| B7 | Signal log: signal type, source, subject, time, and payload, with filters and live follow | Signal | Signal inspector | `Activity.log_viewer`, `Activity.audit_event` |
| B8 | Directive queue: pending, running, and completed directives with cancel and retry | Directive | Agent server view | `Activity.stage_progress`. `Upload.queue` and `Chat.queue` show list patterns only. A new component. |
| B9 | Run comparison: two runs side by side with differing steps highlighted | Trace | Evaluation | None. A new block. |
| B10 | Replay: step through a past run with a scrubber | Durable, trace | Run review | Advanced chat playback hook in Storybook |

### Human in the loop

| ID | Pattern | Jido concept | Example | Existing parts |
| --- | --- | --- | --- | --- |
| H1 | Approval request: exact target, permission, expected effect, revision, and allow once, always, or deny | Directive, action | Approval inbox | `Review.approval_panel`, `Chat.request_card`, `Review.confirmation_dialog` |
| H2 | Approval inbox: queued decisions across agents with batch actions and stale detection | Session | Operator home | `Data.record_list`, `Collection.bulk_action_bar` |
| H3 | Ask for input: the agent pauses with a typed form (choice, text, file) | Instruction | Chat | `Chat.request_card` |
| H4 | Steer and interrupt: add guidance, stop, or redirect a running agent | Agent server | Advanced chat | `Chat.queue`, steer controls |
| H5 | Edit before send: the agent drafts and the person edits, then approves | Action | Email or PR draft | `RecordEditor.record_form`, `RecordEditor.inline` |
| H6 | Undo and rollback for agent actions within a window | Durable | Activity feed | `Chelekom.Toast` with action |
| H7 | Feedback on output: rate, correct, and give a reason | Telemetry | Chat message | `Chat.reactions`, `Chelekom.Rating` (headless only) |

### Evidence, memory, and artifacts

| ID | Pattern | Jido concept | Example | Existing parts |
| --- | --- | --- | --- | --- |
| E1 | Source panel: numbered markers (done in R8) that link to a source panel with excerpts | Thread | Answer view | `Content.citation`, `Review.evidence_panel` |
| E2 | Freshness and confidence on facts. R2 gives the stale, unknown, and verified shapes. This item adds the fact-level use. | Blackboard | Evidence panel | `Badge`, R2 status shapes |
| E3 | Memory inspector: what the agent remembers, where it came from, and forget or edit controls | Blackboard, `jido_memory` | Agent settings | `Data.facts`, `Data.record_list` |
| E4 | Artifact viewer and versions: diff between versions, with the run that made each one | Durable | Artifact library | `Chat.preview_card`, Northline artifact library |
| E5 | Context window meter: tokens used by system, history, tools, and files | AI, telemetry | Composer | `Chelekom.Meter`, `Chelekom.SemiCircleProgress` |
| E6 | Attachment and context chips in the composer, with scope (this turn or this thread) | Thread | Composer | `Chat.draft_items`, `Content.attachments` |

### Operations and cost

| ID | Pattern | Jido concept | Example | Existing parts |
| --- | --- | --- | --- | --- |
| O1 | Usage and cost dashboard: tokens, cost, latency, and errors per agent and model | Telemetry | Operator dashboard | `Data.metric_group`, `Chart` |
| O2 | Budget and rate limits: progress to a limit, with a warning before a stop | Plugin | Agent settings | `Feedback.progress`, `Feedback.alert` |
| O3 | Health and incidents: agent server crashes, restarts, and supervisor tree state | Agent server | Console | `Feedback.status_indicator`, `Feedback.diagnostic_card` |
| O4 | Scheduled and background work: next run, last result, and pause | Durable | Jobs page | `Table.table`, `Controls.switch` |
| O5 | Evaluation results: test cases, pass rate, regressions, and a link to failed traces | `jido_eval` | Eval report | `Table.table`, `Chart.distribution_chart` |
| O6 | Model and inference source selection with test, scan, and fallback | AI | Settings | `Inference.selector` |

### Workspace and tools

| ID | Pattern | Jido concept | Example | Existing parts |
| --- | --- | --- | --- | --- |
| W1 | Virtual file system browser with agent changes marked | `jido_vfs` | Workspace | `Chelekom.Tree`. No source browser exists. |
| W2 | Shell session view: commands, output, exit codes, and approval for risky commands | `jido_shell` | Agent terminal | `Activity.log_viewer`, `Content.code_block` |
| W3 | Browser tool view: the page the agent sees, its actions, and screenshots | Browser tools | Run detail | `Marketing.media_frame` |
| W4 | Connector and MCP server list: connected services, scopes, and health | `jido_connect`, `jido_mcp` | Integrations | `Directory.tool_card`, Northline integrations |
| W5 | Workflow canvas: steps, branches, and live state for a Runic or flow graph | `jido_runic`, flow | Workflow editor | None. A new component. |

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
