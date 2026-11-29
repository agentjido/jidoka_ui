---
title: Northline advanced settings and operations screens
status: ready
last-reviewed: 2026-11-27
---

# Northline advanced settings and operations screens

Build the next set of Northline Equipment examples in
`spikes/application-demo`. Start with Settings. Add an Inference pane that uses
the Jidoka UI Inference Selector. Then add connected operations pages so the
same workspace provides realistic data for design review.

## Settings

Use a section navigation rail on desktop and wrapping section links on phones.
Keep the current section in the URL so direct links and browser history work.
Keep saved values in the current demo session when the user changes sections.
Use meaningful sample values and show a result after each save.

| Section | Content and behavior |
| --- | --- |
| Profile | Name, email, job title, locale, and time zone. Show the current identity and role. Save valid changes and keep the draft when validation fails. |
| Workspace | Name, operating region, and default time zone. Show plan, owner, and team size. |
| Notifications | Preference groups for orders, inventory, support, and agent runs. Show which alerts appear in the app or email. Save preferences locally. |
| Appearance | Keep color mode, palette, and density controls. Show their effect on a small sample before the user leaves Settings. |
| Access | Show the sample role, sign-in method, recent sessions, and a link to Team. Use representative session and permission data. |
| Inference | Show the saved and effective selections, source and model choice, reasoning effort where supported, and a run limits panel with input validation. |

### Inference behavior

Use `Jidoka.UI.Inference.selector/1` and validated source and model IDs.
Adapt the documented host recipe. Keep fixture sources, drafts, saved
preferences, and operation results in the demo. Use sample hosted, local, and
CLI sources. Include a source with a model list and an option that uses its
default model.

Support search, scan, test, save, and clear. Show busy, success, and recovery
states. A test applies to one draft and does not save it. Changing the source
clears incompatible choices and the previous test result. A failed scan keeps
the last good inventory. Clearing a saved selection returns to the workspace
default. Display the current effective selection on the run configuration
summary. The spike uses deterministic fixture results and reads no credentials.
[Inference integration guide](../guides/inference-selector.md) ·
[Inference Settings story](../../storybook/stories/templates/inference.story.exs)

## More application pages

Add these first examples to the same navigation shell.

| Page | Content and behavior |
| --- | --- |
| Runs | Summary counts and a searchable, filterable list of sample agent runs. Include queued, running, completed, and failed states, with links to details. |
| Run detail | Show status, effective model, timing, stages, logs, and artifacts for one run. Provide an empty or unavailable state where applicable. |
| Sources | Show a source inventory with type, availability, available models, and last check. Open source details and link back to the Inference pane to change the default. Use the same sample inventory as Settings. |

Use equipment-specific sample work. For example, a run can draft a reorder
report, review a support queue, or inspect fulfillment delays. Store a model
snapshot with each seeded run so changes to Settings keep past run records
accurate.

## Implementation order

1. Inspect the checkout and the current servers. Keep the existing pages and
   their LiveView actions working.
2. Add deep links and the Settings section shell. Move Profile and Appearance
   into it and verify their existing actions.
3. Add Workspace, Notifications, and Access. Verify saved values when the user
   changes sections and returns.
4. Connect the Inference Selector and the local source fixtures. Verify search,
   test, save, clear, and scan recovery before you use them on other pages.
5. Add Sources, Runs, and Run detail. Link the new pages with Settings and
   check direct routes and browser history.
6. Check the integrated result in the browser on desktop and at 390 px.
   Record which interactions and appearance modes passed.

## Change boundary

This work extends the demo with new examples. Keep it in the Northline spike.
The separate 20-round Impeccable review owns package-wide design repairs. Read
current diffs before edits and use separate modules and page styles for new
work. Coordinate any shared-file conflict. Record component gaps with the
app screen and the observed behavior so the review can act on them.

## Completion checks

- Each new Settings section and page has a direct link and a clear current
  navigation state. Keyboard users can reach every control.
- Profile, workspace, and notification changes survive navigation within the
  demo session. Invalid drafts show useful feedback.
- The Inference Selector validates a choice, tests without saving, saves, and
  clears to the default. Its failure states preserve the applicable draft or
  last good inventory.
- The run list opens a detail page. The sources page and selector agree on
  source data. Past runs retain their original model values.
- At 390 px, Settings navigation and actions fit the screen. Any wide table
  scrolls in its own region. Check desktop and phone in the browser and
  inspect both light and dark appearances.
- From the spike directory, run `mix format --check-formatted` and
  `mix compile --warnings-as-errors`. Update the spike README with the new
  routes and fixture limits.

[Current spike README](../../spikes/application-demo/README.md) ·
[Original application demo plan](2026-11-27-1455-application-demo-plan.md)
