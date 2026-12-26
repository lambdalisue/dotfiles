# The Skill Listing Is Not Exhaustive

Skills with `disable-model-invocation: true` (the `*-review*-loop` skills, for
example) are missing from the listing, and a `/name` typed mid-sentence arrives
as plain text. So when the user names a skill you cannot see:

1. Look for `~/.agents/skills/<name>/SKILL.md`, then
   `<project>/.claude/skills/<name>/SKILL.md`.
2. If it exists, invoke it with the Skill tool; if that is refused, read its
   `SKILL.md` and follow it verbatim.
3. Only when neither exists may you say the command does not exist.

Never improvise the equivalent with raw commands (`gh pr create` for
`/pr-create`): that silently drops the conventions the skill encodes.
