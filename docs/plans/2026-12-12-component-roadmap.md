---
title: Jidoka UI component roadmap
status: proposed
last-reviewed: 2026-12-12
roadmap-id: jidoka-ui-first-supported-release
baseline: a8daf71
---

# Jidoka UI component roadmap

**Update for the local candidate.** See the [implementation and checks](2026-12-12-implementation.md)
and [integration guide](../guides/chat-and-themes.md). The descriptions
of current behavior below refer to the v0.6.0 baseline.

**Goal.** A developer can choose one control for a simple action or one
tested block for a complete task. Both use the same controls, labels,
spacing, states and keyboard behavior. A host can upgrade without losing
a draft, an approval check or its own event handlers.

**Recommendation for Mike Hostetler.** Keep one package. Give developers
two ways to start. Use **Components** for a single purpose and **Blocks**
for a task such as choosing, testing and saving an inference source.
Keep full screens as examples. Prepare chat and custom themes now.
Use the existing Inference Selector as a reference. Test the choice card
in three Jidoka views before moving larger pieces of chat.

[Chat extraction, themes and 23 block candidates](2026-12-12-chat-and-themes.md) ·
[Agent backlog](2026-12-12-component-backlog.csv) ·
[Owner decisions](jidoka-ui-roadmap.csv) ·
[Visual checks](#visual-checks) ·
[Evidence](#baseline-and-evidence)

## Milestone reviews

The horizon is one supported candidate, its first maintained upgrade and the
selection of the next block. These are review points. No dates or releases
are committed. Task IDs on this page refer to the new backlog. Earlier
[design work](2026-12-05-design-system-hill-climb.md) keeps its own IDs.

| Order | Result Mike can inspect | Work | Exit evidence |
| --- | --- | --- | --- |
| M1 | A reliable catalog and host map | A01–A10, T01, C01 | Check the install, index and dependency risks. Map the nine palettes, 24 chat functions and host events. |
| M2 | Presets and one custom theme | B01–B08, V01–V10, R01, T02–T05, C02 | Inspect 38 controls. Detect a spacing defect and invalid colors. Render two scopes. Prepare repeatable chat data. |
| M3 | A working room and picker | P01–P08, V27–V31, C03–C12, T06 | Check 24 chat exports and the picker. Answer a choice in three views. Retry one post, change theme and keep two drafts. Verify selector recovery in two hosts. |
| M4 | Optional blocks and a simpler library | R02–R10, V11–V26, V32–V60, C13–C18, T07 | Review the remaining 150 exports. Verify all 213, six overlaps and the generated layer. Compare threads, search and evidence. Check a second host. |
| M5 | A tested upgrade or a hold | S01–S06, C19–C20, T08 | Inspect a clean install and a real upgrade. Check Jidoka settings, host events and rollback. List supported paths and risks. |
| M6 | The next operator workflow | L01–L03 | Compare records and run review in two contexts. Promote one recipe only when the evidence supports it. |

**First assignments.** A01 compares exports with the index. A02 reproduces
the Storybook lock issue. A03 separates advisories by project. A09 maps
consumers. T01 traces theme values. C01 maps chat events. All six can
start from current evidence. Isolate dependency checks from other writers.
D8 is the first product choice. The CSV records proposed, partial and returned work for review.

**Shortest path to a useful demo.** Start C01 and T01 alongside the
catalog audit. Use C02 for fixtures. Review V31 before C03 and C04.
Compare the three card placements while T02–T05 prepare a custom
palette. Combine these in the small room at C12. Run the picker checks
independently. Keep the full review before candidate sign-off.

## Keep the simple path short

| What the developer needs | Preferred home | Responsibility |
| --- | --- | --- |
| A color, gap, type style, size or focus ring | [Token source](../../priv/tokens/source.json) | Name a role once. Generate CSS and JSON. Keep raw values here. |
| A single reusable interaction | [Components](../../storybook/stories/components) | Give an accessible default, a small example and supported states. The host supplies data. |
| A repeated task with several states | [Blocks](../../storybook/stories/blocks) | Compose controls. Show one minimal call, a complete example, the event contract and recovery. Mark recipes and packaged functions separately. |
| A route, permission, service request or saved value | [Application examples](../../storybook/stories/templates) and host | Keep access, async identity, persistence and project copy in the host. Use fixtures in Storybook. |
| A generated primitive | [Generator](../../scripts/generate) | Trace wrappers, direct imports, hooks and licenses. List supported direct use separately. Avoid a new wrapper solely to rename a control. |

Keep one canonical story per use. Link to it from the review page,
recipes and screens. A block can be a function or a short HEEx recipe.
An agent must be able to find the main example by task, see its public
name and status, and identify what the host must supply. Avoid a second
registry that must be maintained by hand. Extend the existing
[catalog guide](../guides/storybook-catalog.md) and
[recipe builder](../../storybook/lib/recipe.ex).

### What to measure

For each review compare the number of recommended choices for the same
job, the required inputs in the smallest call, host markup, local CSS
overrides and repeated event handlers. Count what moved into the library.
Report saved lines separately from added options. Retain a change only
when it simplifies the caller or removes a verified defect without losing
an existing path. Record any trade in the [score log](2026-12-05-design-system-score-log.md).

### How to trim

1. **Remove discovery noise first.** Exclude private helpers from the public
   index. Keep their implementations. Group variants under one purpose.
   Use 213 as a baseline. Do not set a deletion quota.
2. **Test the least expensive change.** If a use note resolves confusion,
   keep both functions. If the markup and behavior match, share a private
   implementation with the existing signatures. Measure duplicate examples,
   host overrides and required inputs before and after.
3. **Check extension points by behavior.** A single root can forward global
   attributes. A form wrapper must identify the control that receives
   labels, errors, IDs and event targets. Test actual rendered attributes.
   A global attribute may already permit a class. Record an explicit
   exception for multiple roots or a protected control.
4. **Protect compatibility.** Documentation and equivalent private reuse
   are compatible. Treat a new default, changed payload, ID, selector,
   focus path, slot shape or hook as a host change. Propose an additive
   path first. Inventory consumers, test both paths and record the owner,
   successor and end condition in the [migration log](../reference/migration-log.md).
   Release the compatible library before migrating hosts. Remove an old
   path only in a separately approved breaking change after migration.
   To recover, restore the prior package pin with its matching CSS, hooks
   and host calls. Reject a change that cannot be backed out safely.

| Review | Proposed default to test | Distinction to preserve |
| --- | --- | --- |
| R01 | [Content](../../lib/jidoka_ui/content.ex) for a simple message or form. [Chat](../../lib/jidoka_ui/chat.ex) for a room. | Keep citations and attachment slots. Check reply state, keyboard send, dictation and drafts before sharing internals. |
| R02 | [Activity](../../lib/jidoka_ui/activity.ex) for progress. [Review](../../lib/jidoka_ui/review.ex) for the revision under review. | Compare the two run summaries. Compare interactive code display with an escaped, read-only diff. Avoid options that combine unrelated jobs. |
| R03 | Keep ordinary confirmation, typed deletion and a revisioned decision distinct. | In [Overlay](../../lib/jidoka_ui/overlay.ex), target can mean text to type. In Review it can route an event. Preserve that distinction. Check [Oversight](../../lib/jidoka_ui/oversight.ex) separately. |
| R04 | Keep both [signup entry points](../../lib/jidoka_ui/marketing.ex). | The section already calls the embedded form. Verify one form and one submission. |
| R05 | Keep the generated boundary visible to maintainers. | A missing story does not prove lack of use. Include direct callers, generated JS and the separate UIWeb icon helper. |

## Inference Selector pilot

Start with [Inference.selector/1](../../lib/jidoka_ui/inference.ex),
[the integration guide](../guides/inference-selector.md),
[the block](../../storybook/stories/blocks/application/inference_selector.story.exs)
and [the interactive example](../../storybook/stories/templates/inference.story.exs).
Keep the selector as the entry point. The [demo LiveComponent](../../storybook/lib/demo/inference_picker.ex)
shows how to own an asynchronous request in the host.

**Minimum path.** Supply an ID, form, sources, scan, change and submit
events. Show the source first. Show model and reasoning choices only when
they apply. Keep one primary Save action. Test must not save. Keep Clear
separate from clearing the search field. Compare one line for equal saved
and effective values with today's two lines. Retain both labels wherever
the distinction can change a decision.

| Fixture and action | Required evidence |
| --- | --- |
| Standalone, embedded and two simultaneous pickers | One page heading, distinct section names, no duplicate IDs or event crossover. First try the existing show_heading option with host headings. |
| Hosted, local, CLI, custom model and source default | Native and searchable controls submit equivalent IDs. A parent change clears invalid dependent values. Use selection/2 against the current inventory. |
| First load, no sources, failed scan and retry | Loading differs from an empty result. Failed refresh keeps the previous inventory and draft. Troubleshooting remains open. Verify next Tab and returned focus. |
| Delayed test, change A to B to A, scan during a pending result | Compare request ID, selection and revision. Ignore stale results. Clear busy only for the current request. No stale success or save. |
| Model removed or effort unavailable | Identify the lost option. Preserve the saved choice. Separate the effective fallback from the draft. No silent replacement. |
| Failed Save or Clear, denied action, successful save, reload | Keep the draft on failure. Confirm writes in the fixture host before updating saved state. Recheck access in real hosts. Verify the effective value after Clear. |

**Observed on December 12.** In the Codex in-app browser, the live
Settings example kept troubleshooting open through a failed mock scan
and successful retry. The OpenAI draft and saved Ollama selection survived.
At 320 and 390 CSS pixels I saw no page-level horizontal overflow in that
fixture. With two pickers, both titles were level-one headings. After
keyboard activation of Scan, the browser reported page focus on completion.
The next Tab after a failed scan reached Source. P02 and P03 must confirm
the intended behavior. These observations do not establish a WCAG failure.
No provider was contacted. A settings host and a screen reader still need
separate checks.

## Compound shortlist

The following are candidates for a library of tasks. Start with existing
blocks. Add a public function only when two real contexts need the same
inputs, transitions and recovery. One host with a unique policy can keep
a local recipe. Keep the picker as the reference throughout.

| Priority | User goal and existing starting point | Hard case to prove |
| --- | --- | --- |
| 1 | Answer a choice and send a reply. Use the [chat plan](2026-12-12-chat-and-themes.md#chat). | Keep each draft, file and response with the correct room. Never send twice. |
| 2 | Choose a preset or edit a [custom theme](2026-12-12-chat-and-themes.md#themes). | Reject unreadable text. Keep a light chat isolated inside a dark page. |
| 3 | Choose an inference source. Use the selector above. | A late result must never replace a newer choice. |
| 4 | Review an agent action. Compose [run review](../../storybook/stories/templates/agent_run_review.story.exs), evidence and a single approval request. | Reject stale approval. Show actor, effect, scope and denial. |
| 5 | Find and act on records. Use [record workbench](../../storybook/stories/blocks/application/record_workbench.story.exs) with [inspection](../../storybook/stories/templates/browse_and_inspect.story.exs). | Hidden selections, partial failure, narrow table and return focus from detail. |
| 6 | Inspect a failed run. Use [operations inspection](../../storybook/stories/templates/operations_inspection.story.exs). | Pause follow, keep selection and recover a missing artifact. |

D7 selects **one** later operator experiment. Compare run review with the
records workbench. Prefer the stronger evidence of reuse. Each block gets
a stable story link, small and full HEEx examples, inputs, slots, event
payloads, host responsibilities, supported states, keyboard behavior,
tested host contexts, owner and status. Keep exploratory recipes out of
the supported list until reviewed.

## Visual checks

Use these checks for every affected export, including changes to shared
tokens, JS hooks or CSS. Use only the Codex in-app browser for local
browser work. Start the project from `storybook/` with `mix phx.server`.
Use the [live review page](http://localhost:4013/storybook) and a full
example for interactions. Static previews cannot prove events or focus.
The existing [runner](../../scripts/contracts/run.mjs) launches another
browser. Do not use it here. Reuse [contract cases](../../storybook/priv/static/preview/contracts.js)
and exercise their actual keys in the allowed browser.

| When | Minimum proposed check | What blocks acceptance |
| --- | --- | --- |
| Reference setup | Lock revision, fixture IDs, time, language, fonts, zoom, motion, viewport, container, mode, palette and density. Capture twice. Introduce a temporary wrong gap in an isolated sample. | A missed defect, unstable capture or empty preview. Keep dynamic content deterministic. Never hide the control being tested. |
| Each function | Inspect Standard light and dark at 1280×800 default and 390×844 compact. At both widths compare type, line height, gap, alignment, radius, focus, status, icon and surface with the reference. | Missing state, unintended change, duplicate ID, clipping or wrong hierarchy. A scene must identify each target. |
| Each applicable interaction | Inspect default, hover, keyboard focus, active or selected, disabled, pending, empty, success, error and retry. Check long labels, missing values, keyboard order, Escape, name, role, state and announcements. | A blocked path, lost input, duplicate event, unannounced result or color-only signal. Record why a state cannot apply. |
| Shared style or layout | Test all nine palettes in both modes and densities on the reference strip. Toggle system mode. Exercise one affected block per family at 320 CSS px, in a narrow container and with large text. Check reduced motion and RTL where applicable. | Scope leak, unexpected page scroll, invisible focus, wrong compact height or a blocked control. Check wide data tables inside their own scroll region. |
| Changed compound | Verify every transition in isolation and in a full screen. Include two instances when supported. Compare native controls with enhanced controls and inspect after a LiveView patch. | Stale data, crossed targets, lost focus, hidden recovery or incompatible host behavior. |
| Candidate | Rerun affected cases on the exact build. Check installs, updates, host CSS, hooks and keyboard paths. Record human screen reader and task clarity results. | A missing required result stays unverified. Mike can narrow the claimed support explicitly. |

The first pass has **852 component observations** at this baseline.
Group several targets in one labeled capture. The 36 palette, mode and
density combinations apply to the strip. Add four combinations for each
custom palette. Recheck each affected component
where a token, override or palette changes behavior. A shared change with
unknown reach invalidates all potentially affected rows.

Use the [design standards](../inbox/docs/design-standards.md) and
[keyboard contracts](../reference/keyboard-contracts.md). For example,
compare default and compact table rows at 40 and 32 px with standard
content. Let wrapped text increase height. Check text contrast at 4.5:1
for normal text, necessary control boundaries at 3:1 and high-contrast
text at the project target of 7:1. Check [target size](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html)
at 24 by 24 CSS px or document the applicable exception. Check
[reflow](https://www.w3.org/WAI/WCAG22/Understanding/reflow.html)
and [visible, unobscured focus](https://www.w3.org/WAI/WCAG22/Understanding/focus-not-obscured-minimum.html).
Use [combobox](https://www.w3.org/WAI/ARIA/apg/patterns/combobox/)
and [dialog](https://www.w3.org/WAI/ARIA/apg/patterns/dialog-modal/)
guidance for the intended interaction. Observe actual appearance and
behavior in addition to computed token values.

**Keep the review small.** Compare controls side by side at the same
size. Confirm that equal roles use the same type, weight, padding, outline,
radius and state labels. Compare computed values with the token for that
role. Show the same control in the picker or another real use. Record the
smallest reproducible difference. Correct shared rules before local CSS.
Repeat the comparison after each correction.

**Return one evidence row per component and state.** Record task ID,
revision, story and target, environment, input or key, expected and actual
result, before and after captures, measured difference, verdict, reviewer
and repair ID. Use pass, fail or unverified. A missing baseline needs
initial review. A changed baseline needs a reason and independent review.
Never replace the expected result only to pass a check. Keep evidence local
and free of private data. If the browser cannot do a check, inspect source
and record the missing proof. Follow [WAI evaluation guidance](https://www.w3.org/WAI/test-evaluate/)
for the human review.

## Assign one task

The [CSV](2026-12-12-component-backlog.csv) has 73 work items and 60
focused UI reviews. Each review covers one to six functions in one module.
P05 owns the selector verdict. The other 214 candidate functions occur once in
V01–V60. The baseline column is a dated work allocation. Regenerate coverage
from source when the revision changes.

- P0 means correctness or a prerequisite for the pilot. P1 covers shared
  behavior and release risk. P2 covers remaining consistency and future
  work. Priorities order eligible work. All applicable reviews count.
- Read `requires` as checked results. R08 needs all sixty V reviews.
  D references require the owner's recorded answer. `informs` returns
  evidence to a decision. An alternative answer can change dependent tasks.
  Do not infer acceptance from a passing check.
- `direct` means a function story. `scene` means an example matched by
  source and subject to confirmation. `sample` means the earlier inventory
  needed a local render. Check existing templates first. The minus marks
  describe missing explicit declarations. They do not establish defects.
- For B08, R09, R10, A07, C18, C19 and S04 assign one instance at a time. Append
  the export, module, finding, dependency group or host ID. Each returns
  one result. A dependent review needs only its relevant instances.
  For example, V02 needs the clear button fixture and V04 needs the
  container fixture. R08 needs every instance. Close the parent only
  after reconciling all instances.
  Route a failed visual case to a separate R10 repair and repeat its check.
  A failed verdict can supply a repair input. It cannot approve a candidate.
- Mike assigns and accepts. Name one agent for the role in each assignment.
  The integrator checks results and keeps one writer per shared file.
  Review after two or three related tasks and at each milestone. Split
  changes spanning eight files, multiple subsystems or more than three
  independent outcomes. Keep the primary goal and add explicit dependencies.
- Target the next listed review. Use one session per assignment unless Mike
  sets a different budget. Stop affected work for a failed prerequisite,
  unavailable host, conflicting edit or change outside authority. Return
  the gap and continue independent checks. No task here grants permission
  to change Git state, contact a service, delegate, spend money or release.

Example assignment for the first task, when local implementation is authorized.

~~~text
A01. Return one accurate public component list for Jidoka UI.
Read the catalog, the Storybook index builder and test/catalog_test.exs.
Compare Phoenix declarations with callable exports. Keep the hidden-doc
rule. Make a missing entry, private entry and duplicate fail the test.
Show the before and after names. Keep the public component API unchanged.
Return the diff, checks, remaining risks and next dependency to Mike.
~~~

### Read the review queue

| IDs | Review together |
| --- | --- |
| V01–V10 | Actions, fields, selection, layout, feedback, navigation, theme, badges, icons and tables |
| V11–V17 | Shell, dates, locale, dialogs, commands, navigation and recovery |
| V18–V26 | Metrics, records, charts, workbench, editing and authentication |
| V27–V35 | Chat in M3, then content, code, citations and discussion in M4 |
| V36–V46 | Activity, agents, approvals, runs, evidence and memory |
| V47–V54 | Operations, workspace, files, sources, uploads, tools and billing |
| V55–V60 | Public site navigation, page sections, editorial content, pricing, media and forms |

## Owner decisions

Use the [decision CSV](jidoka-ui-roadmap.csv) under the
[storage rules](../agents/issues.md). All decisions remain open.
D1–D4 and D8 have no decision blockers. Evidence can still be pending.
Treat older paths and historical claims as leads. Preserve original records.
The owner records the answer, evidence, date and revision after review.

| Review | Question or next action | Reopen when |
| --- | --- | --- |
| D8 now | Accept one package with task-based Blocks, or choose a different boundary. | Two hosts need independent version support or incompatible dependencies. |
| D11 after T01 | Choose editable theme roles and host storage. | New role, invalid value or contrast failure. |
| D12 after C04 | Choose a recipe or a shared choice card trial. | A second host needs a different event or a permission check. |
| D9 after B01 and B03 | Choose the comparison profile, baseline location and reviewer. | One missed regression or two false alarms in ten comparisons. |
| D1 and D4 after picker checks | Verify existing host fit and embedded behavior. | One incompatible form, heading, recovery or focus path. |
| D2 and D3 | Confirm the supported install reference. Choose narrow table behavior with R06 evidence. | Install failure or a hidden action at a required width. |
| D10 after R01–R05 | Accept the disposition of each overlap. Keep public removals separate. | First conflicting caller or lost capability. |
| D5 after D1, D3 and D4 | Set required release checks, environments and human reviewers. | New supported runtime or uncovered regression. |
| D6 after D2 and D5 | Judge the candidate evidence. | Revision, dependency, asset or supported host changes. |
| D7 after D6 | Choose one task for reuse across hosts. | Two contexts cannot share the behavior. |

## Baseline and evidence

Inspected December 12, 2026 at `a8daf71` with Elixir 1.20.5 and OTP 29.
The project [score log](2026-12-05-design-system-score-log.md) supplies
earlier targets. This plan updates the evidence for T1, T3–T5, T8 and
C6. It leaves earlier measurements intact.

| Direct check | Observed result | Follow-up |
| --- | --- | --- |
| [Catalog](../../lib/jidoka_ui/catalog.ex), [generator](../../storybook/lib/mix/tasks/jidoka_ui.index.ex), [test](../../test/catalog_test.exs) | 228 indexed names. 213 callable public component functions in 37 modules. 15 private helpers. 168 stable and 45 beta by module. The default is stable. All use the same owner label. | A01, A04, A06. Test exact set equality and uniqueness. Avoid the same private-function blind spot in test and generator. |
| [Component index](../reference/component-index.json) versus fresh build | Three stale rows. Only 44 public functions have recipe examples there. The generator reads block recipes. Its check excludes example text. | A04, A05, A10. Compare HEEx semantics and resolve every example target. |
| Render inventory | 140 direct stories, 61 example matches, 12 local samples. 87 generated exports in 70 modules with 51 preview matches. An attempted contact block render needed LiveComponent state. | B08, R05, R09. A source match is provisional. Verify contact inside its live example. |
| Public attribute scan | 25 lack rest and 11 lack class. The groups overlap at six functions, leaving 30 distinct cases. | B05. Test the rendered element before changing the API. |
| Root tests and [token checks](../../test/tokens_test.exs) | 121 tests passed. Token outputs current. Zero gating failures among 882 pairs. Five literal colors remain. The [score command](../../lib/mix/tasks/jidoka_ui.scores.ex) reports 263,476 CSS bytes and 355,377 JS bytes. | B02. Four shadows and one danger hover mix. Compare source bytes separately from actual host transfer size. |
| Storybook and automation | The index check failed. The prior locked fetch reported an out-of-date lock and flagged six packages. Storybook compiled locally. No repository CI caller was present. | A02, A03, A07, A08. Separate advisory evidence from actual exposure. Check the local [Mix project](../../mix.exs) before adopting a shared workflow. |
| Host source | A maintained settings host already uses the selector with its own heading. A second integration uses the selector helpers. Jidoka at `ec0a4a6` pins v0.6.0 at `a8daf71`. Its chat source references 16 of 24 Chat functions. | A09, C01, P06, P07, S04. No host test or upgrade was run. The owner still decides the supported source. |

Recheck in the package with `mix format --check-formatted`,
`mix compile --warnings-as-errors`, `mix test`, `mix jidoka_ui.tokens --check`,
`mix jidoka_ui.contrast`, `mix jidoka_ui.lint_colors --verbose` and
`mix jidoka_ui.scores`. In Storybook check format, compile and
`mix jidoka_ui.index --check`. Reproduce locked installs in isolated
copies. The lint command reports counts. The token test enforces the limit.
Use the public [Jido workflows](https://github.com/agentjido/github-actions)
for the standard CI caller. Validate the actual inputs before use.

## Research behind D8

The source search on December 12 covered the local package, consumer Mix
declarations and calls, the HexDocs package guides, published design systems
and W3C guidance. Queries covered component contribution criteria and
reusable task patterns, Phoenix slots and state, story variations and
examples, visual baselines and manual accessibility checks. This comparison
addresses catalog structure. It does not select a screenshot service or
introduce a new library.

| Checked source | Application and limit |
| --- | --- |
| [GOV.UK contribution criteria](https://design-system.service.gov.uk/community/contribution-criteria/) and [Carbon patterns](https://carbondesignsystem.com/patterns/overview/) | Require evidence of reuse and a distinct task. Compose existing parts. The two-context threshold is a local proposal. |
| [Phoenix.Component](https://hexdocs.pm/phoenix_live_view/Phoenix.Component.html) and [LiveComponent](https://hexdocs.pm/phoenix_live_view/Phoenix.LiveComponent.html) | Use function components and slots. Add local state only with an event-handling need. Guides read at 1.2.16. Verify against locked 1.2.15. |
| [Phoenix Storybook 1.5](https://hexdocs.pm/phoenix_storybook/PhoenixStorybook.Story.html) and [the local catalog](../../storybook/lib/catalog.ex) | Use direct variations for controls and LiveView examples for transitions. Nine configured palettes include two accessibility palettes. |
| [Visual baseline review](https://storybook.js.org/docs/writing-tests/visual-testing) and [WAI evaluation](https://www.w3.org/WAI/test-evaluate/) | Compare to an accepted image and retain human review. The JS Storybook add-on is not a verified Phoenix integration. |
| [WCAG 2.2](https://www.w3.org/TR/WCAG22/) and the linked interaction patterns above | Use testable outcomes. Pattern guidance is advisory. Only actual user and browser checks can establish host behavior. |

Proposed equal weights for D8. Each criterion ranges from zero to two.
For discovery, count whether a developer can find the control and the
complete task through a single indexed route. For continuity, score two
for unchanged installs and calls, one for a compatibility adapter and zero
for a forced migration. For independent delivery, score two for independently
versioned blocks, one for separate checks within one release and zero for
one undifferentiated delivery. Preserve host ownership and accessible
behavior for every option. The ratings below are design judgments.

| Option | Discovery | Continuity | Independent delivery | Total |
| --- | --- | --- | --- | --- |
| Keep the present gallery | 1. The gallery omits Blocks from its component sweep. | 2. Current calls stay. | 0. One package and no separate checks. | 3 |
| Curate one package | 2. Link both paths from the same review page. | 2. Keep current calls. | 1. Check blocks separately. | 5 |
| Split with a compatibility adapter | 2. A shared index could still link both. | 1. Maintain version and dependency adapters. | 2. Independent tags. | 5 |

The tie is sensitive to the value of independent releases. Current
[package declarations](../../mix.exs), the [review page](../../storybook/stories/component_review.story.exs)
and the selector's direct use of controls favor the reversible single
package trial. A split has no measured host benefit yet. Trial discovery
with a developer who must find an input and the selector without hints.
Revisit D8 if the trial fails or the version needs diverge. Other unknowns
are private consumers, actual browser coverage and reviewer capacity.
