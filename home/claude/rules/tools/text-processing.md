---
cclens-targets: [blocked-by-hook]
---

# Text Processing: sed only reads, awk stays POSIX, perl transforms

GNU and BSD/macOS `sed` and `awk` differ, so the `enforce-perl.sh` hook rejects
the shapes that do, anywhere in a command. This overrides harness guidance that
suggests `sed` for edits.

- **sed**: only `sed -n '<addresses>p' file` passes (`'100,140p'`,
  `'/^## A/,/^## B/p'`, `'/fn main/,+20p'`). No `-i`, `-e`, `s///`, `{p;q}`. For
  alternation use `sed -En '/a|b/p'` or `rg`; `\|` `\+` `\?` silently match
  nothing on macOS.
- **Recursive search**: `rg`, not `grep -r`. The harness wraps `grep`, and the
  wrapper silently skipped tracked files here that `rg` finds.
- **awk**: POSIX only, no gawk functions or options.
- **Transform**: `perl -pe 's/a/b/g' f`, in place `perl -pi -e`. Prefer Edit for
  one file, `rg -o` to extract, `cut` for a fixed field.
- **Japanese text** needs `perl -CSD -Mutf8 -pe '…'`; without the flags perl
  dies on the first multi-byte character.
- **Braces, a hash or a second statement**: write a `.pl` in the scratchpad and
  run it by path; inline scripts that size fail on shell quoting.
