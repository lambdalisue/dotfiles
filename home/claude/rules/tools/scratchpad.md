---
cclens-targets: [path-not-found]
---

# Scratchpad and `$TMPDIR` Are Different Directories

The session scratchpad and the sandbox's `$TMPDIR` are different directories,
so a file written to one is not in the other:

    cat: /tmp/claude-501/q4.json: No such file or directory

Take the scratchpad's absolute path from the "Scratchpad directory" line of the
system prompt each session; Claude Code chooses it per session and its shape
changes between versions, so never build it from a remembered pattern.

- Read a file back by the **same absolute path** it was written to. Do not
  rewrite a scratchpad path as `$TMPDIR/<file>`.
- Pick one home per file: the Write tool and anything you want to keep or show
  the user go to the scratchpad; throwaway output of a single Bash call may go
  to `$TMPDIR`.
- Bind the scratchpad path once per call (`S=<absolute scratchpad path>`) and
  use `$S/<file>` in that call — a variable does not survive to the next call.
