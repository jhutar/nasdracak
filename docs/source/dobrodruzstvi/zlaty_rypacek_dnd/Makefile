# Build D&D adventure (Markdown -> PDF via pandoc + DND-5e-LaTeX-Template).
# Same pipeline as ../hlubinodul - see its README.md for installation and docs.

TEXMF := $(CURDIR)/texmf
PANDOC := pandoc
PANDOCFLAGS = --template template/dnd.latex --lua-filter filters/boxes.lua \
            --lua-filter filters/tables.lua --toc
# TEXINPUTS: pdflatex finds our template/*.sty (trailing ':' keeps system paths)
export TEXINPUTS = $(CURDIR)/template:

DEPS = template/dnd.latex template/dndboxes.sty template/dndczech.sty filters/boxes.lua

# All top-level *.md -> output/*.pdf (exclude non-book files)
ALLMD = $(filter-out README.md,$(wildcard *.md))
MDPDFS = $(patsubst %.md,output/%.pdf,$(ALLMD))
PRINTPDFS = $(patsubst %.md,output/print/%.pdf,$(ALLMD))

all: $(MDPDFS)

output/%.pdf: %.md $(DEPS)
	@echo "building $@ from $<"
	TEXMFHOME=$(TEXMF) $(PANDOC) $< $(PANDOCFLAGS) -o $@

# Printable version: same build with bg=print (ink-saving, no page backgrounds)
output/print/%.pdf: %.md $(DEPS)
	@mkdir -p output/print
	@echo "building printable $@ from $<"
	TEXMFHOME=$(TEXMF) $(PANDOC) $< $(PANDOCFLAGS) -V bg=print -o $@

print: $(PRINTPDFS)

# Rebuild the kpathsea index for the local texmf tree (speeds up package
# lookup; pdflatex falls back to directory walking without it)
index:
	TEXMFHOME=$(TEXMF) mktexlsr $(TEXMF)

clean:
	rm -f output/*.pdf output/print/*.pdf

.PHONY: all print index clean