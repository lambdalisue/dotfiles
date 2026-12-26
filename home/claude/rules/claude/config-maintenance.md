---
paths: "**/.claude/**,**/claude/**,**/CLAUDE.md,**/AGENTS.md,**/SKILL.md"
---

# Claude Code Configuration Maintenance

## Where an instruction goes

| Kind of instruction | Place | Costs context |
| --- | --- | --- |
| Must never be broken, and a machine can tell | Hook, lint, type or test | Only when it fires |
| Matters for some files only | `rules/` with `paths:` | When Read, Write or Edit touches a match |
| Procedure or reference for one kind of task | Skill | Description always, body on use |
| Exploration whose working notes are noise | Agent | Description always, result on use |
| Needed in every session | `CLAUDE.md` / `AGENTS.md`, or `rules/` without `paths:` | Always |

## Writing one

- Write only what cannot be found by reading the repository: commands,
  conventions that differ from the default, traps. Leave out file trees,
  overviews and general advice; they raise cost without raising success.
- Keep `CLAUDE.md` / `AGENTS.md` under 200 lines and `SKILL.md` under 500.
  `@imports` do not save context.
- Give a prose rule its trigger and the failure it prevents, once. When a hook
  enforces it, keep only what gets the call right the first time.
- When a rule and a hook disagree, fix the contradiction instead of adding a
  third instruction. Put a table test beside each hook (`hooks/*.test.sh`).
- A skill's description says what it does and when to use it, key use first.
  Add `disable-model-invocation: true` when only the user may start it.

## Pruning

`cclens doctor` and `cclens effect` show what is loaded, unused, or not reducing
the failure it was written for. Promote a rule that keeps being broken to a hook;
delete one whose failure no longer occurs. `/context` shows what plugins and
connectors add, which is often more than the rules do.
