#!/bin/sh
# Fetch (or update) the shared DND-5e-LaTeX-Template clone into this directory
# and rebuild the kpathsea index. Run once after a fresh clone of this repo,
# then `git pull` here whenever the package itself is updated.
set -eu

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO=https://github.com/rpgtex/DND-5e-LaTeX-Template
CLONE="$HERE/DND-5e-LaTeX-Template"

if [ -d "$CLONE/.git" ]; then
    echo "updating $CLONE"
    git -C "$CLONE" pull --ff-only
else
    echo "cloning $REPO into $CLONE"
    git clone "$REPO" "$CLONE"
fi

# texmf/tex/latex/dnd is a symlink to the clone; kpathsea only needs a fresh
# index to find it faster. Without mktexlsr the build still works (the tree
# is walked instead), so a missing tool is not fatal.
if command -v mktexlsr >/dev/null 2>&1; then
    mktexlsr "$HERE/texmf"
else
    echo "mktexlsr not found - skipping index (pdflatex falls back to walking $HERE/texmf)"
fi