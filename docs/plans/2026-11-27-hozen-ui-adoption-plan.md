---
title: Hozen maintenance and Inference UI
type: implementation-plan
date: 2026-11-27
last_reviewed: 2026-11-27
artifact_contract: kata-plan/v1
artifact_readiness: implementation-ready
domain: software
execution: code
product_contract_source: direct-request
---

# Hozen maintenance and Inference UI

## Goal Capsule

- Use the shared Inference Selector in Hozen.
- Show operators what an approval will do and what GitHub confirmed.
- Make hidden dependency columns easier to find on narrow screens.
- Apply and check local changes in Hozen and Jidoka UI. Use local test data for writes and inference.

## Product Contract

### Summary and actors

A Hozen maintainer can configure optional inference and review maintenance from current repository evidence.

### Problem Frame, Requirements, and Key Flows

| ID | Flow | Acceptance example |
| --- | --- | --- |
| R1 | Inference Settings | Scan, test, save, and clear. Keep source IDs and existing model defaults. Test sends the selected draft and leaves the saved choice in place. A test of the exact saved Codex choice can reach Codex after the local list changes. |
| R2 | Review one action | Show the exact source, required permission, and expected effect. Keep the existing confirmation route and current-revision check. A result check identifies the prior action and its purpose. |
| R3 | Verify a Case outcome | Show the recorded result, available source coordinates, and the recording time. Link to source evidence and the exact Activity record when available. Keep raw proof available. |
| R4 | Read package dependencies | At narrow widths, show a scroll instruction only when columns extend past the scroll area. Keep the current Cases layout. |

### Success Criteria and Scope Boundaries

The local UI meets R1 through R4 with mock services or stored evidence. Hozen owns discovery, credentials, persistence, permission checks, and action execution. GitHub writes, live inference, commits, and releases are outside the execution scope.

### Key Decisions, Rejected Alternatives, and Dependencies

Use the current local Jidoka UI dependency and add compatible selector options. Retain Hozen's existing storage and action interfaces. Keep the dedicated approval page and grouped Cases views. Hozen depends on the shared selector change before it can compile.

### Outstanding Questions and Sources

No product decision blocks local work. The [Jidoka UI roadmap](jidoka-ui-roadmap.csv) covers the selector and narrow table decisions. The [selector guide](../guides/inference-selector.md) describes the existing host contract.

## Planning Contract

### Product Contract Preservation

An untested source can be selectable if Hozen permits it. A missing credential, unavailable source, or unsupported CLI cannot be selected. A queued action and a verified result remain different. No database migration is required.

### Current and Target System

Hozen has a local Inference form, a separate review page, raw Outcome proof, and a shared table for package dependencies. After this work, Hozen supplies normalized metadata to the shared selector and presents the review and proof with shared UI components.

### Key Technical Decisions and Change Surface

- KTD1. Add selector options for embedding and source descriptions. Preserve the native troubleshooting state on LiveView updates. Hozen adapts its existing scan inventory and validates Test and Save in the host. Applies to R1.
- KTD2. Use the existing approval and evidence components. Use Hozen's recorded action scope and proof. Keep links tied to available source coordinates. Applies to R2 and R3.
- KTD3. Give populated dependency tables enough width for readable headings. Measure the shared table's actual scroll region in Hozen. Keep the hint outside the table and associate it with that region. Applies to R4.

### Implementation Units

- U1, R1. Extend the selector in Jidoka UI. Check default behavior, embedding, status, and LiveView updates.
- U2, R1. Connect Hozen Inference Settings to U1. Check scan outcomes, model defaults, and saved Codex values with test data.
- U3, R2 and R3. Show approval scope and readable evidence. Check stale approvals and the link from proof to Activity.
- U4, R4. Measure overflow and show the hint. Check 320 and 390 px and a wide screen.
- U5, R1 through R4. Run both local check sets and the isolated browser checks.

### Work Graph

Start with U1. U2 follows U1. U3 and U4 have no code dependency on U1. U5 follows the implementation units.

### Verification Contract

| Gate | Evidence |
| --- | --- |
| Jidoka UI | Run `mix test` and the formatter check. Verify disclosure persistence in the browser. |
| Hozen | Run the focused LiveView checks and `mix precommit` with a separate SQLite test partition. |
| Browser | Use local fixtures for settings, review, recorded outcomes, and narrow dependency tables. Check keyboard access to the scroll region. |
| Working tree | Check the scoped changes and confirm that the two applications use the same selector contract. |

### Rollout and Recovery

Verify the shared package first and then verify the local Hozen consumer. The change uses additive component options and requires no data conversion.

### Risks, Assumptions, and Open Planning Decisions

Hozen's saved Codex selection can outlive the discovered model list. Hozen's own permission and validation checks still control every submitted action. The UI can show a source link only when it has the required coordinates.

### Definition of Done

Each requirement has direct evidence or a named verification limit. Both local check sets run against the final code. No live provider or GitHub changes occur.

### Planning Sources

The Hozen Inference, approval, Case, and repository LiveViews. The shared selector, Review, and Table component contracts.

## Adapter Results

Markdown is canonical. No derived output is required.
