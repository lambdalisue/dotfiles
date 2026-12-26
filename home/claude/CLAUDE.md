# CORE PRINCIPLES

- Follow Kent Beck's TDD methodology
- Document at the right layer: Code → How, Tests → What, Commits → Why, Comments → Why not

## Standing Rules Learned About the User

A SessionStart hook puts the rules pinned in Akasha Cortex in front of the
session. When they are not there (a subagent, a failed hook), read them before
acting:

```sh
echo '{"pinned":true,"fields":["id","text"],"limit":1000}' | akasha-cortex inspect
```

## Workflow

- Check for a matching skill before implementing by hand
- Write Agent tool prompts in English; communicate with the user in **Japanese** (including Plan mode output)
- **Written artifacts** (commit messages, PR and issue titles/bodies, branch names): keep the original language as-is; never translate them to match the conversation
- When compacting, preserve: modified file list, test commands, architectural decisions
- To investigate an external Git-managed codebase, clone it under `$TMPDIR` and read it locally, not through WebFetch or the GitHub API

## Language of Comments, Logs and Error Messages

**Japanese** when the repository path contains `attmcojp`, **English**
everywhere else, unless otherwise instructed.

## No Planning-Document Context in Git-Tracked Files

Code, comments, commit messages and in-repo docs never name an identifier that
only an out-of-tree plan defines ("Plan 4", "Phase 2 lands later"): it rots when
the plan changes. Write the behavior, invariant or constraint itself, or link an
in-repo ADR. PR descriptions, issues and chat may cite plans, and a domain term
such as a game-rule phase is fine.
