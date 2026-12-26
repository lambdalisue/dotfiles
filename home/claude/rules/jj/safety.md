# jj Safety Rules

These reach past the change you are working on. Run them only when the user asked
in the current message or invoked a skill that does them, once per request:

- **Pushing**: `jj git push` in any form. The one standing exception is the
  finished work's own bookmark under `jj/finish-with-pr.md`.
- **Rewriting other changes**: `jj squash --into`, `jj absorb`, `jj rebase`,
  `jj describe -r`, `jj abandon` on anything but `@`. Use the `jj-commit`,
  `jj-reword`, `jj-rebase` and `jj-resolve` skills.
- **Moving a bookmark** that tracks a remote branch
  (`jj bookmark move/set/delete`).

And always:

- **Never `--ignore-immutable`.** What a remote holds stays as it is; when jj
  refuses because a change is immutable, stop and report.
- **No backups** (`git backup`, `backup/*`): `jj undo` reverts the last
  operation, and `jj op log` with `jj op restore <op-id>` returns to any point.
- **Before pushing**, read `jj diff --stat -r 'trunk()..@'` for files that must
  not leave the machine (credentials, `.env`, large binaries): jj tracks new files
  by itself. Add them to `.gitignore` and run `jj file untrack <path>`.
- **Git hooks do not run under jj.** When a repository relies on them
  (`.pre-commit-config.yaml`, `lefthook.yml`, `.husky/`, `core.hooksPath`), run
  its check target yourself before reporting the change as done.
