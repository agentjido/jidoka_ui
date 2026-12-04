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
- Use `standard`, `ocean`, `forest`, `amethyst`, `ember`, `rosewood`, or `plum` for the
  palette. Standard uses charcoal surfaces in dark mode and a blue accent.
  The other palettes change the neutral hue, accent color, and focus color.
- Use `default` or `compact` for density. Compact reduces padding and the
  height of controls and table rows.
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

Use text with a status color. Keep stale, unknown, and incomplete evidence
distinct. Show the source and target for reviews. Explain a disabled action
in visible text when the user needs to know how to make it available.

Agent, artifact, thread, and evidence use the object color tokens
`--jidoka-object-agent`, `--jidoka-object-artifact`, `--jidoka-object-thread`,
and `--jidoka-object-evidence`. Apply them to specific cues such as agent
avatars and source links. Keep those colors independent of success, warning,
and failure.

## Component behavior

- Use native controls for forms, navigation, and disclosure. Use Chelekom
  headless controls when they supply the necessary markup or interaction.
  Both `UI.Field.input` and `UI.Controls.combobox` connect help and error
  text to the control that receives focus.
- Keep filters, pagination, stream IDs, selection scope, and authorization
  in the host LiveView or Gervaz resource. Give a select-visible control a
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
  Test light and dark modes, compact spacing, narrow width, and keyboard
  interaction for controls.
