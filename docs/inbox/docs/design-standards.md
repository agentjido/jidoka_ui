# Jidoka UI design standards

Use these standards for Phoenix workbench components. Keep page layout,
component behavior, and appearance separate.

## Surfaces and hierarchy

| Surface | Purpose | Token or component |
| --- | --- | --- |
| Canvas | Quiet background for the full page | `--jidoka-canvas`, `UI.Theme.scope` |
| Work plane | Primary work and decisions | `--jidoka-work-plane`, `UI.Layout.panel` |
| Well | Filters, metadata, and supporting evidence | `--jidoka-well`, `UI.Review.evidence_panel` |
| Floating | Active overlays and confirmations | `--jidoka-floating`, `UI.Review.confirmation_dialog` |

Each surface has one elevation token. Do not add other shadows.

| Surface | Elevation | Rule |
| --- | --- | --- |
| Canvas | None | Flat. Put only work planes on it. |
| Work plane | `--jidoka-elevation-raised` | Hairline border and a 1px shadow. |
| Well | `--jidoka-elevation-sunken` | No border and an inset top shadow. Put wells only on a work plane. |
| Floating | `--jidoka-elevation-overlay` | A 1px ring and a wide shadow. `--jidoka-shadow` uses this value. In dark mode the ring gives the edge. |

Use `UI.Layout.split` for a primary work area and a secondary evidence rail.
When the container is narrow, the evidence rail follows the primary content.
If an action opens new content in the rail, move focus to that content and
give the user a way to return to the action. Reserve
the strongest visual emphasis for the main decision or primary action.
Use Inter for interface text and JetBrains Mono for code when the host
supplies those fonts. The package includes system font fallbacks.

Use the shared type sizes for secondary details, control labels, body text,
section titles, and dialog titles. Use compact metrics in a labeled metric
group when the values summarize work on the same page. A linked metric has
a trailing arrow before hover. Use a section disclosure for secondary
information or filters that expand in the page. Keep the current state or
active filter visible in the summary. Use the shared floating surface,
scrim, and layer tokens for menus and dialogs that sit above surrounding work.

## Appearance

Color mode, palette, and density are independent. Use
`UI.Theme.scope` around the part of the app that uses Jidoka UI.

- Use `system`, `light`, or `dark` for color mode. System mode follows the
  browser preference. The stylesheet uses native CSS color schemes.
- Mineral is the default. Slate has blue accents. Paper has warm surfaces.
  The original presets remain available as `standard`, `ocean`, `forest`,
  `amethyst`, `ember`, `rosewood`, and `plum`.
- Use regular 13px type for controls and names. Use 12px for field labels
  and status text. Use 14px for paragraphs and section headings. Use weight
  500 for key actions and headings. Use a shape and a word for status.
  Reserve filled badges for urgent states.
- Use `high-contrast` or `colorblind` as accessibility palettes. High contrast
  gives 7:1 text, 3:1 edges, and 3px focus rings in both modes. Colorblind
  keeps the standard surfaces and changes success to blue and danger to
  orange. Let the user select these palettes in the host settings.
- Use `default` or `compact` for density. Compact reduces padding and the
  height of controls and table rows. The default control height is 1.875rem.
  Compact controls use 1.75rem. Default rows use 2.125rem. Compact rows use
  2rem. Content can increase the row height. Set `density` on a table to `compact`,
  `default`, or `relaxed` (3rem) to override the theme.
- Use semantic tokens to add a brand variation. Set overrides on the theme
  wrapper or in a host stylesheet loaded after Jidoka UI. Put dialog roots
  and content that uses the theme inside the same scope.
- Use `--jidoka-control-border` for controls that need a visible boundary and
  `--jidoka-border` for surface edges and separators. Use `--jidoka-accent-ink`
  for accent text and `--jidoka-focus` for focus rings. Check new palettes
  against the work plane and the well in both modes.
- Use `--jidoka-hover-surface` for a temporary hover treatment on quiet
  controls. Use `--jidoka-selected-surface` for a persistent selection, and
  pair it with the native checked state, an active border, or another cue.
- Store theme preferences in the host application. Pass the values into
  the wrapper during initial page rendering when they are available.

## Status and identity

Use text with a status color. Every status and badge tone also has its own
shape, so color is never the only cue: a check for success, a triangle for
warning, an octagon for danger, an "i" for info, a clock for stale, a half
circle for incomplete, a ring for unknown, and a play mark for running. The
shapes are the `--jidoka-shape-*` tokens. Keep stale, unknown, and
incomplete evidence distinct. Alerts use the same shapes as their icon. Show the source and target for reviews. Explain a disabled action
in visible text when the user needs to know how to make it available.

Agent, artifact, thread, and evidence use the object color tokens
`--jidoka-object-agent`, `--jidoka-object-artifact`, `--jidoka-object-thread`,
and `--jidoka-object-evidence`. Apply them to specific cues such as agent
avatars and source links. Keep those colors independent of success, warning,
and failure.

Mark content that an agent wrote with `UI.Content.ai_label`, or set
`generated` on `UI.Chat.message`. Keep the label until a person reviews the
content. Put `UI.Content.provenance` under the content: it shows the review
state and a *How this was made* list of the inference profile, tools,
sources, and run time. Number citations with `index` so they match the
sources list. In a timeline, set `kind` on `UI.Activity.audit_event` to show
who or what acted, and set `condensed` on low-signal events.

## Component behavior

- Use native controls for forms, navigation, and disclosure. Use Chelekom
  headless controls when they supply the necessary markup or interaction.
  Both `UI.Field.input` and `UI.Controls.combobox` connect help and error
  text to the control that receives focus.
- Keep filters, pagination, stream IDs, selection scope, and authorization
  in the host LiveView or Gervaz resource. Set `type="number"` on numeric
  table columns so that the values align at the end with tabular figures.
  An empty state names the reason and the next step. For a first run, name
  the event that fills the list. For a filtered list, name the filters and
  the number of hidden items. Give a select-visible control a
  visible-page label and keep the selection count current. Use button or
  link controls for row actions so they work with a keyboard.
- Use the same focus treatment for buttons, links, and form controls. Give
  each control an accessible name. Place Cancel first in confirmation dialog
  actions. Show loading, empty, error, and ready states in the work area.
  Keep motion limited and respect reduced-motion preferences.
- Give standalone icon controls, labeled choices, and disclosure summaries
  larger touch targets on devices with a coarse pointer.
- Include the exact target, source, required permission, and expected effect
  in an approval preview. The host checks these again when it runs the
  action. Use `UI.Content.copy_button` for text that the user can already
  access because the text is delivered to the browser.
- Verify new components in [Phoenix Storybook](http://localhost:4013/storybook).
  Test light and dark modes, the high-contrast palette, compact spacing,
  narrow width, and keyboard interaction for controls. Record keyboard
  behavior in [keyboard contracts](../../reference/keyboard-contracts.md).
- Give each block a recipe: the *Blocks › Recipes* Storybook page shows the
  preview, the source, the host events, and the install lines. Document each
  `on_*` attribute with the values that the event sends.
