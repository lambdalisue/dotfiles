---
name: ai-notes
description: Conventions for AI notes, the dated documents kept in Akasha Archive - write specifications, implementation plans, design documents, reports and worklogs, and list, find and read existing ones. Auto-triggers when reading from or writing to notes, specifications, or plans.
---

## What a Note Is

An AI note is a **dated, point-in-time** document: a plan, specification,
design, report or worklog as it stood when it was written. A note is not
brought up to date later; when the situation moves on, write a new note and
link the old one.

Short facts about the user and how they work are not notes: record them with
the `akasha-cortex` skill.

Notes are Markdown files in the `Notes/` folder of Akasha Archive, tagged
`ai-note`. The `akasha-archive` skill holds every operation; this one holds
what is particular to notes. Older notes stay in `~/Compost/AI-Notes/`,
read-only: never write there.

## Writing a Note

1. Write the request to a file in the scratchpad, as one line of JSON.
   Build it from the finished Markdown instead of escaping it by hand:

   ```bash
   jq -c -n --rawfile text <note.md> --arg key "<new unique key>" \
     '{key: $key, destination: "Notes/", text: $text}' > <request.json>
   ```

   The Markdown starts with this front matter, then one `# ` title, which
   also names the file:

   ```markdown
   ---
   kind: memo
   date: 2026-01-31
   tags: [ai-note, plan]
   ---
   # <title>
   ```

   Beside `ai-note`, tag what the note is (`plan`, `design`, `report`,
   `worklog`, …) and whether it is `work` or `personal`. `vocabulary` lists
   the tags already in use.
2. Save it:

   ```bash
   akasha-archive save < <request.json>
   ```

3. Report the `relative_path`, and any `unresolved_links`.

A large set of documents is several notes: link them from the first with
`[[<file name without .md>|<title>]]`.

Never write a key, password or token into a note.

## Content Requirements

- **Language**: Write documents in Japanese.
- **Code comments**: Always write code comments in English, even inside a
  Japanese document. Only the narrative text outside code blocks is Japanese.
- **Diagrams**: See below.

## Diagrams

Notes are read in Arto. Choose the form by what the figure needs.

### Mermaid first

Use a ` ```mermaid ` block for anything Mermaid draws well: flowcharts,
sequence diagrams, state machines, class and ER diagrams, Gantt charts.

### HTML embed for what Mermaid cannot draw

When Mermaid cannot express the figure — a layered architecture with nested
regions, a screen mock-up, a timeline with lanes and spans, an annotated
table or matrix, a layout where the position of each box carries meaning —
draw it with HTML and CSS in a ` ```html-embed ` block (Zenn's syntax, which
Arto draws as a figure):

````markdown
```html-embed
<div class="stack">
  <div class="layer">Console</div>
  <div class="layer core">Secretary</div>
</div>
<style>
  .stack { display: grid; gap: 6px; padding: 12px; font: 14px system-ui; }
  .layer { padding: 8px 12px; border: 1px solid #8884; border-radius: 6px;
           background: light-dark(#f6f8fa, #161b22); }
  .core { border-color: #3ea8ff; }
</style>
```
````

What the frame allows:

- **HTML and `<style>` only.** Scripts never run, event handlers are
  dropped, links are drawn as plain text, and nothing loads except images.
  Do not write interactive figures.
- **Follow the reader's theme.** Use `light-dark(<light>, <dark>)` for
  colours, or select on `[data-theme="dark"]` (the frame names the theme on
  `<html>`), or add a `<style data-theme="dark">` block that applies only in
  that theme. Never hard-code a white or black background.
- **Keep it under 500px tall.** The frame grows with the figure up to that
  height and scrolls beyond it. Split a larger figure into several.
- **Keep styles self-contained.** The frame is isolated, so class names need
  no prefix, but nothing from the page's stylesheet reaches in either.
- **GitHub shows the source.** Elsewhere the block appears as an HTML code
  block, so keep the markup readable and put the figure's point in the
  surrounding prose as well.

Use Mermaid when it suffices; an HTML embed is for figures it cannot draw,
not a replacement for it.

## Finding Notes

- **By content**: `akasha-archive search` with `{"query": "…", "filters":
  {"tag": "ai-note"}}`. Narrow it with `date_from`, `date_to` and more tags.
- **Newest first** (macOS; the files are under iCloud Drive):

  ```bash
  rg -m1 --no-heading --with-filename -N '^date: ' \
    ~/"Library/Mobile Documents/com~apple~CloudDocs/Akasha/Archive/Notes" |
    sort -t: -k3 -r | head -20
  ```

  Elsewhere, `akasha-archive status` names the archive directory.
- **Older notes**: Grep across `~/Compost/AI-Notes`.

To put a note in front of the user, open it in Arto (the `open` tool of the
Arto MCP server).
