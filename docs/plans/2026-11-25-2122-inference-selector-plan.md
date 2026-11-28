---
title: Inference source selector
type: implementation-plan
date: 2026-11-25
last_reviewed: 2026-11-25
artifact_contract: kata-plan/v1
artifact_readiness: implementation-ready
domain: software
execution: code
product_contract_source: direct-request
---

# Inference source selector

## Goal Capsule

- Build a reusable selector for a single optional inference source.
- Use Phoenix components and an interactive Storybook example with mock data.
- Limit changes to `jidoka_ui`. Use mock discovery, requests, and storage.
- Finish when the interaction checks and package checks pass.
- The library implementer owns the component and its example.

## Product Contract

### Summary

An app user can find, configure, test, save, and clear an inference source.
The selector supports model requests with ReqLLM and agent runs with Jido Harness.

### Problem Frame

A provider list alone cannot show which sources are usable, which model options
apply, or what the app currently uses. The user needs to see the effect of a
draft change before saving it.

### Actors

An app user configures their inference source. An app developer connects the
selector to the app's discovery, test, and settings functions.

### Requirements

- R1. Group selectable sources by hosted API, local model server, or agent CLI.
  Show unavailable sources and their setup details on demand.
- R2. Show model and reasoning fields from the selected source's capabilities.
  Support listed models, a custom model ID, and a source default where available.
- R3. Keep the draft and saved selection visible. Test a valid draft and show
  its result. Save a valid changed draft. Let the user clear an optional setting.
- R4. Show scan progress, an empty inventory, and a recoverable scan error.
  Preserve the saved setting when its source becomes unavailable.
- R5. Provide a reusable component and a Storybook example that runs these flows
  with mock results.

### Key Flows

| Event | Result |
| --- | --- |
| Scan starts | Clear the prior test result and lock source controls while the scan runs. |
| Scan succeeds | Replace the inventory. Show the eligible count or empty state. Retain the saved setting. |
| Scan fails | Keep the last inventory and current selection. Show a retry message. |
| Source changes | Clear the draft model, custom model ID, reasoning effort, and prior test result. |
| Model changes | Clear dependent fields and the prior test result. Show applicable effort options. |
| Test starts | Check the draft against the current inventory. Lock the source controls until the result arrives. |
| Test ends | Show success or failure for that draft. The saved setting remains in effect. |
| Save | Check the draft and apply it. Disable Save while the draft matches the saved setting. |
| Clear | Remove the saved setting and reset the draft. |
| Open setup | Show unavailable sources, their reasons, and any app-specific setup text. |

### Acceptance Examples

- Choose a hosted model with a reasoning option and test it while a local model
  remains saved. The successful test leaves the local setting in effect.
- Switch to a local server. The previous model and effort are gone. Choose a
  local model and save it.
- Choose an agent CLI with unknown readiness and run a test that fails.
  Choose another CLI, enter a custom model ID, and save it.
- Scan with a saved source and receive an empty result. The saved source remains
  visible with an unavailable message. A failed retry gives a separate error.
  Scan again to restore the inventory, then clear the setting.
- Submit a model or effort value that the current source does not support.
  The selector contract rejects the value.

### Success Criteria

The user can complete each flow in the mock preview. Automated checks cover
the component's rendering and selection validation.

### Scope Boundaries

This change adds local library and Storybook code. Apps own provider credentials,
runtime policy, discovery, test requests, and durable storage. This example uses
Storybook session state and fixture data.

### Key Decisions

Use one source with one draft. Let the user save a valid draft before a test.
Keep source setup in a disclosure. Use native form controls and the existing
Jidoka UI theme.

### Rejected Alternatives

A single mixed list would conceal the difference between a model API and an
agent CLI. A mandatory test would couple saving to a live provider request.

### Dependencies

Phoenix form and LiveView APIs, Jidoka UI components, and the existing
Storybook app. The library needs no new runtime dependency.

### Outstanding Questions

Each app decides which integrations to enable and what a successful test
means for its workload. These decisions are outside this implementation.

### Sources

