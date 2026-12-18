# Píseň na rozcestí — D&D 5e adventure, Markdown → PDF

Czech one-shot for a single 1st level bard, built with the shared
Pandoc + [rpgtex/DND-5e-LaTeX-Template](https://github.com/rpgtex/DND-5e-LaTeX-Template)
pipeline. Everything reusable — dependency install, templates, Lua filters,
LaTeX box/Czech styles, the `dnd` package clone, box-syntax reference and
attribution — lives in
[`tools/dnd-templating/`](../../../../../tools/dnd-templating/README.md).
This directory only holds the adventure text and the thin `Makefile`.

## Build

```sh
make setup  # once per machine: fetch the dnd package clone
make        # output/adventure.pdf (screen version, full backgrounds)
make print  # output/print/adventure.pdf (ink-saving, no backgrounds)
make index  # rebuild kpathsea index for the shared texmf (speeds builds)
```

Adventure text: original Czech content. Attribution:
[shared README](../../../../../tools/dnd-templating/README.md#attribution).
