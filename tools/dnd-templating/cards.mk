# Shared build rules for A6 D&D cards (Markdown -> PDF).
# NEW pipeline, parallel to adventure.mk — that file (and everything the
# adventures use) is untouched. Included by a card directory's thin Makefile:
#
#   DND_TEMPLATING ?= $(CURDIR)/../../../../tools/dnd-templating
#   include $(DND_TEMPLATING)/cards.mk
#
# One card = one A6 PDF page. Every top-level *.md (minus README.md) becomes
# output/<name>.pdf. Requires pandoc + a TeX live with the dnd package
# (see README.md: setup.sh / the Fedora package list, same as adventures).

SHARED := $(if $(DND_TEMPLATING),$(DND_TEMPLATING),$(CURDIR)/../../../../tools/dnd-templating)
PANDOC ?= pandoc

# TEXINPUTS: pdflatex finds our template/*.sty (trailing ':' keeps system paths)
export TEXINPUTS = $(SHARED)/template:
# TEXMFHOME: kpathsea tree holding texmf/tex/latex/dnd -> the package clone
export TEXMFHOME = $(SHARED)/texmf

CARDFLAGS = --template $(SHARED)/template/card.latex \
            --lua-filter $(SHARED)/filters/boxes.lua \
            --lua-filter $(SHARED)/filters/cards.lua

DEPS = $(SHARED)/template/card.latex $(SHARED)/template/dndcards.sty \
       $(SHARED)/filters/cards.lua $(SHARED)/filters/boxes.lua

ALLMD = $(filter-out README.md,$(wildcard *.md))

all: $(patsubst %.md,output/%.pdf,$(ALLMD))

# Czech alias: build only the *-cz.md variants (adventure.mk convention)
# Czech variants: old `*-cz.md` suffix, the tool's `*-cs-<index>.md`, or
# the prefix convention used in this repo's cards/ (`cs-*.md` / `cz-*.md`,
# e.g. cs-spells-vicious-mockery.md).
CZMD = $(shell printf '%s\n' $(ALLMD) | grep -E -- '(-cs-|^cs-).*\.md|(-cz\.md|^cz-.*\.md)')
ifneq ($(strip $(CZMD)),)
cz: $(CZMD:%.md=output/%.pdf)
endif

output/%.pdf: %.md $(DEPS)
	@mkdir -p output
	@echo "building card $@ from $<"
	$(PANDOC) $< $(CARDFLAGS) -o $@

# Fetch/update the shared dnd package clone and rebuild the kpathsea index.
# The clone (DND-5e-LaTeX-Template/) is gitignored, so run this once per
# machine after a fresh checkout — same requirement as adventures.
setup index:
	$(SHARED)/setup.sh

clean:
	rm -rf output

.PHONY: all clean setup index cz
