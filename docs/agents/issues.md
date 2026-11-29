# Issue storage

- Backend: csv
- Location: `docs/plans/jidoka-ui-roadmap.csv`
- CLI: none
- Authority: local
- Guidance: Use one writer and a CSV parser. Use stable `D<n>` IDs for
  decisions. Add dependency IDs to `blocked_by` and separate them with a
  semicolon. An open decision is ready when each blocker is resolved. Read
  the full CSV before a write. To claim a decision, set `in_progress` and
  record its owner. To resolve it, record the answer and evidence, then set
  `resolved`. Increase the row revision and set `updated_at` after each
  change. Check the IDs, dependencies, and ready decisions after each write.
- Last checked: 2026-11-27
