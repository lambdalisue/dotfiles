---
cclens-targets: [blocked-by-hook]
---

# Workspaces — When to Cut One, and Always via `jj workspace add`

Work that **modifies the repository** starts in its own jj workspace, cut before
the first edit, and stays there. The user's explicit instruction, or a project
rule that says to work in the main checkout, wins. Already inside a workspace?
Stay in it.

**Investigation needs none**: stay in the current checkout and run `jj sync` once
before reading code. If it reports that it left `@` in place, the files may be
old; read them with `jj file show -r 'trunk()' <path>`.

## Create, enter, finish

`jj sync` fetches and moves an empty `@` onto `trunk()`. Run it as its own call;
if the fetch fails, stop and report instead of cutting from a stale base. Then:

```sh
jj workspace add --name <name> -r 'trunk()' -m "<message>" .claude/worktrees/<name>
```

- `<name>` is the planned change in kebab-case. The bookmark comes at push time.
- `jj workspace add` / `remove` and `git worktree prune` need
  `dangerouslyDisableSandbox: true`; the sandbox keeps `.git/worktrees/`
  read-only.
- Main checkout has a Rust `target/`? Clone it before the first build:
  `/bin/cp -c -R <main checkout>/target <workspace path>/target`. Without `-c`
  it copies tens of gigabytes. Do not share a `CARGO_TARGET_DIR`; parallel
  workspaces fight over its lock.
- **Enter it with `EnterWorktree` and `path:`** before running anything in it;
  this rule is the explicit authorization the tool requires. Until then `jj` fails
  on `index.lock`, and a `cd` does not count. Leave with
  `ExitWorktree(action: "keep")`.
- **Finish with `jj workspace remove <name>`.** Never `jj workspace forget`,
  which leaves the directory and its `target/` on disk; clean up a forgotten one
  with `rm -rf`, then `git worktree prune`.
- Never `git worktree add`, `git wt`, or `EnterWorktree` with `name:`; jj does not
  know the worktrees they make.

## Bash calls

- Do not rely on a `cd` from an earlier call. Use absolute paths or a directory
  flag: `jj -R`, `git -C`, `cargo --manifest-path`, `just --justfile`.
- Inside an entered workspace, a command that cannot be proven to stay in it is
  refused ("too complex to verify"): one simple command per call, with no `;`
  chain, loop, leading `VAR=…`, heredoc or command substitution. Write a longer
  script to the scratchpad and pass its path.
- Foreground `sleep` is blocked. Wait with `run_in_background` and an `until`
  loop, or `Monitor` (its deadline is `timeout_ms`).
