# dnd5eapi tool — D&D 5e (2024) API → stat-block Markdown

Generator for `::: dndmonster :::` / `::: dnditem :::` (adventures,
`filters/boxes.lua`) and `::: dndweapon :::` / `::: dndspell :::` (cards,
`filters/cards.lua`) blocks. Fetches one resource from the
[D&D 5e SRD API](https://www.dnd5eapi.co) (2024 edition) and emits Markdown
matching the repo's filter pipelines. Written so a monster/item/spell/weapon
can be **translated by hand** via an override file.

**Status:** implemented in `tools/dnd5eapi.py`.

## Goals

- stdlib only (`argparse`, `urllib.request`, `json`, `pathlib`) — no deps.
- One resource per run.
- `search` finds index stubs by name substring, so any resource is reachable
  without knowing its index upfront.
- Output the box to **stdout** (paste into `.md`). `--output dndmd` is the
  format selector; `card` wraps it in frontmatter for a standalone card file.
- PHB-2024 formatting, not the first-draft style in `adventure.md`.

## CLI

Two subcommands: `get` (fetch + render one resource) and `search` (find index
stubs by name). The subcommand is **required** — the old bare-target form is
gone.

### get

Path-style target, split on the first `/` → `collection` + `index`:

```
dnd5eapi.py get monsters/giant-badger            [--dump-override] [--output dndmd|card] [--lang cs-CZ]
dnd5eapi.py get magic-items/vorpal-sword         [--dump-override] [--output dndmd|card] [--lang cs-CZ]
dnd5eapi.py get equipment/shortsword             [--dump-override] [--output dndmd|card] [--lang cs-CZ]
dnd5eapi.py get spells/vicious-mockery           [--dump-override] [--output dndmd|card] [--lang cs-CZ]
```

- `collection` aligns with the API resource group (`monsters`, `magic-items`,
  `equipment`, `spells`); it also selects the renderer.
- `index` is the API index (canonical; matches the override filename).
- Renderer chosen from a small **registry** `{collection: render_fn}` so
  "more" later = add an entry. Unknown collection → error.
- `--dump-override` writes the fetched JSON to the override path (see below).
- `--lang` default `cs-CZ` (API has no `cs-CZ` yet → falls back to `en`; the
  point is to translate that dump by hand, possibly contribute back later).
- `--output` default `dndmd` (box only, paste into `.md`). `card` = the same
  box wrapped in YAML frontmatter (`title:` from the resource name, `lang:`
  mapped `cs*→czech`/`en*→english`) — a standalone card file, e.g.
  `cards/weapon-en-short-sword.md`.

### search

```
dnd5eapi.py search hunter
```

Fetches the index of all four collections (`monsters`, `magic-items`,
`equipment`, `spells` — registry order) and prints one `collection/index` line
per resource whose **name** contains the query as a case-insensitive substring.
The bare target is copy-pasteable straight into `get`. No matches → silent,
exit 0.

```
$ dnd5eapi.py search hunter
monsters/hunter-shark
spells/hunters-mark
```

## API (2024)

- Base URL `https://www.dnd5eapi.co/api/2024/` (version fixed constant `2024`).
- `GET {base}{collection}/{index}?lang={lang}`, `Accept: application/json`.
- `GET {base}{collection}` returns the full index
  `{count, results: [{index, name, url}, …]}` — what `search` filters locally
  (the API's own `?name=` filter is undocumented for these endpoints).
- Open API, no auth. `orc` 404s in 2024 (different roster); real indices are
  e.g. `giant-badger`, `adult-black-dragon`.

## Overrides (the translation workflow)

Full-replace: the override file **is** the resource object in the exact shape
the API would return. Rendered identically to a live fetch.

- Path: `tools/dnd5eapi-overrides/<lang>/<collection>/<index>.json`
  (lang lives in the path; default run → `…/cs-CZ/monsters/giant-badger.json`).
- **Anchored to the script**: `Path(__file__).resolve().parent /
  "dnd5eapi-overrides"`. Same dir no matter the CWD
  (`../../../../tools/dnd5eapi.py …` still hits it).
- Repo structure mirrors the API (`monsters/`, `magic-items/`, …) under the
  lang dir; add subdirs freely.

Read/write rules:

- Every run checks the override first. Present → load + render, **no network**.
  Absent → fetch from API.
- `--dump-override` → write the **raw fetched JSON** to the override path
  (create parent dirs). Overwrites an existing file silently.
- So: `--dump-override` once to seed a file, edit/translate it, and every later
  run of that index reads the edited copy.

## Workflow recipes

Make a translated card (e.g. a Czech spell):

```sh
python3 tools/dnd5eapi.py get spells/vicious-mockery --lang cs-CZ --dump-override
# edit tools/dnd5eapi-overrides/cs-CZ/spells/vicious-mockery.json:
#   translate name, casting_time ("1 akce"), damage ("1d4 psychické"),
#   roll, school, description[] (each element = one body paragraph)
python3 tools/dnd5eapi.py get spells/vicious-mockery --lang cs-CZ --output card \
  > cards/spell-cs-vicious-mockery.md
```

File naming: `<kind>-<lang>-<index>.md` (e.g. `spell-en-vicious-mockery.md`,
`weapon-cs-short-sword.md`). The `<lang>` part is what selects Czech **card
chrome** in the cards pipeline (`*-cz.md` or `*-cs-*.md` → Czech labels) —
the frontmatter `lang:` alone is not enough. Validate without TeX:
`pandoc card.md --template tools/dnd-templating/template/card.latex
--lua-filter tools/dnd-templating/filters/boxes.lua --lua-filter
tools/dnd-templating/filters/cards.lua -o /tmp/x.tex`, then grep the
`\DndCard*` / `\DndHowToRoll` lines.

## Gotchas (learned the hard way)

- **Blank line before `---`**: the keys → body separator is `\n\n---\n\n`.
  Without it, pandoc (smart typography) turns `---` into an em dash inside
  the key paragraph and the body is never parsed — silent data loss. The
  renderers emit it correctly; keep it when hand-editing.
- **2024 values differ from the 2014-era cards**: `casting_time` `Action` vs
  `1 action`; spell damage scaling (2024 `1d6` at level 1 vs 2014 `1d4`);
  weapon costs (2024 shortsword `10 gp` vs `2 gp`); 2024 monster roster
  (`orc` 404s). The override DB pins the card wording; the raw API is only
  the seed.
- **Damage types are data**: shortsword is *piercing*, not slashing — copy
  `damage_type.name`, don't assume.
- **Czech dice notation in this repo is `d`, not `k`**: `1d6`, `1d4` (matches
  the dnd package stat blocks and `dndczech.sty`).
- Override `description` strings may contain markdown (`*italics*`) — they
  render as the card body.
- `--dump-override` overwrites silently; an existing override wins over the
  network — always edit the JSON, never the rendered output.

## Output: `dndmd`

### `dnditem` (`magic-items/*`)

- line 1 = `name`
- line 2 = `desc[0]` + `", " + rarity.name.lower()` + ` (requires attunement)`
  if `attunement` is true. In 2024 rarity and attunement are **separate
  fields**, not baked into `desc[0]`.
- rest = body prose. API: `desc[1:]`, each element its own paragraph (blank
  line between). Override: a `description` list replaces `desc[1:]`.

### `dndmonster` (`monsters/*`)

Emits the key block (one paragraph, no blank lines between keys), a `---`
separator, then the body. Only present keys are emitted; all six abilities are
always emitted. Key order below (render order in `boxes.lua` is fixed anyway).

Key mapping from the 2024 JSON:

| key | source / rule |
|---|---|
| `name` | `name` |
| `type` | `f"{size} {Type}, {Alignment}"` — Title-case `type` and each alignment word. **No subtype** in 2024. e.g. `Medium Beast, Unaligned`, `Huge Dragon, Chaotic Evil` |
| `armor_class` | single: `value` if `armor` empty else `f"{value} ({', '.join(armor names)})"`. Multiple `armor_class` entries joined ` or `. e.g. `13`, `15 (leather armor, shield)` |
| `hit_points` | `f"{hit_points} ({hit_points_roll})"` — 2024 roll already spaced (`2d8 + 6`); if roll has no modifier, `f"{hit_points} ({hit_points_roll})"` still fine |
| `speed` | order walk/fly/swim/burrow/climb; `walk` unlabeled, others `f"{k} {v}"`, joined `", "`. e.g. `30 ft., burrow 10 ft.` |
| `str`…`cha` | `strength/dexterity/constitution/intelligence/wisdom/charisma` raw scores |
| `saving_throws` | from `proficiencies` where `proficiency.name` starts `Saving Throw: ` → `f"{ABBR} +{value}"`, joined `", "`. e.g. `DEX +7, CON +10` |
| `skills` | from `proficiencies` where name starts `Skill: ` → `f"{name} +{value}"`, joined `", "`. e.g. `Perception +3` |
| `damage_immunities` / `damage_vulnerabilities` / `damage_resistances` / `condition_immunities` | list joined `", "` (lowercase) |
| `senses` | order darkvision/blindsight/tremorsense/truesight/passive_perception; `passive_perception` → `passive Perception N`; others `f"{k} {v}"`; joined `", "`. e.g. `darkvision 60 ft., passive Perception 13` |
| `languages` | `languages` verbatim, but exact string `None` → `—` (em dash) |
| `challenge` | from `challenge_rating`; fraction: `0.25→1/4`, `0.5→1/2`, `0.75→3/4`, integer → `n` (`14`, `1`, `0`); other decimals → fall back to trimmed decimal |
| `description` | optional override-only list (the API has no prose field); each element renders as a leading body paragraph right after `---` |

Ability abbreviations for `saving_throws`: `str dex con int wis cha` →
`STR DEX CON INT WIS CHA`.

### Body + auto-style

Section order (PHB), a `**Header**` paragraph only for non-empty sections:

1. `special_abilities` — **no header**, each `**Name.** <styled desc>`
2. `**Actions**` → `actions`
3. `**Bonus Actions**` → `bonus_actions`
4. `**Reactions**` → `reactions`
5. `**Legendary Actions**` → `legendary_actions`

`boxes.lua` turns any fully-bold paragraph into a `\DndMonsterSection` header,
so section titles are bare `**…**` lines; trait/action lines carry trailing
text and stay normal paragraphs.

Each entry = `**{name}.** {styled_desc}`. `styled_desc` (light, regex-based):

- leading attack phrase → italic, trailing `:` → `.`:
  `Melee Attack Roll`, `Ranged Attack Roll`, `Melee Weapon Attack`,
  `Ranged Weapon Attack`
- leading saving-throw phrase → italic, trailing `:` → `.`:
  `<Abil> Saving Throw` (e.g. `Dexterity Saving Throw`)
- `Hit` (word, at start or after whitespace, `:` → `.`) → **italic** `*Hit.*`

Nested `actions[].actions` / `attacks` / `action_options` are data-only refs —
**not** rendered. Only top-level entries with a name + desc.

## Samples (expected output)

`dnd5eapi.py get monsters/giant-badger`

```
::: dndmonster
name: Giant Badger
type: Medium Beast, Unaligned
armor_class: 13
hit_points: 15 (2d8 + 6)
speed: 30 ft., burrow 10 ft.
str: 13
dex: 10
con: 17
int: 2
wis: 12
cha: 5
skills: Perception +3
damage_resistances: poison
senses: darkvision 60 ft., passive Perception 13
languages: —
challenge: 1/4

---

**Actions**

**Bite.** *Melee Attack Roll.* +3, reach 5 ft. *Hit.* 6 (2d4 + 1) Piercing damage.
:::
```

`dnd5eapi.py get magic-items/vorpal-sword`

```
::: dnditem
Vorpal Sword
Weapon (Glaive, Greatsword, Longsword, or Scimitar), legendary (requires attunement)
You gain a +3 bonus to attack rolls and damage rolls made with this magic weapon. In addition, the weapon ignores Resistance to Slashing damage.

When you use this weapon to attack a creature that has at least one head and roll a 20 on the d20 for the attack roll, you cut off one of the creature's heads. …
:::
```

### `dndweapon` (`equipment/*`)

2024 weapons live in the `equipment` collection (`weapons/shortsword` is not an
API group). Emits a `::: dndweapon` box for the **cards** pipeline
(`filters/cards.lua`): key block one key per line, then optional `---` + body.

Key mapping from the 2024 JSON:

| key | source / rule |
|---|---|
| `name` | `name` |
| `type` | most specific `equipment_categories` name (longest), lowercased + singularized. e.g. `Martial Melee Weapons` → `Martial melee weapon` |
| `cost` | `f"{cost.quantity} {cost.unit}"` (unit `gp`) |
| `damage` | `f"{damage.damage_dice} {damage.damage_type.name.lower()}"` e.g. `1d6 piercing` |
| `weight` | `f"{weight} lb"` |
| `properties` | `properties[].name` joined `", "` (API names are already capitalized: `Finesse, Light`) |
| `range` | `range.normal ft.` (melee: `5 ft.`); `normal/long ft.` when `range.long` present (ranged: `150/600 ft.`) |
| `mastery` | `mastery.name` (2024 Weapon Mastery, e.g. `Vex`) |
| `roll` | generated practical hint: `You attack with 1d20 + {mod} Modifier + Proficiency Bonus (if proficient with this weapon) against the target's Armor Class; on a hit you deal damage {dice} + {mod} Modifier`. `mod` = `Strength or Dexterity` (finesse) / `Strength` (other melee) / `Dexterity` (ranged) |

Body: 2024 weapons ship with empty `description`/`notes` → no body is emitted.
To add one, `--dump-override` once, then fill `description` (list of strings,
**each element = one card-body paragraph**, markdown allowed) and/or `notes` in
the override — every later run renders them after the `---` separator. `craft`, `utilize` exist in the API but have no card key → not
emitted.

`dnd5eapi.py get equipment/shortsword`

```
::: dndweapon
name: Shortsword
type: Martial melee weapon
cost: 10 gp
damage: 1d6 piercing
weight: 2 lb
properties: Finesse, Light
range: 5 ft.
mastery: Vex
roll: You attack with 1d20 + Strength or Dexterity Modifier + Proficiency Bonus (if proficient with this weapon) against the target's Armor Class; on a hit you deal damage 1d6 + Strength or Dexterity Modifier
:::
```

### `dndspell` (`spells/*`)

Emits a `::: dndspell` box for the **cards** pipeline. Display strings are
curated, so the override may give scalar fields as final strings instead of
API objects: `damage` (e.g. `1d4 psychic`), `school` (name), `components`
(`V, S`). Missing `roll` falls back to a generated hint from `dc` / `attack_type`
(`Target rolls a saving throw on {ABILITY} against your DC: 8 + …` for save
spells, `Make a {ranged|melee} spell attack against the target with 1d20 + Spellcasting
Ability Modifier + Proficiency Bonus` for attack spells); a spell with both uses
`TODO` until curated, and an override
`"roll": ""` hides the strip.

Key mapping from the 2024 JSON + override notes:

| key | source / rule |
|---|---|
| `name` | `name` |
| `level` | raw (0 → card *Cantrip*) |
| `school` | `school.name` (or string override) |
| `casting_time` | verbatim — 2024 API says `Action`, the 2014-derived cards use `1 action`; set in override |
| `range` / `duration` | verbatim |
| `components` | list joined `", "` (or string override) |
| `concentration` / `ritual` | bool → `true`/`false` |
| `damage` | string override verbatim, else `damage_at_(character|slot)_level.1 + damage_type.name.lower()` |
| `roll` | string override verbatim (`""` hides the strip), else generated from `dc`/`attack_type`, else `TODO` when curation is needed |
| `description` | body after `---`; list = one paragraph per element, single string = one paragraph |

`dnd5eapi.py get spells/vicious-mockery`

```
::: dndspell
name: Vicious Mockery
level: 0
school: Enchantment
casting_time: 1 action
range: 60 feet
components: V
duration: Instantaneous
concentration: false
ritual: false
damage: 1d4 psychic
roll: Target rolls a saving throw on WIS against your DC: 8 + Spellcasting Ability Modifier + Proficiency Bonus

---

You unleash a string of insults laced with subtle enchantments at a creature you can see within range. If the target can hear you (though it need not understand you), it must succeed on a Wisdom saving throw or take 1d4 psychic damage and have disadvantage on the next attack roll it makes before the end of its next turn.

*The damage increases by 1d4 when you reach 5th level (2d4), 11th level (3d4), and 17th level (4d4).*
:::
```

### Override escape hatches

Card renderers prefer curated override strings over derived ones: `equipment`
honors a string `type`, `roll` and `weight` (e.g. `1 kg`) — otherwise `type`
is derived from categories, `roll` generated from the attack template,
`weight` gets `lb`. `spells` honors string `damage`, `school`, `components`,
`roll`. Omit/empty out `range`/`mastery` to drop those lines (e.g.
pre-2024-style cards).

## 2024 schema notes (vs 2014)

- `armor_class` = `[{value, armor: []}]`, **no `type` field** → cannot tell
  natural/unarmored vs armor from the API; when `armor` is empty emit just the
  number (PHB "natural armor" detail, if wanted, is an override edit).
- **no `subtype`** field at all.
- `hit_points_roll` already spaced (`2d8 + 6`).
- Attack phrasing is `Melee/Ranged Attack Roll:` (2014 was `…Weapon Attack:
  to hit`).
- New top-level `bonus_actions`.
- Items: `rarity` + `attunement` are separate fields; `desc[0]` is only the
  type descriptor.

## Not doing (yet)

- No GraphQL, no batch/multi-index, no `--version`
  flag (2024 hardcoded), no other collections beyond `monsters` +
  `magic-items` + `equipment` + `spells`.
- Output to stdout only (no `--file`).
- Auto-style is intentionally light; anything the regex misses is fixed by
  editing the override.
