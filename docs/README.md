# Jidoka UI documentation

- [Install Jidoka UI v0.7.0 from GitHub](../README.md#add-the-git-dependency).
  The [package README](../README.md) also explains how to run Storybook
  and add or upgrade a component.
- [Contribution guide](../CONTRIBUTING.md) covers the test groups, generated
  files and package checks. See the [changelog](../CHANGELOG.md) for upgrade notes.
- [Documentation instructions](AGENTS.md) explain how to collect, review, and
  maintain project documents.
- [Yaru project role](ROLE.md) gives the project's purpose and decision rights.
- [Inbox and intake log](inbox/README.md) lists material that needs review.
- [Third-party source](../THIRD_PARTY.md) and the [Chelekom license](../LICENSE-CHELEKOM)
  record the source and license of generated components.

## Guides

- [Examples](../examples/README.md) covers Northline, the Phoenix starter,
  the static page, programmable blocks and the UI lifecycle.

- [Programmable UI](guides/programmable-ui.md) explains the single namespace, host migration and authoring policy.
- [Chat and themes](guides/chat-and-themes.md) covers custom colors, presets and reusable chat blocks.
- [Flow Builder](guides/storybook-catalog.md#connect-a-flow-builder) shows how to edit a draft with Easel.
- [Implementation and verification](plans/2026-12-12-implementation.md) lists the local checks and open decisions.
- [Inference Selector integration](guides/inference-selector.md) shows how to
  connect a picker to app discovery, test requests, and settings storage.
- [Static prototype guide](guides/static-prototype.md) shows how to start a
  clickable app mockup with HTML, Jidoka UI's CSS, and browser JavaScript.
- [Storybook catalog guide](guides/storybook-catalog.md) covers the Mineral overview,
  the two libraries and the theme matrix.

## Reference

- [External component and block catalogs](reference/external-ui-catalogs.md)
- [Design systems for inspiration](reference/design-system-inspiration.md)
- [Keyboard contracts](reference/keyboard-contracts.md) give the keys, roles,
  and focus model of each interactive component.
- [Design system hill climb for Jido applications](plans/2026-12-05-design-system-hill-climb.md)
  indexes Petal, Flowbite, Flowbite Blocks, and Mishka Chelekom.
- [Jidoka UI design standards](inbox/docs/design-standards.md) describe the
  shared surfaces, color modes, and spacing.

## Plans

- [Visual consistency and Easel for the next tag](plans/2026-12-21-integration-roadmap.md)
  gives the first measured differences, the Flow Builder example, the
  [installation checks](plans/2026-12-21-integration-roadmap.md#installation-and-tag)
  and the [open decisions](plans/jidoka-ui-roadmap.csv).
- [Component roadmap](plans/2026-12-12-component-roadmap.md) records the
  [pre-adoption milestone](plans/2026-12-12-component-roadmap.md#pre-adoption-milestone--12-december-2026) and
  [local verification](plans/2026-12-12-component-roadmap.md#local-consistency-results).
  See the [simplification milestone](plans/2026-12-12-component-roadmap.md#simplification-milestone) for the API review, browser repairs and final checks.
  [Chat blocks and themes](plans/2026-12-12-chat-and-themes.md) covers
  23 block candidates, custom palettes and the Jidoka migration.
  [Agent backlog](plans/2026-12-12-component-backlog.csv) ·
  [Owner decisions](plans/jidoka-ui-roadmap.csv)
- [Inference Selector implementation plan](plans/2026-11-25-2122-inference-selector-plan.md)
