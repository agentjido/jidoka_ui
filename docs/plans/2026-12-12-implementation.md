---
title: Component implementation and checks
status: returned for review
last-reviewed: 2026-12-12
baseline: a8daf71
---

# Component implementation and checks

**Purpose.** Record the local changes to Jidoka UI and the limits of the
tests. Use the [integration guide](../guides/chat-and-themes.md) to try the
candidate. The [backlog](2026-12-12-component-backlog.csv) assigns the next
checks. Mike owns the [decisions](jidoka-ui-roadmap.csv). No release is ready.

The [recipe update](../guides/programmable-ui.md#compose-a-block) adds
`Collection.record_page` and `RecordEditor.field_form`. The index now lists
217 public functions across 200 stories. The five recipes reuse existing catalog nodes.
The [Storybook libraries](../guides/storybook-catalog.md#find-a-block-or-component)
show one function at a time and list 77 HEEx stories alongside the five
recipes. Of the 217 functions, 168 are stable, 47 are beta and two are alpha.
The milestone counts below describe the earlier component review.

## Milestones

| Review | Evidence returned | Work still open |
| --- | --- | --- |
| M1 · Catalog | 215 public functions in 37 modules. Removed 15 private helpers from the index. Added two alpha components. The [registry](../../storybook/lib/component_registry.ex) supports search, module and status. | Review owners and release scope. Bring the tested dependency changes into a clean checkout before hosted CI. |
| M2 · Theme | One source for nine presets. The editor accepts five roles in two modes. The [matrix](../../storybook/stories/foundations/theme_matrix.story.exs) compares 36 preset and four custom cases. | Confirm the visual reference and the host storage model. Check system mode changes, portals and assistive output. |
| M3 · Chat and picker | Two rooms, retry, stop, file and choice states. The selector keeps focus and can combine matching summaries. The host trials below use fixtures. | Check dictation consent, real uploads, mixed input methods, streaming and reconnects in the target host. Review picker labels and priority. |
| M4 · Composition | [14 library entries](../../storybook/stories/block_examples.story.exs) group the 23 block candidates and their parts. Conversation search, thread and activity examples reuse the existing UI. | Finish V01–V60 and P05 state reviews. Test a second real chat host. Review optional evidence and work flows. No blanket removal of wrappers. |
| M5 · Adoption | Isolated Jidoka build, focused tests, full precommit and rollback. CI configuration prepared locally. | Check real host pages, actual lock changes and hosted CI. Obtain human usability results and an approved UI revision. |
| M6 · Next block | The library links existing approval, inspector, record, import and queue examples. | Select the next task under D7. Compare two consumers before promoting another recipe. |

A returned item has evidence for owner review. A partial item still has
a known gap. Proposed items have no completed review. Passing render tests
does not approve any visual design or interface.

## Registry and cleanliness

- [Catalog tests](../../test/foundations/catalog_test.exs) compare exported functions to
  component metadata and the generated list. The [index](../reference/component-index.json)
  has 168 stable, 45 beta and 2 alpha entries. Unknown modules start at alpha.
- [Preview tests](../../storybook/test/preview_test.exs) render every direct
  variation and each shared example at its initial state. The 140 direct
  targets and 58 example targets cover 215 names. A shared example can
  contain several functions. Its source match alone cannot prove that
  every conditional part is visible. The index check excludes free-form
  example strings. A temporary count of 214 failed that check.
- The twelve missing samples now have stories for [clear](../../storybook/stories/components/forms/clear_button.story.exs),
  [release review](../../storybook/stories/components/review/release_review.story.exs)
  and [contact and signup](../../storybook/stories/components/marketing/contact_forms.story.exs).
- The candidate has zero raw color findings. The previous five came from
  shadow and danger hover rules. Contrast now checks the danger hover
  action as well. There were zero required failures across 900 reported
  pairs, including decorative pairs. The score command reports 264,664
  CSS bytes and 356,082 JS bytes before minification. These are source
  sizes. The prior totals were 263,476 and 355,377.
- Thirty functions still need an extension review. Of these, 25 lack
  explicit `rest`, 11 lack explicit `class` and six lack both. Verify the
  intended target before adding attributes to a compound control.
- Run `mix format --check-formatted`, `mix compile --warnings-as-errors`
  and `mix test --warnings-as-errors` in both projects. Run
  `mix jidoka_ui.tokens --check`, `mix jidoka_ui.contrast`,
  `mix jidoka_ui.lint_colors --verbose` and `mix jidoka_ui.scores` in the
  root. The local package suite passed 129 tests and Storybook passed
  eight tests on both the original locks and the candidate locks. Run `mix jidoka_ui.index --check` in Storybook. See the
  [local CI caller](../../.github/workflows/ci.yml). Its configurable
  quality jobs use package token and color commands. No Credo or Dialyzer
  result is claimed.

## Browser observations

The Codex in-app browser ran the following Storybook checks. The tests
used invented messages and no provider requests.

| Case | Observation |
| --- | --- |
| Registry | Search found the button, selector and choice card. Chat returned 25 entries. The alpha filter reduced that group to one. The clear example restored input focus. The review and contact examples opened. |
| Theme comparison | All 40 scopes had the requested color scheme and no horizontal overflow at 1280, 390 and 320 CSS px. Studio used 36 px and 32 px buttons. Two repeated measurements agreed. An isolated CSS change to 50 px flagged exactly the dark compact Studio sample. This is a geometry check, not a screenshot comparison. |
| Appearance | An invalid reserved name disabled Save and kept the valid preview. The sample saved in browser storage and loaded again. The draft survived a mode change and picker open and close. Clear removed it. |
| Choice | The failure switch initially sent no state. After repair a failed reply restored focus to the original option. A retry showed the result in all three views and focused only the initiating view. |
| Rooms | A failed post kept its draft and the other room's file. Retry inserted one post. Enter sent a rich message. Stop suppressed a late response. Another draft survived a theme change and history load. |
| Conversations | Searching for build returned one hit. Escape closed its thread and returned focus to the reply button. |
| Inference | The two-picker example had one h1. A failed scan kept focus on Scan sources. Tab went to Source. The alternate summary showed the matching saved and effective choice once. |

For full acceptance, use the [visual protocol](2026-12-12-component-roadmap.md#visual-checks).
Record keyboard, interaction, overflow and assistive results for every
applicable state. No screen reader, live provider, real mailbox, production
storage or external browser was used.

## Dependency trial

The first trial predates the combined package. After adding Jido, a
locked fetch failed for Storybook. Both demo apps also needed the new
dependencies. In an isolated copy, the package, Storybook, the Phoenix
starter and Northline passed `mix deps.get --check-locked`,
`mix deps.unlock --check-unused` and `mix hex.audit` with the new locks.
Hex reported no retired packages or advisories on 2026-12-12.
Some dependencies emitted compilation warnings. No private registry was
required. An audit checks the selected packages at one point in time.

| Project and parent | Initial version | Trial version | Hex advisory IDs with prefix EEF-CVE-2026- |
| --- | --- | --- | --- |
| Both · Phoenix | 1.8.17 | 1.8.18 | 121807 |
| Both · Phoenix LiveView | 1.2.15 | 1.2.16 | 144442 |
| Root dev through Mint and Storybook through Bandit · HPAX | 1.1.0 | 1.1.1 | 129527, 139970, 144493 |
| Storybook · Ash | 3.38.1 | 3.41.0 | 137446, 135701, 126333, 137159, 140867, 118894, 141127 |
| Both · Decimal | 3.2.0 | 3.2.1 | 137152 |
| Both · Mint | 1.11.0 | 1.12.0 | 134902, 144982, 144881, 143856, 142018, 140329 |
| Root · YAML Elixir | 2.12.2 | 2.13.0 | 140436 |
| Storybook through Phoenix Storybook · MDEx | 0.14.9 | 0.15.1 | 131906, 134915, 134916, 135699, 136129, 136130, 136268, 137162, 129522, 135775 |

Review the package and Storybook locks together. The resolver also changed Plug and WebSock
in both projects and Bandit, Ecto, MDEx Native and Spark in Storybook.
Keep the prior locks for a rollback. Do not publish the candidate on the
basis of a local test.

## Consumer trials and order

| Snapshot | Scope | Result |
| --- | --- | --- |
| Jidoka at 5ca9d60f | Pinned v0.6.0, then local components with host adapters | 51 pinned chat tests. 89 initial focused tests. After the asset fix, 62 focused tests and 1,054 precommit tests passed. The previous version rebuilt and passed 79 tests after patch reversal. |
| Hozen at 98f1e2c | Settings LiveView with mocked discovery, choice, test, save, clear and changed catalog | Two selected tests passed with v0.5.0 and with the candidate. The initial SQLite setup logged a lock warning. |
| BeamWeaver at ea31b51 | Loopback settings render, remote restriction and asset responses | Three tests passed with v0.5.0 and with the candidate. This did not exercise a live provider or save. |

The Jidoka trial used the new choice and link in place of duplicate markup.
The two host files lost 35 lines in total. Permission cards, persistence,
membership, delivery and execution remain in the host. Presets use a
separate cookie with Plum fallback. The app mode preference is unchanged.
Custom theme persistence is still a host decision.

One build resolved JavaScript from the old pin while Elixir used the
local checkout. The trial gives local assets priority in dev and test.
The rebuilt bundle contained `JidokaChatChoice` and the editor CSS.
The active host checkout was not edited. The Phoenix starter and Northline
compiled with warnings as errors. Neither had tests at the time of the trial.
See the current [examples](../../examples/README.md) and
[Northline tests](../../examples/northline/test).
Live host pages, cross-tab persistence, Hancho, the ReqLLM
maintainer application and EBoss remain unverified.

1. Check the locked builds and hosted CI for the selected revision.
2. Finish the owner and usability checks. Ship the UI code and matching
   assets together only after approval.
3. Move the host to that revision before adopting the host changes.
   Verify the approved pin with no local path override. Keep a rollback
   copy of the old host rendering, assets and dependency.
4. If the upgrade fails, revert host code, CSS, hooks and pin together.
   Check one draft, attachment and thread, then restore the prior palette.
