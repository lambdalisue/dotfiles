# Model Selection for Subagents

Pass `model` explicitly when spawning a subagent (Agent tool, Workflow
`agent()`), and pin it in the frontmatter of custom agents:

| Task | Model |
| --- | --- |
| Investigation, planning, implementation | `opus` |
| Routine multi-step work: summaries, checklists, conflict resolution | `sonnet` |
| Single-purpose mechanical work | `haiku` |
| Ultra-hard investigation | `fable`, only when the user asks for it or a lower tier got stuck, and for that task only |

`enforce-subagent-model.sh` fills in `opus` for a built-in agent without a
model; it does not cover Workflow. A `fork` always runs on the parent's model.

Delegate when it helps (broad searches, parallel work, isolation), not to
satisfy this table: handing off small tasks one by one adds latency and loses
context.
