---
cclens-targets: [path-not-found]
---

# Scratchpad and `$TMPDIR` Are Different Directories

A file written to one is not in the other. Files made with Write, or worth
keeping, go to the scratchpad; throwaway output of a single Bash call may go to
`$TMPDIR`. Take the scratchpad's absolute path from this session's system prompt,
never from memory, and bind it in each call that uses it (`S=<path>`): variables
do not survive to the next call.
