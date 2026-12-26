# Markdown Emphasis Must Not Touch Japanese Text

In any Markdown you write (docs, commit, PR and issue bodies, comments), never
put an emphasis delimiter (`**`, `*`, `__`, `_`, `~~`) directly next to a
Japanese character or full-width punctuation: the emphasis silently breaks and
literal asterisks leak out.

| ❌ | ✅ |
| --- | --- |
| `これは**大事**です` | `これは **大事** です` (ASCII spaces) |
| `**強調、**と続く` | `**強調** 、と続く` |
| `割増は**3層**で重複` | `割増は <strong>3層</strong>で重複` (where a space is unacceptable) |

Code spans may touch Japanese. In an existing file, fix only the lines you touch.

This governs what you write, never what you match: copy `old_string` and search
patterns verbatim from the file, whichever form that line has.
