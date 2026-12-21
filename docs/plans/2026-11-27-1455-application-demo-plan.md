---
title: Build the Northline admin demo
type: implementation-plan
date: 2026-11-27
last_reviewed: 2026-11-27
artifact_contract: kata-plan/v1
artifact_readiness: implementation-ready
domain: software
execution: code
product_contract_source: direct-request
---

# Build the Northline admin demo

## Goal Capsule

Build a connected application that the Jidoka UI owner can open and use for
design review. Use the existing Phoenix spike and local sample data. Authority
covers local source changes, a loopback server, and browser checks. The
implementer can proceed through the final check in this chat.

## Product Contract

### Summary

Use Flowbite's admin demo to identify the screens and interactions that make a
design system useful at application scale. Show those patterns with an original
equipment operations app.

### Problem Frame

Storybook shows components and separate examples. The spike must also show how
navigation, data, and interaction states work together across a real app shell.

### Actors

The Jidoka UI owner reviews and iterates on the design. A sample operations
manager checks activity and manages records in the demo.

### Requirements

- **R1** Record each Flowbite demo page and its main contents.
- **R2** Build the runnable app at `jidoka_ui/examples/northline`.
- **R3** Connect Overview, Analytics, Products, Orders, Team, Support, Activity,
  Billing, Settings, System status, and a sample Sign in screen.
- **R4** Make the main admin actions work with sample data. Include date-range
  changes, record search and filters, detail views, product creation and editing,
  bulk archiving, ticket replies, and preference changes.
- **R5** Check the running app in the browser at desktop and narrow widths.

### Key Flows

Start at Overview. Follow the sales trend to Analytics, inventory to Products,
and recent orders to Orders. Use Team and Support to inspect records. Use
Settings to change appearance and Activity to see changes made in the demo.

### Acceptance Examples

A smaller reporting period changes the chart. A product can be added, found,
edited, and archived. Selecting an order opens its details. A reply appears in
the ticket, and the action appears in Activity. The menu reaches the same
pages at narrow widths.

### Success Criteria

A single start command opens the demo. Each navigation link reaches a coherent
screen. The main workflows return a visible result, and tables scroll inside
their own region when the screen is narrow.

### Scope Boundaries

The research inventory covers all 62 reference pages. The app covers the
shared admin workflows above. Specialized banking, media, calendar, and call
examples remain in the inventory. Data, account access, and payment information
are simulated locally.

### Key Decisions

Use an equipment operations workspace called Northline, with original layouts,
sample records, and text. Use Jidoka UI controls and tokens.

### Rejected Alternatives

A gallery of unrelated screens would give no evidence for navigation,
selection, or state shared across screens.

### Dependencies

Use the Phoenix, LiveView, and Jidoka UI dependencies from the local spike
template. The app has no external service dependency.

### Outstanding Questions

None identified for the local spike.

### Sources

[Flowbite page inventory](../reference/flowbite-application-demo.md)

## Planning Contract

### Product Contract Preservation

Product Contract unchanged.

### Current System

[The Phoenix example](../../examples/phoenix/README.md) demonstrates a single
stateful page. The [catalog guide](../guides/storybook-catalog.md) documents
reusable charts, tables, forms, navigation, alerts, and example layouts.

### Target System

A separate Phoenix endpoint serves a shared LiveView across direct routes.
Live patches switch pages and retain demo edits within the browser connection.
Full reloads seed the original data. Product archive is reversible in the
workspace through the record editor.

### Key Technical Decisions

- **KTD1** Use the Phoenix template and a relative local dependency. This lets
  changes to Jidoka UI flow into the demo. Governs R2 and U1.
- **KTD2** Keep sample state in LiveView. Share appearance, fixture records,
  and activity across routes without adding storage or external effects.
  Governs R3–R4 and U2–U3.
- **KTD3** Use the package's charts, forms, buttons, navigation, panels, and
  feedback. Add CSS for the app shell, density, and responsive composition.
  Governs R2–R5 and U1–U4.

### System Boundaries and Change Surface

The new application owns all routes and events. The package exposes its
existing components to this new consumer. The app binds to loopback on port
4015 by default. Only simulated values enter the LiveView event handlers.

### Implementation Units

#### U1. Start the app and show Overview

Depends on R1 evidence. Create the app from the local template and wire the
route shell, initial metrics, chart, and order previews. Check that the app
starts and Overview renders. Advances R2–R3.

#### U2. Connect reports and collections

Depends on U1. Add Analytics and the Products, Orders, Team, and Support
workbenches. Put filters, sorting, pagination, and detail actions on the
normal page paths. Check search, an empty result, a detail, and a write.
Advances R3–R4.

#### U3. Connect account and operational pages

Depends on U2. Add Activity, Billing, Settings, System status, and sample
Sign in. Check that preferences apply across routes and sample operations
appear in Activity. Advances R3–R4.

#### U4. Verify the integrated app

Depends on U3. Compile with warnings as errors. Visit every route and drive
the main flows in the browser. Check the layout at desktop and phone widths.
Advances R5 and verifies R1–R4.

### Work Graph

U1 → U2 → U3 → U4. The completed page inventory supplies the input to U1.

### Verification Contract

| Requirement | Evidence |
| --- | --- |
| R1 | Compare the inventory entries with the root and the 61 sidebar routes. |
| R2 | Run the documented startup command from the spike and load Overview. |
| R3 | Visit each route and check the page heading. |
| R4 | Drive report range, search, create, edit, archive, detail, ticket reply, and settings in the browser. |
| R5 | Check focus, menu access, local table scrolling, and page width at desktop and phone sizes. |

From the spike directory, run `mix format --check-formatted` and
`mix compile --warnings-as-errors` before the browser check.

### Rollout and Recovery

Run the demo locally. Stop the server to release the port. Reload the page to
reset the sample records.

### Risks and Assumptions

Each browser connection uses its own fixture state. The sample sign-in and
billing screens show presentation and form behavior. They use no live accounts
or payment service.

### Open Planning Decisions

None for this spike.

### Definition of Done

The inventory and plan resolve locally. The demo starts from its README,
passes its compile and format checks, and supports the checked workflows in
the browser at both widths.

### Planning Sources

[Spike template](../../examples/phoenix/README.md) ·
[Storybook catalog guide](../guides/storybook-catalog.md) ·
[Flowbite page inventory](../reference/flowbite-application-demo.md)

## Adapter Results

- Markdown is canonical in this file.
- HTML and Beadwork were outside the requested format.
