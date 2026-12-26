---
name: code-review-codex
allowed-tools: Bash(git diff:*), Bash(git log:*), Bash(git status:*), Bash(git branch:*), Bash(git merge-base:*), Bash(git rev-parse:*), Bash(gh as:*), Bash(codex exec:*), Bash(wc:*), Read, Glob, Grep, Edit, Write
argument-hint: "[base] [--fix]"
description: Code review using OpenAI Codex CLI with project context (rules, diff, conventions); --fix applies the findings to the working tree
---

## Arguments

- `--fix` (optional): after reporting, verify and apply the findings (Step 4).
  Strip it first. Without it the skill is read-only.
- `base` (optional): whatever remains; the base branch or ref. Auto-detected if
  omitted.

## Principles

- User-facing output is **Japanese**; render the templates below in Japanese,
  keeping their shape.
- In scope: design mistakes, architectural misfit, best practices and rule
  violations, security holes, codebase inconsistency, logic bugs. Out of scope:
  style, naming, formatting, and risks that need a future change to matter.
- **A finding is only as good as its proof**: name the one fact the failure
  depends on and how far it was proven.
- **Never reshape changes or push.** Fixes land in the current change `@`;
  splitting them out belongs to `/jj-commit` on explicit user request.

## Step 1: Determine the scope

- `base` given → `{scope}` is `changes since {base}`.
- No `base` and `git status --short` shows changes → `{scope}` is
  `uncommitted changes`.
- No `base` and a clean tree → `{base}` is the PR's base
  (`gh as -q gh pr view --json baseRefName -q .baseRefName`), else the default
  branch; `{scope}` is `changes since {base}`.

When reviewing since a base, `git diff --stat "$(git merge-base {base} HEAD)"`
must not be empty; if it is, say there is nothing to review and **STOP**.

## Step 2: Run codex

`{target}` is `the code changes between {base} and HEAD` or
`the uncommitted changes (staged and unstaged)`. Codex reads the repository and
the diff itself, so pass only this prompt, with no stdin:

```bash
codex exec --sandbox read-only "Review {target}. Focus on: design mistakes, architectural misfit, best practices violations, security holes, logic bugs. Ignore style/naming/formatting nits and risks that need a future change to matter. For each finding, name the one fact the failure depends on and prove it as far as you can: cite the real file:line, walk the failure step by step through the code, or run a command that shows it and quote the output. Say which of these you reached. Output findings in Japanese." 2>&1
```

If it fails, report the error as it is; do not try other invocations.

## Step 3: Report

Restate codex's prose as one list, the shape the bundled `/code-review` reports
in, and drop what is out of scope:

```
Codex review. N findings, most severe first. Reviewed {scope}.

1. `path/to/file:line` — One sentence stating the defect. [correctness]
   Scenario: concrete inputs or state → wrong output or crash.
   Proof: walked — the step-by-step path through `a.ts:12` → `b.ts:40`.
   Fix: what to change.
```

- One category each: `correctness`, `security`, `design`, `consistency`, `reuse`,
  `simplification`, `efficiency`. Rank security and correctness first, then
  design and consistency, then the cleanups.
- `Scenario` is mandatory for `correctness` and `security`; elsewhere drop the
  line when there is no concrete consequence.
- `Proof` is the level codex actually reached, whatever it claimed:
  - `asserted` — stated, nothing more
  - `cited` — points at the real `path:line` or the library's source
  - `walked` — follows the failure through the cited lines and shows it is reached
  - `ran` — a command or test printed the failure; quote both
- Nothing to report: `Codex review. No findings. Reviewed {scope}.`

Without `--fix`, **STOP here**.

## Step 4: Apply the findings (`--fix` only)

1. **Verify** each finding by reading the file and its callers. `CONFIRMED`: you
   took it to `walked` or `ran` yourself. `PLAUSIBLE`: it stops at `asserted` or
   `cited`. Codex's own claim does not count.
2. **Apply** every `CONFIRMED` finding, following the surrounding code. Leave
   `PLAUSIBLE` and wrong findings unapplied.

Then report the list again with verdicts and outcomes (exactly `fixed`, `skipped`
or `no change needed`):

```
Codex review, fixes applied. Reviewed {scope}.

1. `path/to/file:line` — One sentence stating the defect. [correctness] CONFIRMED → fixed
   What changed: one sentence.
2. `path/to/other.ts:88` — One sentence. [efficiency] PLAUSIBLE → skipped
   Why: not demonstrated from the code; left for the author.

Changed files: `path/to/file`. The fixes are in `@`.
```
