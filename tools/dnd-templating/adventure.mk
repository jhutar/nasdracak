# Shared build rules for D&D 5e adventures: Markdown -> PDF via pandoc +
# the DND-5e-LaTeX-Template package. Included by each adventure's thin
# Makefile (docs/source/dobrodruzstvi/<adventure>/Makefile), which sets
# adventure-specific variables before including it:
#
#   DND_TEMPLATING  path to this directory (default: repo-relative guess)
#   EXCLUDE_MD      top-level *.md not built (default: README.md)
#   EXTRA_DEPS      extra prerequisites for every PDF (e.g. images/foo.pdf)
#
# See README.md in this directory for the full pipeline documentation.

SHARED := $(if $(DND_TEMPLATING),$(DND_TEMPLATING),$(CURDIR)/../../../../tools/dnd-templating)
PANDOC := pandoc
# Adventures may override the default exclusion list before including this file
EXCLUDE_MD ?= README.md

# TEXINPUTS: pdflatex finds our template/*.sty (trailing ':' keeps system paths)
export TEXINPUTS = $(SHARED)/template:
# TEXMFHOME: kpathsea tree holding texmf/tex/latex/dnd -> the package clone
export TEXMFHOME = $(SHARED)/texmf

PANDOCFLAGS = --template $(SHARED)/template/dnd.latex \
              --lua-filter $(SHARED)/filters/boxes.lua \
              --lua-filter $(SHARED)/filters/tables.lua --toc

DEPS = $(SHARED)/template/dnd.latex $(SHARED)/template/dndboxes.sty \
       $(SHARED)/template/dndczech.sty $(SHARED)/filters/boxes.lua \
       $(SHARED)/filters/tables.lua $(EXTRA_DEPS)

# All top-level *.md -> output/*.pdf (minus EXCLUDE_MD)
ALLMD = $(filter-out $(EXCLUDE_MD),$(wildcard *.md))

all: $(patsubst %.md,output/%.pdf,$(ALLMD))

output/%.pdf: %.md $(DEPS)
	@mkdir -p output
	@echo "building $@ from $<"
	$(PANDOC) $< $(PANDOCFLAGS) -o $@

# Printable version: same build with bg=print (ink-saving, no page backgrounds)
output/print/%.pdf: %.md $(DEPS)
	@mkdir -p output/print
	@echo "building printable $@ from $<"
	$(PANDOC) $< $(PANDOCFLAGS) -V bg=print -o $@

print: $(patsubst %.md,output/print/%.pdf,$(ALLMD))

# English / Czech aliases, only for adventures shipping adventure-cz.md
ifneq ($(wildcard adventure-cz.md),)
en: output/adventure.pdf
cz: output/adventure-cz.pdf
endif

# book-*.svg -> output/books/<n>.pdf (rotated 90 CW) -> merged output/books.pdf
BOOKSVGS = $(wildcard book-[0-9][0-9].svg)
ifneq ($(BOOKSVGS),)
output/books.pdf: $(patsubst book-%.svg,output/books/%.pdf,$(BOOKSVGS))
	pdftk $^ cat output $@

output/books/%.pdf: book-%.svg
	@mkdir -p output/books
	inkscape --batch-process --export-area-page --export-dpi=600 \
	  --export-pdf-version=1.5 --export-overwrite --export-type=pdf \
	  --export-filename=output/books/.unrot-$*.pdf $<
	pdftk output/books/.unrot-$*.pdf cat 1right output $@
	rm -f output/books/.unrot-$*.pdf

books: output/books.pdf
endif

# SVG -> vector PDF (pdflatex cannot read SVG directly)
images/%.pdf: images/%.svg
	inkscape $< -o $@

# Fetch/update the shared dnd package clone and rebuild the kpathsea index
# (run once after a fresh clone; without the index pdflatex just walks the tree)
setup index:
	$(SHARED)/setup.sh

clean:
	rm -f output/*.pdf output/print/*.pdf output/books/*.pdf \
	      output/books/.unrot-*.pdf images/*.pdf

.PHONY: all print en cz books setup index clean