---
cclens-targets: [edit-precondition]
---

# Edit Needs a Read Tool Call, Not a Bash Read

Edit and Write refuse a file the **Read tool** has not read in this session;
`cat`, `sed -n`, `rg` and `zat` do not count. Read the part you will edit with
Read from the start. On `File has been modified since read`, someone else changed
it: read it again instead of retrying the same `old_string`.
