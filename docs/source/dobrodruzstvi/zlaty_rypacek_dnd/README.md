# Zlatý rypáček — D&D 5e adventure, Markdown → PDF

Czech kids' adventure built with the same pipeline as `../hlubinodul`:
Pandoc + the [rpgtex/DND-5e-LaTeX-Template](https://github.com/rpgtex/DND-5e-LaTeX-Template)
package. Read `../hlubinodul/README.md` for the full box-syntax reference and
dependency installation (Fedora: `dnf install inkscape pandoc-cli texlive-*`);
`docs/prompt-cleanup-md.md` holds the Markdown cleanup prompt.

## Build

```sh
make        # output/adventure.pdf (screen version, full backgrounds)
make print  # output/print/adventure.pdf (ink-saving, no backgrounds)
make index  # rebuild kpathsea index for the local texmf (once, speeds builds)
```

Single file (run from this directory):

```sh
TEXINPUTS="$PWD/template:" TEXMFHOME="$PWD/texmf" pandoc adventure.md \
  --template template/dnd.latex --lua-filter filters/boxes.lua \
  --lua-filter filters/tables.lua --toc -o output/adventure.pdf
```

## dnd package

`texmf/tex/latex/dnd` is a symlink to the clone at
`../../hlubinodul/tools/DND-5e-LaTeX-Template` (gitignored there, not part of
this repo). `git pull` in the clone → build picks it up. If hlubinodul ever
goes away, clone the template here instead:

```sh
git clone https://github.com/rpgtex/DND-5e-LaTeX-Template tools/DND-5e-LaTeX-Template
ln -s ../../../tools/DND-5e-LaTeX-Template texmf/tex/latex/dnd
```

## Printable version

`make print` passes `-V bg=print` to pandoc; `template/dnd.latex` forwards it
to the dnd package as `bg=print` — identical layout minus the colored page
backgrounds, so it prints cheaply. Default `make` output keeps `bg=full`.

## Attribution

Not all of this is original:

| Source | What is used | License |
|---|---|---|
| [rpgtex/DND-5e-LaTeX-Template](https://github.com/rpgtex/DND-5e-LaTeX-Template) | the entire visual theme (`dnd` package: fonts, colors, `DndMonster`, `DndReadAloud`, tables). | MIT |
| [dnd-tools](https://github.com/samuelbasweiler/dnd-tools) | pandoc template structure (hyperref, image auto-scaling, `dnditem` idea) — rewritten, not copied | MIT |
| [daggerheart-template](https://github.com/jonathanlambertx/daggerheart-template) | `::: div` → box workflow, `squarebox` concept — re-themed for 5e | repo's license |

Adventure text: original Czech content, converted from
`../zlaty_rypacek/index.rst`.