# Hlubinodul — D&D 5e adventures, Markdown → PDF

Write adventures in Markdown, build D&D 5e-styled PDFs with Pandoc + the
[rpgtex/DND-5e-LaTeX-Template](https://github.com/rpgtex/DND-5e-LaTeX-Template)
package. English and Czech supported (`lang:` frontmatter).

The pipeline itself is shared: templates, Lua filters, LaTeX styles, the `dnd`
package clone and the build rules live in
[`tools/dnd-templating/`](../../../../../tools/dnd-templating/README.md) —
install steps, box syntax reference and attribution are documented there.
This directory only holds the adventure text, its images and the thin
`Makefile`.

## Build

```sh
make setup  # once per machine: fetch the dnd package clone
make        # output/*.pdf for every adventure file
make en     # output/adventure.pdf (english)
make cz     # output/adventure-cz.pdf (czech)
make print  # output/print/*.pdf (ink-saving, no page backgrounds)
make books  # output/books.pdf (rotated book-NN.svg spines merged)
make index  # rebuild kpathsea index for the shared texmf (speeds builds)
```

## This adventure

- `adventure.md` (English) + `adventure-cz.md` (Czech), chapter files
  `1-*.md`, `2-overview.md`
- `openends.md` — DM notes, not built (excluded via `EXCLUDE_MD`)
- `images/chapel-door.svg` — converted to PDF before the build
  (`EXTRA_DEPS`), plus `book-NN.svg` spines for `make books`
- `docs/` — helper prompts and design notes for this adventure

## Attribution

See the [attribution table](../../../../../tools/dnd-templating/README.md#attribution)
in the shared README. Adventure text: original content.