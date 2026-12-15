# Done Means Verified by Running the Change

A change is done when you have **run it** and can show what happened. Passing
unit tests are evidence, not proof: they can pass while the feature is broken,
because the test was written with the same misunderstanding as the code.

## Verify

1. Run the project's cheap deterministic checks first — format, lint, type
   check, tests (the `just` / `make` / `npm` targets the project defines).
2. Then exercise the change the way a user would: run the CLI, start the app
   and drive it (the `run` skill, Claude in Chrome), call the endpoint, apply
   the config and observe it take effect. Prefer a project's `verify` skill
   when one exists.
3. Report what you ran and what it showed. When something was not verified,
   say so and say why — "not verified: needs a device" is a valid report;
   implying it was checked is not.

## A test must fail for the right edits

Judge every test you write or keep against two imagined edits:

- **Break the behavior** — a wrong value, a skipped or doubled effect. A test
  that still passes proves nothing; the usual causes are a loose assertion or an
  expected value computed by the code under test.
- **Change only the internals**, keeping every observable result. A test that
  fails is pinned to the implementation.

Keep tests that fail on the first and pass on the second; rewrite the rest.
Derive the expected value from the requirement, not from running the code.

## Measured numbers

A speedup, a regression, a latency or an eval score is a claim like any other.

- Before the run, write down which result would change the decision and how
  much run-to-run spread to expect. An effect smaller than the spread is noise.
- Name what bounds the number — the resource or code path a profile or counter
  shows during the run, not a guess from reading code.
- Rule out that it measured something else: errors, skipped or cached work,
  code that never ran. Report the run count and the spread with the number.

## Fixing a failing check

- **Attack the premise after two misses.** When two fixes that rest on the same
  assumption fail the same check, write that assumption down in one sentence and
  test it directly — find an observation that would come out differently if it
  were false — before writing a third fix that assumes it.
- **Fix where it went wrong, not where it surfaced.** Ask whether the state that
  triggered the failure is legitimate. If it is, handle it where the code broke.
  If it should never exist, a guard there hides the bug; find what produced it.
  A change no evidence supports ("might help") is a hypothesis, not a fix: when
  the evidence refutes it, revert it.
- **Three rounds, then ask.** If the same check still fails after three fix
  attempts, stop and bring the user the failure and what you tried.
- **Never weaken the judge.** Do not skip, delete or loosen a test, add
  `sleep` / retries, widen a lint `allow`, or edit CI and hook config to get a
  change through. If the check itself is wrong, say so and ask first.
- **A flaky test is a bug.** Re-running until green is not a fix. Find the
  cause; if you cannot, report it rather than retrying.
