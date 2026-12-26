#!/usr/bin/env bash
# new-card.sh — full card pipeline for one D&D 5e (2024) resource.
#
# Usage: cards/new-card.sh <collection>/<index>    e.g. spells/hunters-mark
#
# Every stage is skipped when its output already exists, so the script is
# safe to re-run and can resume after a partial run:
#   1. Seeds the EN override JSON (API fetch) and copies it as the cs-CZ
#      translation seed. Skipped if the EN override JSON exists.
#   2. Runs the sandboxed Pi agent (~/Checkouts/agent-in-container/
#      run-pi-private.sh): translate EN -> cs-CZ override, add/finish the
#      description in both override files, and write 3 simple line-art
#      image prompts (one per line) to cards/images/en-<collection>-<index>.prompt.txt.
#      Skipped if the prompt file exists.
#   3. Renders cards/en-<collection>-<index>.md and
#      cards/cs-<collection>-<index>.md from the overrides.
#      Skipped if the respective card MD exists.
#   4. Generates missing images via ~/Checkouts/qwen-image/create_image.sh,
#      one sequential call per prompt line ->
#      cards/images/en-<collection>-<index>-N.png. Each image is skipped
#      if the PNG already exists.
#   5. Commits cards + both override JSONs + prompt file (images stay uncommitted).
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

EN_CARD="cards/en-$COLLECTION-$INDEX.md"
CS_CARD="cards/cs-$COLLECTION-$INDEX.md"
PROMPT_FILE="cards/images/en-$COLLECTION-$INDEX.prompt.txt"
EN_JSON="tools/dnd5eapi-overrides/en/$TARGET.json"
CS_JSON="tools/dnd5eapi-overrides/cs-CZ/$TARGET.json"

if [ ! -f "$PROMPT_FILE" ] && [ ! -x "$PI_RUN" ]; then
  echo "error: $PI_RUN not found or not executable" >&2
  exit 1
fi

cd "$REPO_ROOT"
mkdir -p cards/images

# 1. Seed: EN override from the API; CS override starts as a copy.
if [ -f "$EN_JSON" ]; then
  echo "skip: $EN_JSON already exists"
else
  # --dump-override writes the EN override JSON itself; card output not needed here.
  $DND_API get "$TARGET" --lang en --dump-override --output card > /dev/null
fi
if [ -f "$CS_JSON" ]; then
  echo "skip: $CS_JSON already exists"
else
  cp "$EN_JSON" "$CS_JSON"   # No cs-CZ translation in DnD 5e API servie
fi

# 2. Sandbox Pi agent: translate, descriptions, 3 image prompts.
if [ -f "$PROMPT_FILE" ]; then
  echo "skip: $PROMPT_FILE already exists"
else
  PI_PROMPT=$(cat <<EOF
Hello Pi. Please do four jobs for the D&D resource $TARGET in this repository.

1. If you are working on a spell, add how to roll instructions: Review the \`roll\` field in both English $EN_JSON and Czech $CS_JSON override files (already seeded by the renderer: a generated hint, \`TODO\` where wording needs curation, empty string where no roll is needed).
   - Main goal of this field to give a newbie player simple cookbook on how to use the spell in a game.
   - If the spell does not have any mechanics that need player or DM to roll something, keep \`roll\` field value empty in both files — the card then shows no "how to roll" strip.
   - Replace \`TODO\` with a proper English "How to roll" hint in $EN_JSON and its Czech translation in $CS_JSON.
   - Double-check generated non-empty hints if it matches spell description.
   - English wording conventions: \`Target rolls a saving throw on {ABILITY} against your DC: 8 + Spellcasting Ability Modifier + Proficiency Bonus\` and \`Make a {ranged|melee} spell attack against the target with 1d20 + Spellcasting Ability Modifier + Proficiency Bonus\`. Czech wording must follow the existing overrides' convention (see roll fields in tools/dnd5eapi-overrides/cs-CZ/spells/*.json): \`Cíl hází záchranný hod na {ABILITY} proti tvému DC: 8 + Modifikátor sesílací vlastnosti + Bonus za zdatnost\` ans \`Útoč na {blízko|dálku} s tvým sesílacím útočným bonusem 1d20 + Modifikátor sesílací vlastnosti + Bonus za zdatnost\`.
   - Czech ability abbreviation (SÍL/OBR/ODL/INT/MOU/CHA) matching the EN ability code (STR/DEX/CON/INT/WIS/CHA).

2. Translation. Read English $EN_JSON file and read a complete Czech translation to $CS_JSON. The Czech file must be a full resource object with the same JSON structure: translate every human-readable string (name, description, roll fields, any other prose), keep indices, urls and all numeric game data exactly as they are. Valid JSON, UTF-8.

3. Description. Make the description field in both override files a complete, vivid description of the resource. In the EN file, expand or improve the English description so it reads as finished prose while staying faithful to the game mechanics. In the CS file, write the Czech version of that description. Do not change any other game data.

4. Image prompts. Read tools/dnd-templating/docs/qwen-image-prompt-guide.md and write image-generation prompts for this resource into $PROMPT_FILE. Use the guide's "Variant - black-and-white line art (laser printing)" section: its style wording, its structure adjustments (light hatching and sparse shading are allowed and welcome for depth, but never write about dramatic lighting, heavy shadows, glow, solid black areas or painterly texture, those words fill the image with large dark areas), its quality suffix and its negative-prompt addition. Also follow the guide's core rules (natural prose, style first, concrete visuals instead of game mechanics, no negation words, explicit positions of every subject, under 200 words per prompt). Write exactly 3 clearly distinct variants (different scene, different DnD races if people are part of the image, different composition or viewpoint for this same topic). Each variant is a single line of prose with no line breaks inside it. The file must contain exactly 3 non-empty lines: one prompt per line, no numbering, no blank lines, no extra text.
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
fi

# 3. Render the card MDs from the overrides (carry the final description).
if [ -f "$EN_CARD" ]; then
  echo "skip: $EN_CARD already exists"
else
  $DND_API get "$TARGET" --lang en --output card > "$EN_CARD"
fi

if [ -f "$CS_CARD" ]; then
  echo "skip: $CS_CARD already exists"
else
  $DND_API get "$TARGET" --lang cs --output card > "$CS_CARD"
fi

# 4. Images: one sequential create_image.sh call per prompt line.
i=0
while IFS= read -r line || [ -n "$line" ]; do
  [ -n "$line" ] || continue
  i=$((i + 1))
  IMG="cards/images/en-$COLLECTION-$INDEX-$i.png"
  if [ -f "$IMG" ]; then
    echo "skip: $IMG already exists"
  else
    if [ ! -x "$IMG_GEN" ]; then
      echo "error: $IMG_GEN not found or not executable" >&2
      exit 1
    fi
    "$IMG_GEN" "$line" "$REPO_ROOT/$IMG"
  fi
done < "$PROMPT_FILE"

# 5. Commit cards + overrides + prompt file; images stay out of git.
git add "$EN_CARD" "$CS_CARD" "$EN_JSON" "$CS_JSON" "$PROMPT_FILE"
if git diff --cached --quiet; then
  echo "skip: nothing to commit"
else
  git commit -m "feat(cards): add EN/CS cards, overrides and image prompts for $TARGET"
fi

# 6. Rebuild the card PDFs.
make -C cards/