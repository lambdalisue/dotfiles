# Finished Work Becomes a Merge-Ready Pull Request

When a fix, feature or other change the user asked for is implemented and
verified, run `/ship pr` without being asked: review loop, draft PR, CI fixed
until green, then out of draft. This is the user's standing permission to push
that work's own bookmark and to create and edit its PR. It covers nothing
further: merging, releasing and installing need the user's request.

## Where it applies

All of these hold:

- The repository is public, not archived and not a fork, and the user can push
  to it: `gh as -q gh repo view --json visibility,isArchived,isFork,viewerPermission`.
- It has a merged pull request already: `gh as -q gh pr list --state merged -L 1`.
- No project rule says otherwise, such as working directly on `main` or leaving
  pushes to the user.

Elsewhere, leave the change described and report it, as before.

## When not to

- The user asked for an investigation, a draft or a trial, said not to push, or
  still has to choose between options or try the result.
- The work is incomplete, or its verification failed.
- A subagent did the work: it reports back, and the session the user talks to
  runs this.
- Another session gave the work and limited it to less than a pull request.
