---
title: Do and do not
status: current
last-reviewed: 2026-12-21
evidence: lib/jidoka_ui/catalog.ex, docs/reference/component-index.json
---

# Do and do not

This page gives one "do" and one "do not" for each public component module.
The [component index](component-index.json) lists the functions of each
module. The [content guidelines](content-guidelines.md) give the words to use.

| Module | Do | Do not |
| --- | --- | --- |
| `Activity` | Show one timeline for one run or record. Say which order you use. | Do not mix events from unrelated runs in one timeline. |
| `Agent` | Show the agent's state in text with `Agent.presence`. Name the owner on `Agent.card`. | Do not show an agent avatar as the only sign of which agent acts. |
| `Auth` | Keep one primary action on each sign-in screen. | Do not clear the email field after a failed sign-in. |
| `Badge` | Use `Badge.counter` with a `label` that names what it counts. | Do not use a solid badge for more than one item in an area. |
| `Billing` | Show the price, the period, and the limit together. | Do not show a plan change without its effect on the current period. |
| `Button` | Use one primary button in an area. Use `icon_button` with a label for icon-only actions. | Do not put two primary buttons next to each other. |
| `Chart` | Give each chart a title and a table or text with the same numbers. Use `series` colors in a fixed order. | Do not use color as the only way to tell series apart. |
| `Chat` | Keep the composer in view and say who speaks in each message. | Do not stream text into a live region word by word. |
| `Collection` | Give each bulk action bar a count of selected items. | Do not offer drag as the only way to reorder. `reorder_list` keeps Move up and Move down. |
| `Command` | Put recent items first and show each shortcut with `keys`. | Do not put destructive commands in the palette without a confirm step. |
| `Content` | Use `code_view` with `diff` to show agent changes. It marks added and removed lines in text. | Do not show a diff with color only. |
| `Controls` | Use `validation_summary focus` after a failed submit. Link each error to its field. | Do not show the summary before the user submits. |
| `Data` | Use `metric_group` for 2 to 5 numbers that belong together. | Do not show a metric without its unit or period. |
| `DatePicker` | Show the time zone when the time matters. | Do not accept a date that the host cannot store. |
| `Directory` | Give each entry a name, a type, and its state. | Do not use an icon as the only type cue. |
| `Discussion` | Show who wrote each comment and when. | Do not hide resolved threads without a count of them. |
| `Evidence` | Give each source an `index` that citations can link to. State freshness in text. | Do not show a fact without its source when one exists. |
| `Feedback` | Use `skeleton` with `delay` for loads that are often fast. Use the assertive toast region only for errors that block work. | Do not stack more than `limit` toasts. Do not put the only copy of an error in a toast. |
| `Field` | Mark optional fields with `optional`. Use `counter` with `maxlength`. | Do not mark required fields with only an asterisk. |
| `FlowBuilder` | Use a unique board ID. Check each edit in the host. | Do not run a draft or trust client input. |
| `Files` | Mark agent changes with `change`, so the text says what the agent did. | Do not load a large folder up front. Use `has_children` and `on_load_children`. |
| `Icon` | Give an icon a `label` when it is the only content of a control. | Do not use an icon without a label for a state. |
| `Inference` | Show which source and model answer, and what happens if it fails. | Do not hide a fallback to a different model. |
| `Layout` | Use `container` for blocks that must fit narrow panels. | Do not use viewport media queries for a block that sits in a side panel. |
| `Marketing` | Keep one call to action in each section. | Do not use marketing blocks inside the work plane. |
| `Navigation` | Use `tabs` with `lazy` for panels that are expensive to render. Give counters a `count_label`. | Do not use tabs for steps in a sequence. Use a step list. |
| `Operations` | State what happens at a limit with `effect`. Warn before the stop. | Do not show cost without its currency and period. |
| `Overlay` | Use `sheet` for an inspector next to a list. Use `confirm_dialog` for destructive actions on named targets. | Do not use type-to-confirm for actions that the user can undo. |
| `Oversight` | Name the agent, the action, the target, and the effect in each approval. Disable Allow when the request is stale. | Do not offer Always allow for a destructive action. |
| `RecordDetail` | Put the record's name and state at the top. | Do not hide the edit history. |
| `RecordEditor` | Save with one clear action and say what changed. | Do not save on blur without a visible status. |
| `Review` | Show the change and its evidence side by side. | Do not ask for approval without the exact change. |
| `Run` | Collapse tool calls by default. Keep the plan, the current step, and plan changes in view. | Do not show raw arguments without the tool name. |
| `Sources` | Show where each source comes from and when it was read. | Do not list sources that the answer did not use. |
| `Table` | Mark numeric cells with the number type. Use `row_menu` for row actions and name the row in `label`. | Do not hide columns without a `column_menu` to show them again. |
| `Theme` | Set the palette on the root. Test each palette in light and dark. | Do not override token values in a host stylesheet. |
| `Upload` | Show each file's progress and a cancel control. | Do not start an upload that the host will reject. Check type and size first. |
| `Workspace` | Ask for approval before a risky shell command, and say why it is risky. Give each screenshot a text alternative. | Do not run a command that the person denied. |
