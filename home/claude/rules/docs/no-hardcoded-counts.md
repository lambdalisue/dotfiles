---
paths: "**/*.md,**/*.mdx"
---

# Never Hard-Code a Count That the Content Controls

Do not write a number for something the document enumerates or the project grows:
"there are 3 kinds of metric", "the 4th kind", "condition 3", "39 checks
failed". Nothing fails when a member is added; the prose just becomes a lie, and
so does every reference that quoted it.

**Name the members instead of counting them:**

| ❌ | ✅ |
| --- | --- |
| `## There are 4 kinds of metric` | `## Matching, directive, humanness, inspection` |
| `### The 4th kind looks at breakage` | `### Inspection looks at breakage` |
| `the 12 dimensions are passed raw` | `every humanness dimension is passed raw` |

Drop the number without naming only when the members are too many to name or are
listed right there. A count that helps the reader belongs where it is generated:
a listing the tool prints, or a test that asserts it.

Keep a number that is itself the fact: external work ("the paper compared 14
feature types"), the design (a three-valued verdict), or a dated record
(experiment log, commit message, PR or issue body).

After renaming a counted heading, update every link to its anchor.
