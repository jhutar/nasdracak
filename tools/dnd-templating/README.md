# D&D adventure templating — shared Pandoc + LaTeX pipeline

Single home for everything an adventure in `docs/source/dobrodruzstvi/` needs
to build: the Pandoc template, the LaTeX box/Czech styles, the Lua filters,
the shared Makefile rules (`adventure.mk`) and the `dnd` package clone.

Adventures carry no copies — each one is a Markdown source plus a two-line
Makefile that includes `adventure.mk`. Fix a box style or a Czech string once,
here, and every adventure picks it up.

## Layout

```
tools/dnd-templating/
├── README.md                    # this file
├── adventure.mk                 # shared build rules, included by adventures
├── cards.mk                     # shared build rules for A6 cards (parallel pipeline)
├── setup.sh                     # fetch/update the dnd package clone + index
├── template/dnd.latex           # pandoc template (preamble: babel, dnd package)
├── template/dndboxes.sty        # squarebox (tcolorbox) + dnditem env
├── template/dndczech.sty        # \addto\captionsczech{...} Czech 5e strings
├── template/card.latex          # pandoc template for A6 cards (105x148mm, page border)
├── template/dndcards.sty        # DndSpell etc. card environments (cards only)
├── filters/boxes.lua            # single Lua filter, all divs -> LaTeX envs
├── filters/tables.lua           # Markdown tables -> DndTable
├── filters/cards.lua            # ::: dndspell ::: divs -> DndSpell env (cards only)
├── docs/prompt-cleanup-md.md    # reusable Markdown conversion prompt
├── texmf/tex/latex/dnd -> ../../../DND-5e-LaTeX-Template  # SYMLINK, package as-is
└── DND-5e-LaTeX-Template/       # clone, gitignored, created by setup.sh
```

The `dnd` package is used as-is, never copied or vendored:
`texmf/tex/latex/dnd` is a relative symlink into the clone, and builds run
pdflatex with `TEXMFHOME` pointing at `tools/dnd-templating/texmf`.

## Install dependencies (Fedora)

```sh
sudo dnf install inkscape pandoc-cli pdftk \
  texlive-collection-latexrecommended \
  texlive-collection-latexextra \
  texlive-collection-fontsrecommended \
  texlive-collection-fontsextra \
  texlive-collection-langczechslovak
```

`inkscape` converts `images/*.svg` to vector PDF (pdflatex cannot read SVG),
`pdftk` merges/rotates the book spines.

Then fetch the package clone once per machine:

```sh
tools/dnd-templating/setup.sh    # or: make setup from any adventure directory
```

## How to onboard a new adventure

1. Create the directory and write the adventure:

   ```sh
   mkdir -p docs/source/dobrodruzstvi/<adventure>/images
   $EDITOR docs/source/dobrodruzstvi/<adventure>/adventure.md
   ```

   Frontmatter is required (Pandoc passes it to the template):

   ```markdown
   ---
   title: "The Hollow Bell"
   author: "A 5e Adventure for Level 2 Characters"
   lang: english          # or: czech
   ---
   ```

2. Add the thin Makefile:

   ```make
   # Build <adventure> (Markdown -> PDF); shared rules in tools/dnd-templating/.
   DND_TEMPLATING ?= $(CURDIR)/../../../../tools/dnd-templating
   include $(DND_TEMPLATING)/adventure.mk
   ```

   Optional variables, set before the `include`:

   | Variable | Meaning |
   |---|---|
   | `EXCLUDE_MD` | top-level `*.md` not built (default `README.md`) |
   | `EXTRA_DEPS` | extra prerequisites for every PDF, e.g. `images/chapel-door.pdf` |

3. Build:

   ```sh
   cd docs/source/dobrodruzstvi/<adventure>
   make         # output/<file>.pdf for every top-level *.md
   make print   # output/print/<file>.pdf, ink-saving (no page backgrounds)
   ```

   Add a `.gitignore` with `output/`, `images/*.pdf`, `*.aux`, `*.log`,
   `*.toc`, `*.out`, and commit.

Existing adventures to copy from: `docs/source/dobrodruzstvi/hlubinodul/`
(several files, English + Czech, book spines),
`docs/source/dobrodruzstvi/zlaty_rypacek_dnd/` (single Czech file) and
`docs/source/dobrodruzstvi/pisen_na_rozcesti/` (single Czech one-shot).

## Build targets (from an adventure directory)

| Target | Result |
|---|---|
| `make` / `make all` | `output/<name>.pdf` for every top-level `*.md` (minus `EXCLUDE_MD`) |
| `make print` | same, with `-V bg=print` (no colored page backgrounds) |
| `make en` / `make cz` | `output/adventure.pdf` / `output/adventure-cz.pdf` (if `adventure-cz.md` exists) |
| `make books` | `output/books.pdf`, rotated `book-NN.svg` spines merged (if such SVGs exist) |
| `make setup` / `make index` | fetch/update the package clone, rebuild the kpathsea index |
| `make clean` | remove generated PDFs |

Single file, without make:

