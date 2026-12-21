# Northline application demo

Northline is a Phoenix LiveView admin workspace for a sample equipment
company. It uses the local Jidoka UI package and the same theme, charts,
tables, buttons, navigation, and fields as the Storybook. Follow the
[Flowbite page inventory](../../docs/reference/flowbite-application-demo.md),
[application demo plan](../../docs/plans/2026-11-27-1455-application-demo-plan.md),
and [advanced screens plan](../../docs/plans/2026-11-27-northline-advanced-screens-plan.md)
for the reference and scope.

## Start the demo

Use Elixir 1.20 and OTP 29. Run these commands from this directory.

```sh
mix deps.get --check-locked
mix phx.server
```

Open [Northline Overview](http://localhost:4015/). Set `PORT` to use another
port. The server listens on loopback.

## Try the workspace

- Change the period on Overview or Analytics to compare the sample sales.
- In Products, add a product, find it, edit it, and archive it. Use the
  Archived filter and open its details to restore it.
- Open order NL-2048 to see its line items and split shipment. Follow the
  link to ticket TK-081 to change its assignment or status and save a reply.
  Open Activity to see the saved changes.
- In Chat, open an unread staff conversation and send a message. Open its
  order or ticket link, then return to Chat to see the reply in the thread.
- In AI Chat, ask about a shipment, low stock, or the support queue.
  Follow the reply to its run record. Choose Codex CLI to see the sample
  failure, then change the model and retry.
- In Calendar, pick a day, open a linked order or run, and schedule work for
  a team member. The form checks for a task at the same time. Open Work
  board to see the new task, filter by assignee, and change task status.
- In Invoices, create a customer invoice draft from an order. Open INV-1042
  to see the linked order and support ticket. Billing shows the workspace
  subscription and its invoices.
- In Integrations, check the sample carrier connection, reconnect it, and
  check it again. In Settings > Access, add or disable a sample API key.
- Review service history in System status. Open the maintenance notice or
  either sample error screen from the same page.
- In Settings, save a profile, workspace, or notification change and visit
  another section. Open Appearance to preview mode, palette, and density.
- Use Inference to search the source list, choose a model, and test the draft.
  Save the selection to apply it. Clear the selection to use the workspace
  default. Use Demo controls to check scan and save recovery.
- Open a run to see its stages, logs, and artifacts. Use the run list to search
  by name, ID, or model, and to filter by status.
- In Files, search for a report by name or run ID. Open the preview and
  follow the link back to the run that produced it.
- Open Sources to see which models each source provides and when the scan
  checked it. Open a source to see its model IDs and reasoning options.
- The arrow next to the workspace owner opens the sample Sign in and
  account recovery previews. In Team, open Noah Wells's details to accept
  the sample invitation and update his status.

## Direct routes

| Route | Screen |
| --- | --- |
| `/orders/NL-2048` | Cedar Trail order details and shipment history |
| `/support/TK-081` | Linked ticket conversation and assignment controls |
| `/chat` | Staff conversation list |
| `/chat/fulfillment-desk` | Sample staff conversation |
| `/ai-chat` | Sample agent conversation and model selection |
| `/calendar` | Operations month view and the sample day's work |
| `/calendar?date=2026-12-01` | Scheduled work for a specific date |
| `/work-board` | Operations tasks grouped by status |
| `/invoices` | Customer invoices and status filter |
| `/invoices/INV-1042` | Field Notes Supply invoice and related support ticket |
| `/invoices/new?order=NL-2048` | Start a draft for the Cedar Trail order |
| `/integrations` | Warehouse, carrier, and support connections |
| `/integrations/carrier` | Sample expired connection and recovery |
| `/sign-in` | Sample sign-in and link preview |
| `/recover-account` | Sample account recovery |
| `/invitations/noah` | Accept Noah Wells's sample invitation |
| `/settings` or `/settings/profile` | Profile |
| `/settings/workspace` | Workspace |
| `/settings/notifications` | Notifications |
| `/settings/appearance` | Appearance |
| `/settings/access` | Access and sample API keys |
| `/settings/inference` | Inference and run limits |
| `/runs` | Run history and current run configuration |
| `/runs/RUN-1046` | Sample run details and artifact |
| `/files` | Search and filter files across runs |
| `/files/RUN-1046/support-queue-brief.md` | Shared run artifact preview |
| `/sources` | Source inventory |
| `/sources/local%3Aollama` | Sample source details |
| `/status` | Service health, incident history, and links to service notices |
| `/errors/404` | Missing page (HTTP 404) |
| `/errors/500` | Server error (HTTP 500) |
| `/maintenance` | Scheduled maintenance (HTTP 503) |

## Sample data limits

The demo stores edits and preferences in the current LiveView connection.
Use the workspace links to keep that state. Reload a page to restore the
sample data. The service notices load as standalone pages and start a new
connection when you return to the workspace. Notification preferences and
run limits apply to the sample forms
and summaries. The demo simulates source scans, tests, and writes with fixed
results. Use Codex CLI to see a sample test failure. A successful scan
updates the sample last-check time in Sources. The demo reads only the local
fixtures for inference and run history. Each run keeps the model and source
it had when the sample record was created.

AI Chat uses fixed replies based on the current sample orders, stock, and
tickets. Sending a prompt adds a sample run with a snapshot of the selected
model. Staff messages, replies, and generated runs last for the current
LiveView connection.

Customer invoice creation saves local drafts. Integration checks use sample
accounts. The API key pane stores labels, scopes, and status for sample
identifiers.

Account forms use sample data and store the invitation status in the
current connection. The email screens show the result of a sample request.

## Design review notes

- Inference Settings uses the selector under the Settings heading. The
  selector accepts an empty title at runtime. A literal `title={nil}`
  gives a HEEx type warning.
- In Inference Settings, the shared disclosure closed during a LiveView
  update after Scan sources. The demo uses a panel for the recovery controls
  so they stay visible after the scan.
- The shared Chat composer shows focus rings on both the wrapper and the
  text field. Review their combined appearance in the design system.
- Calendar needs day cells with event summaries and a separate agenda for
  narrow screens. The shared Date Picker selects a single date.
- The Auth screen footer accepts multiple links in its slot. The demo uses
  a wrapping navigation group to give those links space.

## Check source changes

The CI job runs the commands below in this directory. The tests connect to
the LiveView through the Phoenix endpoint. They check navigation, appearance,
product changes, ticket replies, asset paths and HTTP status codes.

```sh
(
  set -e
  export MIX_ENV=test
  mix deps.get --check-locked
  mix deps.unlock --check-unused
  mix format --check-formatted
  mix compile --warnings-as-errors
  mix test --warnings-as-errors
)
```

## Previous browser checks

On Nov 27, 2026, Chrome checks passed at 1,440 px and 390 px in light and
dark modes. The checks covered Settings saves and validation, inference
recovery, run filters and artifact downloads, source details, browser
history, and keyboard access to the selector and scrolling tables.

The browser checks for the order, ticket, and chat pages used a 1,280 px
desktop viewport and a 390 px phone viewport in light and dark modes. They
covered linked records, order filter restoration, ticket replies and
assignment, unread state, keyboard send, model changes, and retry after a
sample AI reply failed. Both AI reply outcomes opened their run details.

Calendar passed at 1,280 px and 390 px in light and dark modes. Checks
covered month navigation by keyboard, required fields, conflicting task
times, rescheduling across months, and opening the linked order.

Customer Invoices passed at 1,280 px and 390 px in light and dark modes.
Checks covered the status filter and its empty state, required order
selection, item and payment totals, keyboard save, and links between the
invoice, order, and ticket.

Integrations and API Keys passed at 1,280 px and 390 px. Checks covered
connection validation, the expired carrier connection and recovery,
disconnect, key label validation, key creation and status changes, and the
link from Integrations to the keys pane. The browser showed both themes.

The work board passed at 1,280 px and 390 px in light and dark modes. Checks
covered the assignee filter, starting and finishing a task by keyboard,
focus after moving it, and reopening it. Status changes appeared in
Calendar. New tasks and time changes from Calendar appeared on the board.

Account checks used 1,280 px and 390 px viewports and both themes. They
covered invalid sign-in input, the sample sign-in link, keyboard recovery,
the system status link, and the Team status after invite acceptance.

Files checks used 1,280 px and 390 px viewports and both themes. They covered
filtering by area, searching by run ID, the empty state, focus after clearing
filters, and keyboard navigation between Runs and Files. The preview and
download links used the same artifact in both places. The browser approval
gate declined the download click during this pass.

The 404, 500, and maintenance pages passed layout checks at both widths in
both themes. HTTP checks confirmed the 404, 500, and 503 responses and the
404 for an unmatched URL. The links to System status and Overview worked
by keyboard. The in-app browser reported a MutationObserver console error
on the standalone notices in development. The source of that message
remains unverified.

The final browser pass checked Overview, Analytics, Orders, Support, Chat,
AI Chat, Calendar, Invoices, Integrations, Work board, Files, Sources, Runs,
and System status at 1,280 px and 390 px in light and dark modes. Each page
opened from the workspace menu and fit the viewport.
