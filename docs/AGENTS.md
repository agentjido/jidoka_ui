# Documentation instructions

## Docs Kata

Follow the Jido workspace instructions and use ASD-STE100 Simplified Technical
English. Collect, check, place, and maintain documentation that helps people
use or change Jidoka UI.

### Structure

| Path | Purpose |
| --- | --- |
| `README.md` | Find documentation and identify files with fixed paths. |
| `ROLE.md` | Identify Yaru's responsibilities and the project owner's decisions. |
| `inbox/` | Collect and track material for review. |
| `guides/` | Give instructions for a task. |
| `reference/` | Describe current behavior, interfaces, and configuration. |
| `decisions/` | Record settled choices, reasons, and effects. |
| `plans/` | Record intended work, checks, and progress. |
| `lessons/` | Record verified findings for use in later work. |
| `archive/` | Keep historical material and identify its limits. |

These paths are relative to `docs/`. Create a category when it has a document.
Use this tree as the project wiki. Update an existing page when it covers the
same subject. Keep files at fixed paths when a move would break their use.
Record those exceptions in the [intake log](inbox/README.md) and link them from
the [index](README.md).

### Collect

- Put material for review in `inbox/`. A clear queue contains only its README.
- Record the source, intake date, destination, and status in the intake log.
- Preserve assets, author credits, license notices, and source references.
- Check inbox claims before you use them. Get authority from the current task.

### Check and place

1. Identify the task or question that the document supports.
2. Check its claims against code, tests, configuration, or accepted decisions.
   Identify what works now, what is planned, and what needs a decision.
3. Select the category that helps the reader find the document.
4. Give the document a title, purpose, status, review date, and evidence links.
   Use lowercase names with hyphens. Add dates to time-specific plans and decisions.
5. Move the reviewed document. Repair links and update the index and intake log.
6. Archive historical or unverifiable material with its source and limits.
   Record the blocker and its owner if the material must stay in the inbox.

### Maintain

- Update the affected documents when code or decisions change.
- Link related pages. When one page replaces another, link to its replacement.
- Record completion of a plan only when direct evidence supports it.
- Keep the index short and check its links. Preserve existing pages and rules
  when you repeat setup.
- During maintenance, process the inbox. Report each blocked item, its owner,
  and the next action.
