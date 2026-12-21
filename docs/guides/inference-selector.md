---
title: Connect the Inference Selector to a Phoenix app
status: current
last-reviewed: 2026-12-12
---

# Connect the Inference Selector to a Phoenix app

Use `Jidoka.UI.Inference.selector/1` for a saved inference setting that can
select a hosted API, local server, or agent CLI. The Settings story runs the
full flow with sample data. Its Source tab has the host code. The standalone
Block story shows the same fields and their recovery states.
[Settings story](../../storybook/stories/templates/inference.story.exs) · [LiveComponent recipe](../../storybook/lib/demo/inference_picker.ex) · [Block story](../../storybook/stories/blocks/application/inference_selector.story.exs)

## Local candidate

Set `summarize_match={true}` to combine a saved choice with its matching
effective choice. The default keeps the existing two rows. A fallback or
a warning keeps the rows separate. Give each embedded picker an accessible
name and use one page heading. During a scan the button keeps focus and
has no click event. The host must also reject a repeated scan while busy.

See the [picker tests](../../test/components/inference_component_test.exs) and
[host trial results](../plans/2026-12-12-implementation.md).

## Connect the form

1. Load the sources for the current actor and settings scope. Pass normalized
   source and model IDs to the selector. Use `Inference.form_params/2` to
   start a draft from the saved setting.
2. Give the selector a unique `id`. Give its Phoenix form a unique `:as`
   value and `:id`. Set `target={@myself}` if a LiveComponent handles events.
   The Settings story has a **Show second picker** button to check this.
3. Pass the persisted choice as `saved`. Keep it when a scan removes its
   source, model, or reasoning effort. Pass the current authorized runtime
   choice as `effective` if the app can resolve it. It can describe an
   inherited default after Clear. Add `source_label` to preserve a readable
   label and `model_mode: :listed` if a source with custom IDs supplied the
   saved model from its catalog.
4. Set `show_heading={false}` when the settings page has its own heading.
   Set `inventory_loaded={false}` until the first scan succeeds. Set an
   optional `:engine_label` or `:test_notice` on a source for a different
   transport label or a notice next to Test.
5. Set `on_scan={nil}` to omit discovery. Use `test_disabled={true}` to
   prevent a test and `save_disabled={true}` to prevent a save. Check each
   permission again in the host event handler.

The Hozen Settings form uses the `inference` name and these events. Keep its
existing scope checks and model defaults when you connect the selector.
`Inference.selection/2` returns the source ID, model ID, and reasoning effort
on success. A `nil` model or effort uses the source default when applicable.

| Event | Host action |
| --- | --- |
| `scan-sources` | Check access before discovery. Replace the inventory only after success. Assign `scan_error` on failure and keep the last inventory. |
| `change-inference-source` | Read the named form. Clear dependent fields after a source or model change. Clear prior test feedback. |
| `submit-inference` | Read the named form and the top-level `intent`. Check actor access and validate with `Inference.selection/2` against the current authorized inventory. Dispatch only `test` or `save`. |
| `clear-inference` | Check that the actor can update this setting. Clear storage, then reset the draft and load the effective choice. |

Keep provider credentials, execution, and settings storage in the app. For
Save or Clear, check access when you write and update `saved` after success.
On failure, publish an `error` message and retain both the saved choice and
the draft. Supply `busy` while an operation is in progress.

## Match a test result to its draft

1. When Test starts, keep its request ID, validated selection, and draft
   revision. Set `busy` to `:test` and clear the prior result.
2. If the app allows draft changes during a test, pass `editable_while_testing`.
   Increment the draft revision when the user changes a value. Invalidate
   earlier tests when the source inventory changes.
3. On completion, check the request ID, revision, and selection before you
   show `test_result`. Release busy state for the current request even if its
   result is stale. Keep the saved selection during Test.

The recipe uses fixture data and per-picker LiveComponent state. Connect
your app's authorized scan, test, and storage operations to the same events.
[Selector contract](../../lib/jidoka_ui/inference.ex) · [Catalog guide](storybook-catalog.md#blocks)
