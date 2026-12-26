---
name: code-review-codex-loop
disable-model-invocation: true
allowed-tools: Skill, Read, Edit, Write, Glob, Grep, Bash(git diff:*), Bash(git log:*), Bash(git status:*), Bash(git branch:*), Bash(git merge-base:*), Bash(git rev-parse:*), Bash(gh as:*), Bash(codex exec:*), Bash(wc:*)
argument-hint: "[base]"
description: Repeat /code-review-codex and apply its findings until the change set is clean, with a per-round nitpick self-check
---

`base` (optional) is the base branch or ref for round 1; auto-detected if
omitted. For documents use `/doc-review-codex-loop`; for the bundled reviewer use
`/code-review-loop`.

## Principles

- User-facing output is **Japanese**; render the templates below in Japanese,
  keeping their shape.
- **Every round runs in this context**, never via `/loop`, `ScheduleWakeup` or a
  background task: the findings ledger lives here and there is nothing to poll.
- **The loop verifies and fixes.** Use the reviewer without `--fix`, which would
  re-open findings the ledger has closed.
- **Never reshape changes or push**, and do not run `/jj-commit` on the user's
  behalf. Fixes land in the current change `@`.

## Scope across rounds

Fixes land in the working tree, which Git calls uncommitted, so the scope of the
next round depends on how round 1 started. Settle the mode in round 1, never
change it, and state the scope in every round header.

- **Uncommitted mode** (round 1 found a dirty tree): every round reviews the
  uncommitted changes, which hold the original work and the fixes.
- **Committed mode** (clean tree and a base): round 1 reviews the changes since
  `base`. From round 2 on, review only the uncommitted changes, that is the
  applied fixes, and say so in the header. Reviewing since `base` again would
  re-report what is already fixed on disk and never end; the ledger keeps the
  round-1 findings.

## A round

Repeat until a stop condition in Step E holds.

### Step A: Review

- **Round 1**: invoke the `code-review-codex` skill, with `base` in committed
  mode. If it finds nothing to review, stop and report that.
- **Later rounds**: do not invoke the skill again; its text is already in this
  context. Run its `codex exec` command directly on the uncommitted changes and
  restate the findings in its shape. Invoke it again only if compaction removed
  it.

### Step B: Verify

Read the code and the callers behind each finding and mark it:

- `CONFIRMED` — you took it to `walked` or `ran` yourself (the reviewer's proof
  levels)
- `PLAUSIBLE` — it stops at `asserted` or `cited`
- `WRONG` — it does not hold; record why

A finding the ledger has closed (fixed, wrong, no change needed) stays closed.

### Step C: Is this nitpicking?

Answer in the output every round, never silently. Judge by:

- Are the findings different in kind from earlier rounds, or the same concerns at
  a smaller scale?
- Is a file being re-edited for taste rather than for a defect?
- Would a reviewer who never saw the earlier rounds still want them fixed?
- Do the fixes add more churn than their impact justifies?

If it is nitpicking, stop the loop. It never is while a `CONFIRMED` `correctness`
or `security` finding is open. Do not answer "no" just to earn another round.

### Step D: Fix

Apply every `CONFIRMED` finding, following the surrounding code. Record `fixed`,
or `no change needed` with the reason when the code shows the shape is
intentional. `PLAUSIBLE` findings are `skipped` and stay open in the ledger: an
unverified finding that gets "fixed" is a regression.

### Step E: Update the ledger, then stop if any of these holds

- Step A raised no findings.
- Step B confirmed nothing.
- Step D applied no edits.
- A finding survived **2** fix attempts: escalate it to the user.
- Step C answered that this is nitpicking.
- **20 rounds** have run.

## Output

Ledger, kept across rounds and printed at the end. `recurred` marks a finding that
came back after a fix; count the attempt.

| # | Finding | Location | Category | Verdict | Outcome | Attempts | First seen |
|---|---------|----------|----------|---------|---------|----------|------------|

Each round:

```
Round N. Reviewed {uncommitted changes | changes since `{base}` | applied fixes only (base diff tracked in the ledger)}.

1. `path/to/file:line` — One sentence stating the defect. [correctness] CONFIRMED → fixed
   What changed: one sentence.
2. `path/to/other.ts:88` — One sentence. [efficiency] PLAUSIBLE → skipped
   Why: not demonstrated from the code.
3. `path/to/third.ts:12` — One sentence. [design] WRONG
   Why: one sentence.

Nitpicking? {No | Yes} — one or two sentences.
```

Final:

```
Loop finished after N rounds. Stop reason: {the stop condition, verbatim}.

(findings ledger table)

Changed files: `path/to/file`, `path/to/another`.
Open items: unresolved or escalated findings with reasons, or "none".
Fixes are in `@`; nothing was split or pushed. Run `/jj-commit` if needed.
```