- User request and attached Hozen settings screenshot.
- [ReqLLM host integration](https://github.com/agentjido/req_llm/blob/main/guides/host-integration.md)
- [Jido Harness](https://github.com/agentjido/jido_harness)

## Planning Contract

### Product Contract Preservation

The component uses the selection, scan, test, save, and setup pattern from the
reference. It adds separate draft and saved states for safe experimentation.

### Current System

The library provides a page header, panel, fields, buttons, alerts, and a
disclosure. Storybook has an interactive template gallery. Hozen and Jidoka
have app-specific inference discovery and settings.

### Target System

The host supplies normalized source maps and a Phoenix form. The component
renders fields from the current source and validates the draft. The mock host
handles events, async results, and the saved value.

| Source | Host discovery data | Host test action |
| --- | --- | --- |
| Hosted API | Configured provider, selectable model IDs, and supported efforts. | Resolve the model with `ReqLLM.model/1` and run a short request. |
| Local model server | Server status and the models that it serves. | Run a ReqLLM request against the app's configured server. |
| Agent CLI | `Jido.Harness.providers/0` and provider status. Show unknown readiness as `unverified`. Supply model and effort choices from the adapter and app config. | Run a short Harness request with the app's selected adapter and run options. |

The [Storybook recipe](../../storybook/stories/templates/inference.story.exs)
shows how to connect the [composite component](../../lib/jidoka_ui/inference.ex)
to LiveView. Use the saved value to initialize the draft with `form_params/2`.
Handle scan and clear as separate events. Route the form's `intent` to Save or
Test after `selection/2` checks the posted values against the current inventory.

### Key Technical Decisions

- KTD1. Use host-supplied source maps with capability and readiness fields.
  ReqLLM and Harness use different runtime contracts. This supports R1, R2, and R5.
- KTD2. Use one form and named submit buttons for Save and Test. Each action
  validates the current draft. Busy operations lock the source controls. This
  supports R3 and R4.
- KTD3. Use fixtures for scan and test, including failed and empty outcomes.
  This gives repeatable checks without provider calls. This supports R4 and R5.

### System Boundaries and Change Surface

| Surface | Planned change | Compatibility |
| --- | --- | --- |
| `Jidoka.UI.Inference` | Add the selector, draft validation, and saved value to form conversion. | Additive public API. |
| `priv/static/jidoka_ui.css` | Style the selector with existing theme tokens. | Rules target selector classes. |
| Storybook | Add fixture data, interactive template, and component examples. | Local demo only. |
| ExUnit and README | Check the public contract and link the examples. | No consumer changes. |

### Implementation Units

#### U1. Reusable selector

- Outcome. Render the available sources, conditional fields, and saved state.
- Requirements. R1, R2, R3, R4, R5.
- Dependencies. None.
- Surfaces. `Jidoka.UI.Inference`, shared CSS, focused ExUnit tests.
- Direction. Keep the source catalog with the host. Validate draft IDs and
  allowed options. Render setup and async feedback from host state.
- Scenarios. Grouping, unavailable sources, required choices, custom values,
  invalid effort, saved state, busy controls, and action payloads.
- Verification. Compile the library and run focused ExUnit tests.
- Completion. The component renders and validates the fixture sources.

#### U2. Mock interaction preview

- Outcome. Run complete discovery, editing, testing, save, and clear flows.
- Requirements. R1–R5.
- Dependencies. U1 provides the selector and its form contract.
- Surfaces. Storybook template, component example, fixtures, and README.
- Direction. Use async fixture results. Keep one pending operation at a time.
  Discard test feedback when the draft changes or a scan starts.
- Scenarios. The acceptance examples, retry after failure, disclosure, and
  narrow viewport.
- Verification. Open the template and exercise each mock path.
- Completion. The preview and fixture states work through the visible controls.

### Work Graph

U1 is the first unit. U2 depends on U1 and supplies the final integration check.

### Verification Contract

| Gate | Covers | Evidence |
| --- | --- | --- |
| Component and validation tests | R1–R4 | ExUnit against fixture data. |
| Storybook compile and render | R5 | Open the component and template. |
| Mock interaction check | R1–R5 | Observe field changes, pending states, success, failure, and recovery. |
| Narrow viewport | R5 | Check that all actions fit and stay accessible at 390 px. |

Run in `jidoka_ui`.

```sh
mix format --check-formatted
mix compile --warnings-as-errors
mix test
```

Run the format and compile commands again in `storybook`. Start Storybook
and open `/storybook/templates/inference` for the interaction checks.

### Rollout and Recovery

This is an additive library change. An app can adopt the selector when it can
supply the form and handle its events. There is no migration or release step.

### Risks and Assumptions

Discovery can become stale. The host validates the current selection on each
action. Harness readiness can be unknown, and a mock test gives no evidence
about live provider access.

### Open Planning Decisions

No open implementation decisions block U1 or U2.

### Definition of Done

The selector works from the gallery, all mock acceptance checks pass, and the
package and Storybook checks pass.

### Planning Sources

- [Jidoka UI README](../../README.md) and existing form and layout components.
- [Hozen components](../inbox/docs/hozen-components.md) and local Hozen inference settings.
- ReqLLM and Jido Harness source and guides.

## Adapter Results

- Markdown plan saved in this file.
- HTML and Beadwork were outside the requested output.
