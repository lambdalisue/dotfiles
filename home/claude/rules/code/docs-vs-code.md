# When Docs and Code Disagree, Follow the Code

When a document (CLAUDE.md, AGENTS.md, a rule, a README, a design doc)
contradicts how the existing code is written, follow the code: the document may
be stale, while the code is what builds and passes today. Never rewrite working
code to match the document.

End the reply with every mismatch: the passage, what the code does instead, and
where. Leave fixing the document to the user unless they asked. An explicit
instruction in the current conversation wins over both.
