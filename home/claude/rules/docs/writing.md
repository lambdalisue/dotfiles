# Writing Documents

## Language

Write documents in Japanese. Write in English only where English is already
the main language, such as an open-source repository.

## Diagrams

Draw a figure with a ` ```mermaid ` block. When Mermaid cannot express it (a
screen mock-up, nested regions, a layout where position carries meaning), use
HTML and CSS in a ` ```html-embed ` block, which Arto and Zenn draw as a
figure. Scripts do not run there; use `light-dark(<light>, <dark>)` for
colours so that the figure follows the reader's theme.