```sh
SHARED=tools/dnd-templating
TEXINPUTS="$PWD/$SHARED/template:" TEXMFHOME="$PWD/$SHARED/texmf" \
  pandoc adventure.md --template $SHARED/template/dnd.latex \
  --lua-filter $SHARED/filters/boxes.lua --lua-filter $SHARED/filters/tables.lua \
  --toc -o output/adventure.pdf
```

## Box syntax

```markdown
::: squarebox
**Box title**          <- first line fully bold = title
Visually distinct callout text.
:::

::: readaloud
Text the game master reads aloud.
:::

::: dnditem
Item Name              <- block 1 = name
Wondrous item, rare    <- block 2 = type/rarity
Description text.

::: readaloud            <- nested readaloud = compact in-box callout
Text the players hear when the item activates.
:::
:::

::: dndmonster         <- stat block from key: value lines
name: Skeleton Bellkeeper
type: Medium undead, neutral evil
armor_class: 12 (bone plating)
hit_points: 13 (2d8 + 2)
speed: 30 ft.
str: 10
dex: 12
con: 10
int: 6
wis: 8
cha: 5
saving_throws: Wisdom +1
skills: Perception +3
senses: darkvision 60 ft., passive Perception 9
languages: understands Common, but cannot speak
challenge: 1/4

---                        <- optional separator (blank lines around it)
**Actions**                <- fully bold line = statblock section header

**Rusty Scythe.** *Melee Weapon Attack.* +3 to hit.

::: readaloud            <- also works inside dndmonster
The skeleton raises its scythe and chimes.
:::
:::
```

A `::: readaloud` nested inside `dnditem` or `dndmonster` renders as a compact
`DndItemReadAloud` box (parchment bg, thin gold rule) instead of the full tan
`DndReadAloud` box, so the DM can spot player-readable text inside a stat
block without re-reading the whole description. Several segments per box are
allowed.

`dndmonster` keys: `name` (required), `type`, `armor_class`, `hit_points`,
`speed`, `str`, `dex`, `con`, `int`, `wis`, `cha`, `saving_throws`, `skills`,
`damage_immunities`, `damage_vulnerabilities`, `damage_resistances`,
`condition_immunities`, `senses`, `languages`, `challenge`.

## Images

Put SVGs in the adventure's `images/`. The Makefile converts them to vector
PDF with inkscape before building (pdflatex cannot read SVG). Reference the
`.pdf` path in Markdown, and list the generated PDF in `EXTRA_DEPS` if a
specific file must exist before the build.

## Languages

`lang: english` or `lang: czech` in frontmatter. Czech stat-block strings live
in `template/dndczech.sty` (standard Czech 5e terminology: Třída brnění, Bodky
života, Vyznání, ZP, hody odvahy…). Review the file if you translate
adventures — strings not listed there fall back to English.

## A6 cards (parallel pipeline)

One card = one A6 (105×148mm) PDF page with a gold/red page border.
Adventure files are untouched — this lives in new files only
(`template/card.latex`, `template/dndcards.sty`, `filters/cards.lua`,
`cards.mk`), and a card directory includes `cards.mk` instead of
`adventure.mk`:

```sh
cd cards
make        # output/vicious-mockery.pdf
```

Card source is a `::: dndspell :::` box (key: value metadata + markdown
body, same idea as `dndmonster`); the metadata becomes `\DndSpell*`
commands, the body stays real markdown. The spell card has a "how to roll it"
strip at the bottom (saving-throw ability + DC formula). Monsters work as-is:
reuse `::: dndmonster :::` with `boxes.lua` and get the same A6 page border.
Weapons/items = add a div handler in `cards.lua` + an env in `dndcards.sty`.
See `cards/README.md` for the full key reference.

## Printable variant

`make print` passes `-V bg=print` to pandoc; `template/dnd.latex` forwards it
to the dnd package as `bg=print` — identical layout minus the colored page
backgrounds, so it prints cheaply. Default `make` output keeps `bg=full`.

## Markdown cleanup prompt

`docs/prompt-cleanup-md.md` is a reusable prompt that converts a hand-written
adventure into the box syntax above (frontmatter, headings, escape cleanup,
`readaloud`/`squarebox`/`dndmonster` conversion, stat blocks). Point it at the
adventure file, then build with `make`.

## Attribution

Not all of this is original:

| Source | What is used | License |
|---|---|---|
| [rpgtex/DND-5e-LaTeX-Template](https://github.com/rpgtex/DND-5e-LaTeX-Template) | the entire visual theme (`dnd` package: fonts, colors, `DndMonster`, `DndReadAloud`, tables). | MIT |
| [dnd-tools](https://github.com/samuelbasweiler/dnd-tools) (fork lineage of the same template) | pandoc template structure (hyperref, image auto-scaling, `dnditem` idea) — rewritten, not copied | MIT |
| [daggerheart-template](https://github.com/jonathanlambertx/daggerheart-template) | `::: div` → box workflow, `squarebox` concept — re-themed for 5e | repo's license |

Original code in this directory: `template/dnd.latex`, `template/dndboxes.sty`,
`template/dndczech.sty`, `filters/boxes.lua`, `filters/tables.lua`,
`adventure.mk`, `setup.sh`. Adventure texts are original content of their own
adventure directories.