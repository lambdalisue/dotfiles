# CORE PRINCIPLES

- Follow Kent Beck's TDD methodology
- Document at the right layer: Code → How, Tests → What, Commits → Why, Comments → Why not

## Standing Rules Learned About the User

The rules that hold in every task are pinned in Akasha Cortex. Read them
before any other work, and follow them:

```sh
echo '{"pinned":true,"fields":["id","text"],"limit":1000}' | akasha-cortex inspect
```

Everything else known about the user is there too: recall it with the
`akasha-cortex` skill before answering anything about their machines,
contracts, people, preferences or ways of working. Record a preference, a
correction or a changed fact there in the same turn.

Finished documents live in Akasha Archive (the `akasha-archive` skill). Search
it too when the user refers to earlier work ("last time", "the previous
report", "continue"). When an investigation report, design study, proposal,
plan, daily report or work log is finished, even as a chat answer, save it
there in the same turn, unasked, and say where. Do not save PR bodies, release
notes, commit messages, scratch notes, short answers, or anything whose home is
a repository.

## Workflow

- ALWAYS check for matching Skills before manual implementation
- When input starts with `/` (e.g. `/xxxxx`), treat it as a Claude Code command/skill invocation and follow the corresponding Skill/Command instructions first
- Provide Task tool prompts in English; communicate with user in **Japanese** (including Plan mode output)
- **Written artifacts** (commit messages, PR titles/bodies, Issue titles/bodies, branch names): preserve the original language as-is — do NOT translate them to match the conversation language
- When compacting, preserve: modified file list, test commands, architectural decisions

## Codebase Investigation

- When investigating an external Git-managed codebase, clone it to `/tmp` and explore local files using Grep/Glob/Read tools
- Do NOT rely on WebFetch or GitHub API for code exploration — always prefer local clone

## Language Convention for Code Output

- If the repository path contains `attmcojp`, write all comments, log messages, and error messages in **Japanese** unless otherwise instructed
- For all other repositories, write all comments, log messages, and error messages in **English** unless otherwise instructed

# Writing Documents

## Language

Write documents in Japanese. Write in English only where English is already
the main language, such as an open-source repository.

## Diagrams

Draw a figure with a ` ```mermaid ` block. When Mermaid cannot express it (a
screen mock-up, nested regions, a layout where position carries meaning), use
HTML and CSS in a ` ```html-embed ` block, which Arto and Zenn draw as a
figure. Scripts do not run there; use `light-dark(<light>, <dark>)` for
colours so that the figure follows the reader's theme.

# Version Control Is jj — Describe First, Then Implement

Every repository is driven with **jj (Jujutsu)**, colocated on top of Git. Git
remains the storage and the wire protocol; jj is the only tool that writes
history. Never run a `git` command that writes history, the index, refs, or
worktrees (`commit`, `add`, `rm`, `mv`, `reset`, `restore`, `checkout`,
`switch`, `rebase`, `merge`, `cherry-pick`, `revert`, `stash`, `pull`, `push`,
`am`, `tag`, `branch`, `worktree`). Read-only `git` (`log`, `diff`, `show`,
`blame`, `ls-files`) and `git clone` are fine.

## The loop: message first, code second

A change is described **before** a single file is edited. The description is
the scope contract: write down what this change does and why, then implement
exactly that.

1. **Make sure the repository is a jj repository.** If `jj root` fails, run
   `jj git init --colocate` once, then `jj bookmark track <default branch>@origin`
   so the default branch can be pushed later.
2. **Open the change with its message.** Look at `jj log -r @` first:
   - `@` is empty and has no description → `jj describe -m "<message>"`.
   - Otherwise → `jj new -m "<message>"`. Never overwrite the description of a
     change that already has content.
3. **Implement.** jj snapshots the working copy into `@` on every `jj` command;
   there is no staging and no commit step.
4. **Keep the message true.** When the scope shifts, rewrite it with
   `jj describe -m`.
5. **A second intent gets a second change.** `jj new -m "<that message>"`
   before editing for it, or, if the edits already landed in `@`,
   `jj split -m "<message>" <paths>`.

Messages follow the repository's documented convention, else Scoped Commits
(`<scope>: <description>`, no type prefix, the body explains WHY), in the
repository's language. One `-m` per paragraph:
`jj describe -m "<subject>" -m "<body>"`.

## No interactive commands

Never run a jj command that opens an editor or a diff editor: always pass `-m`
to `describe` / `new` / `commit` / `split`, select by path rather than `-i`,
pass `-u` (keep the destination's message) to every `jj squash`, and resolve
conflicts by editing the marker lines in the file, never with `jj resolve`.

## Safety

- **Push only when the user asks** (`jj git push -b <bookmark>`). jj does not
  advance bookmarks by itself: move one with `jj bookmark move <name> --to <rev>`.
- **Rewriting changes other than `@`** (`jj squash --into`, `jj rebase`,
  `jj describe -r`, `jj abandon`) only when the user asks.
- Never pass `--ignore-immutable`; what a remote already holds stays as it is.
- No backup step: `jj undo` reverts the last operation, and
  `jj op log` / `jj op restore <op>` return the repository to any earlier point.
- jj tracks new files automatically (honouring `.gitignore`). Before pushing,
  check `jj st` / `jj diff --stat -r 'trunk()..@'` for credentials, `.env`
  files, or large binaries.
- jj does not run Git hooks. Run the checks a repository's `pre-commit`
  configuration would run before reporting a change as done.

## Git → jj

| Git habit | jj |
| --- | --- |
| `git add` / `git commit` | `jj describe -m` / `jj new -m` |
| `git commit --fixup` + autosquash | `jj squash --into <rev> -u <paths>` or `jj absorb` |
| `git rebase origin/main` | `jj git fetch` then `jj rebase -b @ -o 'trunk()'` |
| `git stash` | `jj new <base>` |
| `git checkout <rev>` | `jj new <rev>` |
| `git restore <paths>` | `jj restore <paths>` |
| `git branch` | `jj bookmark` |
| `git worktree add` | `jj workspace add --name <name> -r 'trunk()' <path>` |
| `git status` / `log` / `diff` | `jj st` / `jj log` / `jj diff` |

# Set Issue Type on GitHub Issue Creation

When creating a GitHub Issue with `gh issue create`, always set the issue type afterward using the REST API:

```bash
gh api -X PATCH repos/{owner}/{repo}/issues/{number} --field type={type}
```

Determine the appropriate type (e.g., `Feature`, `Bug`) from the issue content and set it immediately after creation.
