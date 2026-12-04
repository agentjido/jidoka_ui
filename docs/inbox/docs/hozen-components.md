# Hozen component inventory

Hozen's Review, Cases, Portfolio, Security, Activity, and Settings screens
supplied the shared patterns. The examples use sample records.

| Hozen surface | Jidoka UI components | Storybook |
| --- | --- | --- |
| App frame and route navigation | Shell, page header, links, route tabs, Evidence popover, inline disclosure, avatar | [Review console](http://localhost:4013/storybook/templates/review_console) |
| Case and repository collections | Record list, shared record title and metadata, filter bar, stream table, sort header, select-visible checkbox, bulk actions, pagination | [Cases workbench](http://localhost:4013/storybook/templates/cases_workbench) |
| Case detail, repository and security evidence | Split layout, evidence panel, source links, named facts, explicit status, code block, copy button | [Cases workbench](http://localhost:4013/storybook/templates/cases_workbench) and [Evidence content](http://localhost:4013/storybook/templates/evidence_content) |
| Action and batch previews | Review action bar, permission scope, confirmation dialog, disabled and pending actions | [Cases workbench](http://localhost:4013/storybook/templates/cases_workbench) |
| Runs and audit history | Run summary, stage progress, timeline, audit event, loading, error and retry | [Activity](http://localhost:4013/storybook/templates/activity) and [Cases workbench](http://localhost:4013/storybook/templates/cases_workbench) |
| Preferences and settings | Native fields and help text, field errors, validation summary, switch, segmented control, combobox, confirmation dialog | [Settings controls](http://localhost:4013/storybook/templates/settings_controls) and [Confirmation dialog](http://localhost:4013/storybook/components/review/confirmation_dialog) |
| Appearance | System, light, dark, seven palettes, default and compact density | [Appearance](http://localhost:4013/storybook/templates/appearance) |
| Supporting agent and evidence views | Agent identity, message, composer, citation, file input, attachments, chart with table fallback | [Evidence content](http://localhost:4013/storybook/templates/evidence_content) |
| Ash-backed tables and settings forms | Shared filters, sort headers, table, field groups, actions and result states | [Declarative table](http://localhost:4013/storybook/templates/declarative_table) and [Declarative form](http://localhost:4013/storybook/templates/declarative_form) |

## Hozen coverage review

| Surface | Next shared change |
| --- | --- |
| Review, single and batch approvals, Cases | Make the Case link the clearest route into each decision. Move the repository filter into a compact control on mobile when the options need search. Reuse the permission scope and evidence panel for repeated approval details. |
| Portfolio, repository detail, repository settings | Add a meter for measured health scores. Keep unknown and ignored scores as text. Reuse shared native number fields where the policy forms hand-build controls. |
| Security | Use the shared field for the read-only patch handoff. Reuse the evidence panel for source and coverage details when the same facts appear in multiple views. |
| Activity | Use the shared run summary and stage progress for the visual structure. Keep the action, source, and verification states in Hozen. |
| Settings | Reuse the native form fields and consolidate the switch treatment while keeping existing submitted values. Keep color mode and palette persistence compatible with existing browser preferences. |
| Onboarding, sign-in, public pages | Share clipboard feedback for the device code and other text already on the page. Keep server-validated prompt copying in Hozen. Use native HTML for public documentation and landmarks. |

## Integration boundary

1. Add the Git dependency and load the stylesheet and LiveView hooks. Use a
   theme scope for the first migrated area. Hozen can retain its existing
   styles and render the mode from its appearance preference.
2. Migrate a Cases list and evidence pane using the [Cases workbench source](../../../storybook/stories/templates/cases_workbench.story.exs).
   Keep existing route parameters, queries, stream IDs, and evidence links.
3. Keep the current approval and permission checks in Hozen. Pass the target,
   source, reported state, and action availability into the components.
4. For an Ash-backed screen, use the [Gervaz adapter](../../../storybook/lib/demo/gervaz.ex)
   and [table template](../../../storybook/lib/demo/release_table.ex) as examples
   for the Hozen resource. A generated layout uses the same public Jidoka UI
   components as a plain LiveView. The library has no Gervaz dependency.
5. Run the Hozen assets build and verify the migrated route, application
   navigation, appearance preferences, and keyboard interaction.

See the [design standards](design-standards.md) and [installation instructions](../../../README.md).
