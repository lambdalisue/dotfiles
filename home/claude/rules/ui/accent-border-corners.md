---
paths: "**/*.css,**/*.scss,**/*.sass,**/*.less,**/*.html,**/*.tsx,**/*.jsx,**/*.vue,**/*.svelte,**/*.astro"
---

# A One-Side Accent Bar Never Meets a Rounded Corner

A colored bar on **one side** of a box — a left bar on a selected card, a top
or bottom line on an active tab, a stripe marking the focused row — must not
run into a rounded corner. When it does, the bar bends around the curve and
thins to nothing at its ends, so it looks broken instead of deliberate. This
applies to `border-left` / `-top` / `-bottom` and just as much to an inset
`box-shadow` used as a bar, which follows `border-radius` the same way.

Highlighting the **whole outline** is different: a full border, outline or
ring follows the radius evenly, so the box keeps its rounded corners.

## Pick one of these instead

1. **Square the corners on the accented side.** Both corners of the side that
   carries the bar get radius 0: a left bar means
   `border-radius: 0 8px 8px 0`; a tab with a bottom indicator rounds only its
   top corners. Simplest choice for cards and list rows.
2. **Highlight the whole outline.** Recolor the full border, or draw an
   `outline` / ring (`box-shadow: 0 0 0 2px …`) around the box, and keep the
   radius. Best choice for focus (`:focus-visible` with `outline-offset`).
3. **Draw the bar as its own shape inside the box.** A pseudo-element or child
   element inset from the edge, clear of the curve (top and bottom inset at
   least the radius), with its own small radius. A tab underline is a separate
   bar under the label, not the tab's border.

Do not "fix" it by thickening the bar or shrinking the radius a little — the
curve is still there.

## Check

After styling a selected, active or focused state, render it and look at the
ends of the bar in a zoomed screenshot. A bar that curves or tapers at its
ends is the bug; fix it with one of the choices above before reporting the
design as done.
