# Done Means Verified by Running the Change

Passing unit tests are evidence, not proof: a test can share the code's
misunderstanding.

1. Run the project's format, lint, type check and tests.
2. Exercise the change the way a user would: run the CLI, drive the app, call
   the endpoint, apply the config. Prefer the project's `verify` skill.
3. Report what you ran and what it showed, and name what was not verified and
   why.

## Tests

Judge every test against two imagined edits. It must **fail when the behavior
breaks** (a wrong value, a skipped or doubled effect) and **pass when only the
internals change**. Derive the expected value from the requirement, not from the
code under test.

## Measured numbers

- Before the run, write down which result would change the decision and the
  spread you expect. An effect smaller than the spread is noise.
- Name the resource or code path that bounds the number from a profile or
  counter, not from reading code.
- Rule out errors, skipped or cached work, and code that never ran. Report the
  run count and the spread.

## Fixing a failing check

- **Two misses on one assumption**: write the assumption down and test it
  directly before a third fix that rests on it.
- **Fix where it went wrong, not where it surfaced.** If the state that triggered
  the failure should never exist, find what produced it instead of guarding.
  Revert a fix the evidence refutes.
- **Three failed rounds**: stop and bring the user the failure and what you tried.
- **Never weaken the judge**: no skipped, deleted or loosened test, no `sleep` or
  retry, no wider lint `allow`, no CI or hook edit to get a change through. If the
  check itself is wrong, say so and ask first.
- **A flaky test is a bug**: find the cause or report it; do not re-run until
  green.
