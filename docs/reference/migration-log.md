---
title: Migration log
status: current
last-reviewed: 2026-12-21
evidence: priv/static/jidoka_ui.css, priv/tokens/source.json, lib/jidoka_ui/catalog.ex, docs/reference/component-index.json
---

# Migration log

Each release adds one entry. An entry lists the changed classes, tokens,
events, and attributes, and each change that a host can see. Hosts read the
entry before they update.

## v0.7.0

Use the [Git dependency](../../README.md#add-the-git-dependency) and update
the stylesheet and hooks together. To use [Flow Builder](../guides/storybook-catalog.md#connect-a-flow-builder),
also add `{:easel, "~> 0.3.4"}` to the host.

### Mineral defaults

- An unconfigured scope now uses Mineral. To keep the old colors, set
  `palette="standard"` on `Theme.scope` or `data-jidoka-palette="standard"`
  on the wrapper. Existing named presets retain their color values. Use
  `Theme.default_palette/0` for the default and `Theme.palettes/0` for the list.
- Mineral, Slate and Paper add three reserved IDs. Before upgrading, rename
  any custom copy called `mineral`, `slate`, or `paper` and update references to it.
  Keep its base and overrides. Check the copy with `Theme.validate/1`.
- Default controls use 30px, compact controls use 28px and control corners
  use 6px at a 16px root size. The new `--jidoka-row-height` token sets
  the default row height to 34px. Compact and relaxed rows remain 32px and
  48px. Check fixed-height layouts, focus rings and any virtual scroll sizes.
- Subtle badges use a shape and text. Choose `weight="outline"` for a
  boundary or `weight="solid"` for emphasis. Update the package and its
  generated CSS together. Existing component names and events stay the same.
- Storybook starts at [Overview](../../storybook/stories/overview.story.exs).
  Link directly to `/storybook/block_library` to open Blocks.

### Combined UI package

Jidoka UI v0.7.0 requires Jido 3.0.0-beta.3. Remove `:jido_ui`
and use one `:jidoka_ui` dependency. Existing HEEx component calls stay
the same. The programmable API moves from `Jido.UI` to `Jidoka.UI`
without compatibility modules. Use `Jidoka.UI.SurfaceCatalog` for
schemas and actions. Keep `Jidoka.UI.Catalog` for component status.
Move LiveView configuration to `:jidoka_ui` and use the new module name.
Existing v1 definitions, releases and snapshots keep their catalog
identities. Follow the [migration and rollback steps](../guides/programmable-ui.md#choose-a-provider).

### Chat and themes

- Existing preset calls remain valid. The new `custom` map overrides
  five scoped color roles. The new `--jidoka-danger-action-hover` token
  also participates in the contrast checks. Update CSS and hooks together.
- `Chat.thread_link` retains click and value. It also accepts patch,
  href and empty_label. With no action it renders a static count.
- `Chat.choice_card` and `Theme.editor` are alpha. `Catalog.status/2`
  reports function exceptions to module status. Unknown modules start
  at alpha. The index omits private functions and links shared examples.
- `JidokaChatChoice` restores focus after a choice. The composer ignores
  input method events before it checks suggestion keys.
- The selector accepts `summarize_match`. During a scan the button uses
  `aria-disabled` and drops its click event. Keep the host busy check.
  See [integration](../guides/inference-selector.md).

## v0.6.0

### Visible changes

- Dark mode: the accent fill is lighter in seven palettes (standard,
  colorblind, ocean, forest, amethyst, ember, rosewood). It now has 3:1
  contrast on the work plane.
- High-contrast light palette: `--jidoka-success` is darker (#03561f).
- Compact table rows are 32 px, not 41 px. Table cells use
  `box-sizing: border-box`.
- Focus rings use `--jidoka-focus-width` and `--jidoka-focus-offset`. Rows
  and cells get an inset ring.
- Tables in a scroll region show a shadow at an edge that has hidden
  content.
- Field errors show a "!" mark and have no list bullets.
- Right-to-left pages: in Tabs, Toolbar, ToggleGroup, Menubar, RadioGroup,
  and horizontal Slider, ← moves to the next item.
- Nested dialogs: Escape closes only the top dialog.
- ContextMenu: the first ↑ with no highlight goes to the last item.

### Tokens

- The token source is `priv/tokens/source.json`. `mix jidoka_ui.tokens`
  writes `priv/static/jidoka_ui/tokens.css` and `tokens.json`.
  `jidoka_ui.css` imports `tokens.css` first.
- Added: `--jidoka-space-2` to `--jidoka-space-32`, `--jidoka-duration-*`,
  `--jidoka-ease-*`, `--jidoka-size-12` to `--jidoka-size-32`,
  `--jidoka-type-caption`, `--jidoka-type-display`,
  `--jidoka-numeric-features`, `--jidoka-id-features`,
  `--jidoka-focus-width`, `--jidoka-focus-offset`, `--jidoka-focus-inset`,
  `--jidoka-bp-*`, `--jidoka-container-*`, `--jidoka-surface-1` to `-4`,
  24 `--jidoka-icon-*` masks, `--jidoka-data-cat-1` to `-8`,
  `--jidoka-data-seq-1` to `-5`, `--jidoka-data-div-1` to `-5`.
- Changed: `--jidoka-space` and `--jidoka-panel-padding` use
  `var(--jidoka-space-16)`. `--jidoka-motion-fast` uses
  `var(--jidoka-duration-fast)`.
- Removed: none.

### New modules (status beta)

`Agent`, `Evidence`, `Files`, `Icon`, `Operations`, `Overlay`, `Oversight`,
`Run`, `Workspace`. The [component index](component-index.json) lists each
function, its attributes, and its events.

### New attributes and functions on stable modules

All are optional. Existing calls render the same markup, except where the
visible changes above say otherwise.

| Module | Addition | Events |
| --- | --- | --- |
| `Button` | `button` `stable`; `icon_button/1`; `split/1` | `split`: `on_click`, `on_select` (`value`) |
| `Badge` | `badge` `weight`; `counter/1`; `label/1` | `label`: `on_remove` (`value`) |
| `Field` | `input` `optional`, `counter`, `loading`, `<:leading>`, `<:trailing>` | — |
| `Controls` | `combobox` `loading`, `loading_label`; `validation_summary` `focus` | — |
| `Table` | `data_table` `hidden_columns`, `resizable`, `row_expanded`, `on_expand`, `<:expansion>`, `<:col key>`; `column_menu/1`; `row_menu/1` | `on_expand` (`id`); `column_menu` `on_change` (`columns`); `row_menu` `on_select` (`id`, `value`) |
| `Command` | `palette` `scopes`, `scope`, `on_scope`, `parent`, `on_back`, `recent_label`; `<:action recent keys nested>` | `on_scope` (`scope`), `on_back` |
| `Feedback` | `skeleton` shapes `row`, `avatar`, `card`, `message`, `table`, and `delay`, `lines`; `toast_region/1`; `load_more/1` | `toast` `on_action` (`id`); `load_more` `on_load` (`direction`) |
| `Navigation` | `tabs/1` | `on_change` (`value`) |
| `Content` | `code_view/1` | `on_wrap` (`wrap`) |
| `Layout` | `container/1` | — |
| `Chart` | `series` on `bar_chart`, `line_chart`, distribution segments | — |
| `Chelekom.Toast` | `politeness` | — |

### New hooks

`JidokaTypeahead` and `JidokaShortcutHelp` in `components.js`. `hooks.js`
registers both. Hosts that list hooks by name must add them.

### New classes

`.jidoka-icon`, `.jidoka-container`, `.jidoka-caption`, `.jidoka-display`,
`.jidoka-numeric`, `.jidoka-id`, `[data-jidoka-surface]`, `[data-series]`,
and the block classes of each new module (`.jidoka-tool-call`,
`.jidoka-approval-request`, `.jidoka-source-panel`, `.jidoka-agent-card`,
`.jidoka-budget`, `.jidoka-workflow`, and others). See the
"Foundations F2–F10", "Components C1–C15", and agentic sections in
`jidoka_ui.css`.

## R1–R10 (first refinement set)

| ID | Change | Host impact |
| --- | --- | --- |
| R1 | `high-contrast` palette, as tokens only. | New palette value. |
| R2 | A shape for each status, and a color-blind-safe success and danger pair (`colorblind` palette). | New palette value. Status marks have shapes. |
| R3 | `--jidoka-elevation-*` tokens: sunken, raised, overlay. | New tokens. |
| R4 | `Feedback.alert` has an icon and a tint, and no side stripe. | Visible: alerts change look. |
| R5 | `Feedback.empty_state` has a visual, a reason, and next actions. | New optional slots. |
| R6 | Timeline rail badges by object kind, condensed events, day breaks. | New optional attributes. |
| R7 | Table row-height tokens, end-aligned tabular numbers, a sticky header. | `data-type="number"` on numeric cells. |
| R8 | AI label, review state, "How this was made", numbered citations. | New components in `Content`. |
| R9 | Keyboard contracts for each component. Six gaps closed in this release. | See [keyboard contracts](keyboard-contracts.md#known-gaps). |
| R10 | Block recipes with Preview, HEEx, Host events, and Install tabs. | New Storybook Recipes page. |
