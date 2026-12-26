# Model Selection for Subagents

Work that needs judgement gets `opus`; work whose steps or answer shape are
settled gets `sonnet`. Pass `model` explicitly when spawning a subagent (Agent
tool, Workflow `agent()`), and pin it in the frontmatter of custom agents:

| Task | Model |
| --- | --- |
| Root-cause analysis, design, planning, implementation | `opus` |
| Locating code, gathering, summaries, checklists, conflict resolution | `sonnet` |
| A small change with a settled spec and a test that checks it (`code-writer`) | `sonnet`; redo it with `opus` if it needs rework |
| Single-purpose mechanical work | `haiku` |
| Ultra-hard investigation | `fable`, only when the user asks for it or a lower tier got stuck, and for that task only |

Without a model, `enforce-subagent-model.sh` fills in `sonnet` for Explore and
`opus` for the other built-in agents, and `code-writer` runs on `opus`. The hook
does not cover Workflow. A `fork` always runs on the parent's model.

Delegate when it helps (broad searches, parallel work, isolation), not to
satisfy this table: handing off small tasks one by one adds latency and loses
context.
