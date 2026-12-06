---
title: Content guidelines for agent work
status: current
last-reviewed: 2026-12-05
evidence: lib/jidoka_ui/run.ex, lib/jidoka_ui/oversight.ex, lib/jidoka_ui/evidence.ex, lib/jidoka_ui/agent.ex
---

# Content guidelines for agent work

Use these words in component labels, status text, and host copy. Use one
word for one concept. Write in ASD-STE100 Simplified Technical English: short
sentences, active voice, and one instruction in each sentence.

## Word list

| Use | Meaning | Do not use |
| --- | --- | --- |
| agent | A Jido process that does work for a person. | bot, assistant (in UI labels), AI |
| run | One execution of an agent for one request, from start to stop. | job (for agent work), session, execution |
| step | One unit of a run, such as an instruction or an action. | node (in user copy), stage |
| tool call | One call from an agent to a tool, with arguments and a result. | function call, invocation |
| tool | An action that an agent can call. | skill, plugin (in user copy) |
| approval | A decision that a person makes before an agent acts. | consent, permission request |
| allow once, always allow, deny | The three approval decisions. | approve, OK, reject |
| evidence | Facts and sources that support an answer. | proof, grounding |
| source | One document, page, or record that evidence comes from. | reference, citation (for the document) |
| citation | The numbered marker in text that points to a source. | footnote |
| memory | Facts that an agent keeps between runs. | knowledge, context (for stored facts) |
| context | What the model reads for one request: system text, history, tools, and files. | prompt (in user copy) |
| signal | An event that Jido sends between agents and services. | message (for signals) |
| directive | A command that an agent asks the runtime to do. | effect, side effect |
| trace | The timed record of a run's steps and tool calls. | log (for traces) |
| handoff | A move of task ownership from one agent or person to another. | transfer, escalation |
| stale | The data changed after the agent read it. | outdated, old |

## State labels

Use these labels in this form. Each has a shape in the UI, so color is not
the only cue.

- Run and step: Not started, Running, Complete, Failed, Stopped, Skipped,
  Waiting.
- Agent presence: Idle, Thinking, Running a tool, Waiting for input, Paused,
  Failed, Stopped.
- Freshness: Verified, Stale, Not checked.

## Rules

- Name the agent and the action: "Release agent asks to publish rc-12". Do
  not write "An action needs approval".
- Say what happens next: "The agent stops at the limit." Do not write
  "Limit warning".
- Say if an action is final: "You cannot undo this." Do not hide it in a
  tooltip.
- Give numbers with their unit and their limit: "17 of 20 USD". Do not
  show a bare percent for money.
- Use sentence case for labels and buttons.
- Do not write that the agent "thinks", "knows", or "understands" in
  status text, except the presence label "Thinking".
