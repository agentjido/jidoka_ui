---
title: Design systems for inspiration
status: current
last-reviewed: 2026-12-05
---

# Design systems for inspiration

Use this reference to compare Jidoka UI with open-source design systems that
solve similar problems: dense workbench screens, headless parts with a token
skin, color mode with palettes and density, and interfaces for agent work.
Each entry names what to study, not a dependency to adopt. The links were not
rechecked on the review date. Confirm a project's current state and license
before you copy a pattern.

For component and block catalogs, see the
[external component and block catalogs](external-ui-catalogs.md).

## Headless parts with a token skin

| System | Study |
| --- | --- |
| [shadcn/ui](https://ui.shadcn.com) | Semantic tokens such as `--background` and `--muted`, the theme generator, and the blocks registry. Compare the registry with the Jidoka UI Blocks tier. |
| [Base UI](https://base-ui.com) | Part names, `data-*` state attributes, focus handling, and keyboard behavior. Chelekom headless components follow similar conventions. |
| [React Aria and React Spectrum](https://react-spectrum.adobe.com/react-aria/) | Accessibility behavior for combobox, table, date picker, and drag-and-drop reorder. Use it to write a keyboard contract for each component. |
| [Ark UI](https://ark-ui.com) and [Park UI](https://park-ui.com) | State machines from Zag.js with a styled layer on top. Park UI layers tokens much like Jidoka UI's mode, palette, and density. |

## Dense product interfaces

| System | Study |
| --- | --- |
| [Primer](https://primer.style) | Tight radii, role tokens such as `fgColor.muted` and `bgColor.inset`, and a mode-by-theme matrix with high-contrast and color-blind themes. Compare Blankslate, Timeline, and ActionList with EmptyState, Timeline, and RecordList. |
| [Atlassian Design System](https://atlassian.design) | Elevation and surface tokens (`surface`, `surface.sunken`, `surface.overlay`) that match canvas, work plane, well, and floating. Its content-design guidance is also strong. |
| [Carbon](https://carbondesignsystem.com) | Density and type scale for enterprise data, the data table, status indicators that pair shape with color, and AI labeling patterns. |
| [Blueprint](https://blueprintjs.com) | Desktop-density components for analysis tools: trees, tables, the omnibar command palette, and dark mode as a first-class mode. |
| [Fluent 2](https://fluent2.microsoft.design) | Density tokens and patterns for copilots and AI interactions. |

## Agent and AI interface patterns

| Source | Study |
| --- | --- |
| [assistant-ui](https://www.assistant-ui.com) | Open-source chat primitives: messages, tool calls, branches, and attachments. Compare them with the Chat composer, Receipt, and Citation components. |
| [Vercel AI Elements](https://ai-sdk.dev/elements) | Components for reasoning, sources, tool calls, and prompt input. |
| [Carbon for AI](https://carbondesignsystem.com/guidelines/carbon-for-ai/) | How to label AI-generated content and show its provenance. |
| [Shape of AI](https://www.shapeof.ai) | A pattern catalog, not a codebase, for confidence, provenance, approvals, and user control of agent work. |

## Phoenix and HEEx libraries

| Library | Study |
| --- | --- |
| [SaladUI](https://github.com/bluzky/salad_ui) | A shadcn port to Phoenix LiveView. See how it handles hooks and LiveView JS commands. |
| [Fluxon UI](https://fluxonui.com) | Component API shapes and slot design for HEEx. |
| [PrimerLive](https://github.com/mveytsman/primer_live) | Primer for Phoenix LiveView. It shows how a token-heavy system maps to HEEx components. |
| [Phoenix core components](https://hexdocs.pm/phoenix/components.html) | The default generator conventions that host applications start from. |

## Candidate improvements

- Add a high-contrast palette and a color-blind-safe status pair (Primer).
- Write elevation rules for each surface, including when a surface uses a
  shadow (Atlassian).
- Document a keyboard contract for each interactive component (React Aria).
- Define how to label agent-generated content and show its provenance
  (Carbon for AI, Shape of AI).
- Package Storybook blocks as copyable recipes with HEEx and host events
  (shadcn/ui).
