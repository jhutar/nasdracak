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
chrome — metadata labels, *Cantrip/*Damage:*, the save strip — localizes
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
| `save` | ability for the "how to roll it" strip, e.g. `WIS` |
| `save_success` | `none` → *no effect* / `half` → *half damage* on a successful save |

The strip renders the universal 5e formula:
`DC = 8 + Spellcasting Ability Modifier + Proficiency Bonus`.

## Other card types

- **Monsters** already work: keep the existing `::: dndmonster :::` box,
  `filters/boxes.lua` renders it, `card.latex` gives it the same A6 page
  border. (Body font sizes are the stat-block ones, ~9.5pt — fine for A6.)
- **Weapons / items**: add a `dndweapon` div handler in `filters/cards.lua`
  + a `DndWeapon` env in `template/dndcards.sty`, mirroring `dndspell`.
  The page border comes for free.
