# A6 D&D cards — example

One card = one A6 (105×148mm) PDF page, drawn with a gold/red page border.
The build is a **separate pipeline** from the adventures (`adventure.mk`,
`template/dnd.latex`, … are untouched): new files only —
`template/card.latex`, `template/dndcards.sty`, `filters/cards.lua`,
`cards.mk`.

## Build

```sh
make          # -> output/vicious-mockery.pdf (one A6 page)
```

Requires pandoc + a TeX Live with the dnd package clone (`setup.sh`), the
same toolchain the adventures use.

## Source

`vicious-mockery.md` is hand-written from

```
curl https://www.dnd5eapi.co/api/2014/spells/vicious-mockery
```

(English). `vicious-mockery-cz.md` is the Czech variant (frontmatter
`lang: czech`); `make cz` builds just it, `make` builds both. The card
chrome — metadata labels, *Cantrip/*Damage:*, the how-to-roll strip — localizes
via `filters/cards.lua` (`lang` metadata), matching `template/dndczech.sty`.

## Card format: `::: dndspell`

Mirrors the `dndmonster` box: a `key: value` block followed by the body
(markdown, rendered normally).

| key | meaning |
|---|---|
| `name` | required — spell name (box title) |
| `level` | `0` → shown as *Cantrip*, else *Level N* |
| `school` | subtitle, joined with level: *Cantrip · Enchantment* |
| `casting_time` / `range` / `components` / `duration` | metadata rows, fixed order |
| `concentration` / `ritual` | `true`/`yes` → badge on the card |
| `damage` | *Damage: …* line, e.g. `1d4 psychic` |
| `roll` | the "how to roll it" strip, e.g. `Target rolls a saving throw on WIS against your DC: 8 + Spellcasting Ability Modifier + Proficiency Bonus` |

The strip renders as a `How to roll:` box with your `roll` text — a practical hint on how to resolve the spell (saving throw vs. your DC, spell attack vs. Armor Class, …).

## Weapon cards: `::: dndweapon`

Same shape as `dndspell` (key: value block, body after an optional `---`):

| key | meaning |
|---|---|
| `name` | required — weapon name (box title) |
| `type` | subtitle, e.g. *Martial melee weapon* |
| `cost` / `weight` / `properties` / `range` / `mastery` | metadata rows, fixed order (range e.g. `5 ft.` / `150/600 ft.`, mastery e.g. `Vex`) |
| `damage` | *Damage: …* line, e.g. `1d6 slashing` |
| `roll` | the "How to roll:" box, e.g. `You attack with 1d20 + Strength or Dexterity Modifier + Proficiency Bonus (if proficient with this weapon) against the target's Armor Class; on a hit you deal damage 1d6 + Strength or Dexterity Modifier` |

`cards/short-sword.md` / `short-sword-cz.md` are working examples.

## Other card types

- **Monsters** already work: keep the existing `::: dndmonster :::` box,
  `filters/boxes.lua` renders it, `card.latex` gives it the same A6 page
  border. (Body font sizes are the stat-block ones, ~9.5pt — fine for A6.)
- **Items / other cards**: add a `dndweapon`-style div handler in
  `filters/cards.lua` (plus an entry in the `CARDS` table there) and a
  matching env in `template/dndcards.sty`, mirroring `DndWeapon`. The page
  border comes for free.
