---
title: Design system score log
status: active
last-reviewed: 2026-12-05
evidence: lib/mix/tasks/jidoka_ui.scores.ex, scripts/contracts/run.mjs, storybook/priv/static/preview/contracts.js
---

# Design system score log

This log records the scores of the
[design system hill climb](2026-12-05-design-system-hill-climb.md). Add one
row for each step. Record each trade between scores in the "Trades" column,
with the priority rule from the plan's "Score conflicts" section.

## How to measure

| Score | Command or method |
| --- | --- |
| Contrast | `mix jidoka_ui.contrast` (gating failures). Full table: [contrast report](../reference/contrast-report.md). |
| Keyboard | `node scripts/contracts/run.mjs http://localhost:4113` outside the sandbox, or `JidokaContracts.run(name)` in a story page |
| Screen reader | A VoiceOver pass on each changed story. A person must do this. |
| Density | Compact rows in 800 px: `floor(800 / row height)` for Table, RecordList, and Timeline, measured in the story iframe at 1280×800 |
| Host fit | A diff in Hozen, Jidoka, or Hancho. Not measured until a host adopts a block. |
| Agent clarity | Timed task check with three reviewers. A person must do this. |
| Consistency | `mix jidoka_ui.lint_colors` |
| Weight | `mix jidoka_ui.scores` (unminified bytes for one page) |

## Log

| Date | Step | Contrast failures | Keyboard rows | Screen reader | Density (table / list / timeline) | Host fit | Agent clarity | Raw colors | CSS bytes | JS bytes | Trades |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 2026-12-05 | Baseline, after R1–R10 | 8 of 666 | 4 of 4 (Tabs) | Not measured | 19 / 12 / 13 (rows 41, 62, 59 px) | Not measured | Not measured | 5 | 177,518 | 349,679 | — |
| 2026-12-05 | F1–F10, R7 row fix | 0 of 882 | 4 of 4 (Tabs) | Not measured | 25 / 12 / 13 (rows 32, 62, 59 px) | Not measured | Not measured | 5 | 202,062 | 349,679 | Contrast and Density up. Weight down: CSS +24.5 KB, mostly the 24 new icon masks (F9) and literal palette values (F1). Contrast and Consistency rank above Weight. Visible: dark-mode accent fill is lighter in 7 palettes; high-contrast light success is darker; table rows are 9 px shorter. |
| 2026-12-05 | B1–B10, H1–H7, E1–E6, C1–C15 | 0 of 882 | 4 of 4 (Tabs); C7 type-ahead and C15 `?` checked by hand | Not measured | 25 / 12 / 13 | Not measured | Not measured | 5 | 247,401 | 352,151 | Weight down: CSS +45.3 KB and JS +2.5 KB for 38 new parts. Contrast, Keyboard, and Agent clarity rank above Weight. Visible: tables in a scroll region show edge shadows when they overflow; field errors show a "!" mark; field error lists have no bullets. |
| 2026-12-05 | A1–A5, O1–O6, W1–W5, R9 gaps, T1–T8 | 0 of 882 | 4 of 4 (Tabs); 6 of 6 (R9 gaps) | Not measured | 25 / 12 / 13 | Not measured | Not measured | 5 | 263,476 | 353,551 | Keyboard up (six gaps closed). Weight down: CSS +16 KB for 16 patterns. Keyboard and Agent clarity rank above Weight. Visible: right-to-left arrow keys reverse in Tabs, Toolbar, ToggleGroup, Menubar, RadioGroup, Slider; nested dialogs close one at a time on Escape. |

## Baseline findings

- Seven contrast failures are `--jidoka-accent` on `--jidoka-work-plane` in
  dark mode (2.61:1 to 2.94:1). The accent fill marks checked boxes,
  switches, and selected states, so it needs 3:1. One failure is
  `--jidoka-success` on `--jidoka-well` in the high-contrast light palette
  (6.74:1, needs 7:1).
- Compact table rows are 41 px, not 2rem (32 px). The cells use
  `box-sizing: content-box`, so the padding and border add to
  `--jidoka-row-height`.
- `--jidoka-border` is a decorative separator at 1.35:1 to 1.73:1. It is
  reported, not gated. Controls use `--jidoka-control-border`.
