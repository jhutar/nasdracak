#!/usr/bin/env bash
# new-card.sh — full card pipeline for one D&D 5e (2024) resource.
#
# Usage: cards/new-card.sh <collection>/<index>    e.g. spells/hunters-mark
#
# What it does:
#   1. Seeds cards/en-<target>.md and the EN override JSON (API fetch),
#      copies the EN override as the cs-CZ translation seed.
#   2. Runs the sandboxed Pi agent (~/Checkouts/agent-in-container/
#      run-pi-private.sh): translate EN -> cs-CZ override, add/finish the
#      description in both override files, and write 3 simple line-art
#      image prompts (one per line) to cards/en-<target>.prompt.txt.
#      Re-renders the card from the updated EN override afterwards.
#   3. Generates 3 images via ~/Checkouts/qwen-image/create_image.sh,
#      one sequential call per prompt line ->
#      cards/images/en-<collection>-<index>-N.png.
#   4. Deletes the prompt file.
#   5. Commits card + both override JSONs (images stay uncommitted).
#   6. Rebuilds all card PDFs via make -C cards/.
set -euo pipefail

if [ $# -ne 1 ]; then
  echo "usage: $0 <collection>/<index>  (e.g. spells/hunters-mark)" >&2
  exit 1
fi

TARGET="$1"
COLLECTION="${TARGET%%/*}"
INDEX="${TARGET##*/}"
if [ -z "$COLLECTION" ] || [ -z "$INDEX" ] || [ "$COLLECTION" = "$TARGET" ]; then
  echo "error: target must be collection/index, e.g. spells/hunters-mark" >&2
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DND_API="python3 $REPO_ROOT/tools/dnd5eapi.py"
PI_RUN="$HOME/Checkouts/agent-in-container/run-pi-private.sh"
IMG_GEN="$HOME/Checkouts/qwen-image/create_image.sh"

CARD="cards/en-$COLLECTION-$INDEX.md"
PROMPT_FILE="cards/en-$COLLECTION-$INDEX.prompt.txt"
EN_JSON="tools/dnd5eapi-overrides/en/$TARGET.json"
CS_JSON="tools/dnd5eapi-overrides/cs-CZ/$TARGET.json"

for tool in "$PI_RUN" "$IMG_GEN"; do
  if [ ! -x "$tool" ]; then
    echo "error: $tool not found or not executable" >&2
    exit 1
  fi
done

cd "$REPO_ROOT"

# 1. Seed: EN card + EN override from the API; CS override starts as a copy.
$DND_API get "$TARGET" --lang en --dump-override --output card > "$CARD"
mkdir -p "$(dirname "$CS_JSON")"
cp "$EN_JSON" "$CS_JSON"

# 2. Sandbox Pi agent: translate, descriptions, 3 image prompts.
PI_PROMPT=$(cat <<EOF
Hello Pi. Please do three jobs for the D&D resource $TARGET in this repository.

1. Translation. Read $EN_JSON and write a complete Czech translation to $CS_JSON. The Czech file must be a full resource object with the same JSON structure: translate every human-readable string (name, description paragraphs, any other prose), keep indices, urls and all numeric game data exactly as they are. Valid JSON, UTF-8.

2. Description. Make the description field in both override files a complete, vivid description of the resource. In the EN file, expand or improve the English description so it reads as finished prose while staying faithful to the game mechanics. In the CS file, write the Czech version of that description. Do not change any other game data.

3. Image prompts. Read tools/dnd-templating/docs/qwen-image-prompt-guide.md and write image-generation prompts for this resource into $PROMPT_FILE. Use the guide's "Variant - black-and-white line art (laser printing)" section: its style wording, its structure adjustments (skip LIGHTING and STYLE TEXTURE - never write about light, shadow, glow, tonal shading, cross-hatching or painterly texture, those words fill the image with dark areas), its quality suffix and its negative-prompt addition. Also follow the guide's core rules (natural prose, style first, concrete visuals instead of game mechanics, no negation words, explicit positions of every subject, under 200 words per prompt). Write exactly 3 clearly distinct variants (different scene, composition or viewpoint of the same subject). Each variant is a single line of prose with no line breaks inside it. The file must contain exactly 3 non-empty lines: one prompt per line, no numbering, no blank lines, no extra text.
EOF
)
"$PI_RUN" -p "$PI_PROMPT"

if [ ! -f "$PROMPT_FILE" ]; then
  echo "error: agent did not create $PROMPT_FILE" >&2
  exit 1
fi
prompt_count=$(grep -c '[^[:space:]]' "$PROMPT_FILE" || true)
if [ "$prompt_count" -ne 3 ]; then
  echo "error: $PROMPT_FILE must have exactly 3 non-empty prompt lines, got $prompt_count" >&2
  exit 1
fi

# Re-render the card from the updated EN override so it carries the new description.
$DND_API get "$TARGET" --lang en --output card > "$CARD"

# 3. Images: one sequential create_image.sh call per prompt line.
mkdir -p cards/images
i=0
while IFS= read -r line || [ -n "$line" ]; do
  [ -n "$line" ] || continue
  i=$((i + 1))
  "$IMG_GEN" "$line" "$CWD/cards/images/en-$COLLECTION-$INDEX-$i.png"
done < "$PROMPT_FILE"

# 4. Prompt file is scratch — drop it.
rm -f "$PROMPT_FILE"

# 5. Commit card + overrides only; images stay out of git.
git add "$CARD" "$EN_JSON" "$CS_JSON"
git commit -m "feat(cards): add en card and EN/CS overrides for $TARGET"

# 6. Rebuild the card PDFs.
make -C cards/