# Version Control Is jj — Describe First, Then Implement

Every repository is driven with **jj**, colocated on Git. The `enforce-jj.sh`
hook rejects `git` commands that write history, the index, branches or worktrees
and names the jj form. Read-only `git` works, but Git's `HEAD` is `@-`, so
`git diff` shows `@`'s own changes as uncommitted.

## The loop

1. **jj repository?** If `jj root` fails, run `jj git init --colocate` once, then
   `jj bookmark track <default branch>@origin`.
2. **Open the change with its message** before editing any file: what it does and
   why. Check `jj log -r @` first. `@` empty and undescribed →
   `jj describe -m "<message>"`; otherwise → `jj new -m "<message>"`. Never
   overwrite the description of a change that has content.
3. **Implement.** Every `jj` command records the working copy into `@`; there is
   nothing to stage or commit.
4. **Keep the message true**: `jj describe -m` when the scope shifts.
5. **A second intent gets its own change**: `jj new -m` before editing for it, or
   `jj split -m "<message>" <paths>` when the edits already landed in `@`.
6. **Finish** by leaving `@` described. Do not run `jj new` to "finish" it.

Opening, describing and splitting your own change need no approval. Message
conventions are in `~/.agents/skills/jj-commit/SKILL.md`.

## Reporting state

Nothing is ever "uncommitted" or "left in the working copy"; saying so makes the
user think work is unsaved. Say which change holds it: "recorded in `@`
(`<change id>`, `<description>`)". Report the stack from
`jj log -r 'trunk()..@'` in jj's own terms: described or not, empty or not,
pushed or not. Refer to a change by its **change ID**, which survives rewrites.

## No interactive commands

Every editor is set to `false` here, so a command that would open one fails
(`Editor 'false' exited`). Pass the input instead of retrying:

| Needs | Write |
| --- | --- |
| Subject and body | one `-m` per paragraph |
| Part of a change | `jj split -m "…" <paths>`, `jj squash --into <rev> -u <paths>`; by path, never `-i` |
| A squash | always `-u` (keep the destination's message) or `-m "…"` |
| A conflict | edit the marker lines, never `jj resolve` (see the `jj-resolve` skill) |

When one file holds hunks for two intents, move one hunk out, split, put it back.

## Less obvious translations

| Git habit | jj |
| --- | --- |
| `commit --fixup` + autosquash | `jj squash --into <rev> -u <paths>` or `jj absorb` |
| `rebase origin/main` | `jj git fetch`, then `jj rebase -b @ -o 'trunk()'` |
| `stash` | `jj new <base>`; the old change stays where it was |
| `checkout <rev>` | `jj new <rev>`, or `jj edit <rev>` to amend it in place |
| `reset --hard`, restoring a file | `jj abandon`, `jj restore <paths>` |

`trunk()` is the remote default branch; `conflicts()` is every conflicted change.
