# D&D card creation — AI agent workflow

Turn a D&D 5e (2024) monster into a ready-to-print A6 card:
`cards/cs-*.md` with a hand-written visual description in the override DB
and a Qwen-Image illustration prompt, no network needed after the seed.

Works for any collection; written for **monsters** (spells / weapons are the
same four steps minus the appearance rule, see
`tools/dnd5eapi-overrides/cs-CZ/{spells,equipment}/` for worked examples).
Illustration guidance for both: creature appearance (monsters) and invented
cast-scene + visualised effect (spells).

## Read first

- `cards/README.md` — card schema, build, gotchas (blank line before `---`,
  filename drives Czech chrome, `damage` renders below the body).
- `docs/source/dobrodruzstvi/hlubinodul/docs/dnd5eapi-tool.md` — CLI, override
  format, key mapping per collection, `dndmonster` emitter rules.
- `tools/dnd-templating/docs/qwen-image-prompt-guide.md` — illustration prompt
  playbook (step 4).

## Workflow

```
1. dump override   (seed raw API JSON, no translation)
2. edit override   (translate keys + add visual `description`)
3. render card     (stdout -> cards/cs-monster-<index>.md)
4. image prompt    (Qwen-Image prompt from the description)
```

### 1. Dump the override

```sh
python3 tools/dnd5eapi.py get monsters/adult-black-dragon --dump-override --lang cs-CZ
```

Writes the raw API JSON to
`tools/dnd5eapi-overrides/cs-CZ/monsters/adult-black-dragon.json`
(creates parent dirs; overwrites silently). Re-run any time; the file becomes
the source of truth — every later run reads it, **no network**.

### 2. Edit the override

The override file **is** the API object, full-replace. Translate the display
keys in place; keys not touched stay correct:

- `name`, `type` (`size Type, Alignment` — e.g. `Velká dračice, Chaotické
  zlo`), `armor_class`, `hit_points` (keep the roll), `speed`,
  `saving_throws`, `skills`, `damage_*` / `condition_immunities`, `senses`,
  `languages` (`None` → `—`), `challenge` (fractions: `0.25` → `1/4`).
- Ability scores stay numbers.
- Czech conventions from the existing overrides: dice = `d` not `k`
  (`1d6`), damage types translated (`psychické`, `sečné`, `bodné`), currency
  `gp` → `zl`, units `ft.` → `stop` / `lb` → `kg`. Markdown (`*italics*`) is
  allowed inside description strings.

**Add `description`** — a list of strings; each element = one card body
paragraph, rendered right after the `---` separator, before the stat-block
sections.

**Monster rule:** describe **only how the monster looks** — physique, size,
skin/scales/fur, limbs, claws, eyes, posture, distinguishing features. Do
**not** mention the monster's name and do **not** restate stats ("Velký
jezerní drak, šupiny…", never "Adult Black Dragon"). Write it so a player can
picture the creature from the prose alone.

Research when unsure: use the **web-research** skill, query like
"D&D <monster> description" or "what does a <monster> look like", then
rewrite in your own words (Czech), visual only.

Example (`monsters/giant-badger`):

```json
"description": [
  "Zvíře velikosti kojota s podsaditým tělem, krátkýma nohama a hustou šedohnědou srstí, která na hřbetě a na temeni přechází v tmavší pruhy. Široká klínovitá hlava nese malé uši a dlouhý čenich; přední tlapy končí dlouhými drápy zjevně určenými k hrabání.",
  "Zpod krátkého ocasu se šíří silný pižmový pach a oči neklidně pozorují okolí, zatímco šelma neustále větří."
]
```

### 3. Render the card

```sh
python3 tools/dnd5eapi.py get monsters/adult-black-dragon --lang cs-CZ --output card \
  > cards/cs-monster-adult-black-dragon.md
```

- Filename: follow the existing `cards/` schema `<lang>-<kind>-<index>.md` →
  `cs-spells-vicious-mockery.md`, `cs-weapon-shortsword.md`, so here
  `cs-monster-<index>.md`. The `-cs-` part is **required**: it selects the
  Czech card chrome (`Jak házet:`, …) and matches `make cz` in `cards.mk`
  (`grep -E -- '-cs-.*\.md|-cz\.md'`).
- `--output card` adds the frontmatter `title:` + `lang: czech`. Keep it.
- Monster cards keep the `::: dndmonster :::` box — `filters/boxes.lua`
  renders it inside the cards pipeline; do **not** paste it into an adventure.

Validate without TeX:

```sh
pandoc cards/cs-monster-adult-black-dragon.md \
  --template tools/dnd-templating/template/card.latex \
  --lua-filter tools/dnd-templating/filters/boxes.lua \
  --lua-filter tools/dnd-templating/filters/cards.lua \
  -o /tmp/x.tex
grep -E 'DndCard|DndHowToRoll|DndMonster' /tmp/x.tex
```

Build: `make -C cards cz` (all `-cs-*` files). **Do not attempt this if TeX is
not installed** (`pdflatex`/`xelatex`/`lualatex` missing) — the build fails
mid-pipeline; the pandoc validation above is the pass/fail gate on such a
box.

### 4. Illustration prompt (Qwen-Image)

Follow `tools/dnd-templating/docs/qwen-image-prompt-guide.md`; the prompt
derives from the `description` from step 2. Rules that matter here:

- Style first (`Classical Dungeons & Dragons fantasy illustration,
  oil-painted storybook style, premium fantasy art.`), natural prose, under
  200 words, **no negation words**, no keyword soup.
- Translate the game stat into pure visuals — no name, no stats, no "challenge
  1/4". The picture shows the creature the description paints.
- Explicit spatial relationships, one key light + one magical/secondary light,
  quality suffix `, Ultra HD, 4K, cinematic composition.`

#### Spell cards: invent the scene, visualise the effect

Spell bodies describe rules, not pictures — the model can't render "Vicious
Mockery". So **invent a concrete situation** where the spell is being cast:
who casts it, on whom, where, and — most importantly — **what the spell and
its effects look like** (rule 3 of the Qwen guide: mechanics → visuals).

Recipe:

1. Read the card body / `roll` for the mechanical effect (saving throw,
   attack, damage type, duration, range).
2. Invent the scene: a caster (class hinted by the spell — bard, cleric,
   wizard…), a target, a location that fits the spell's flavour.
3. Turn the effect into a visible phenomenon and trace its **path**:
   a ray from X to Y, a rune circle around the caster, a wave spreading from
   the caster's hands, the target's reaction (cowering, dazed, burning).
4. One spell effect only, described concretely — never the spell name and
   never "magic" as a generic word; name what the glow/light/wave does.

Template:

```text
Classical Dungeons & Dragons fantasy illustration, oil-painted storybook style, premium fantasy art.
<SCENE: location fitting the spell, time of day, key light>.
<VIEWPOINT + CASTER: who, seen from where, clothing, pose, incantation gesture>.
<ACTION + EFFECT: the visualised effect, its exact path from source to target, what it touches>.
<TARGET + REACTION: who is hit, positioned explicitly, how they react>.
<PROPS & BACKGROUND DETAILS: environment elements, positioned explicitly>.
<LIGHTING: the spell's light as the secondary source, what it illuminates, contrast with key light>.
Rich painterly texture, dramatic depth, engaging composition. Ultra HD, 4K, cinematic composition.
```

Worked example (`spells/vicious-mockery` — see
`tools/dnd-templating/docs/qwen-image-prompt-guide.md` for the full official
example):

```text
Classical Dungeons & Dragons fantasy illustration, oil-painted storybook style, premium fantasy art.
A crowded tavern common room at night, warm firelight from a hearth on the left.
In the foreground, seen from the side, a leather-armoured human bard with a lute strapped to her back points two fingers at a bearded brawler across a table, lips parted mid-insult.
A thin wavy ribbon of glowing violet-blue sound energy arcs from her fingertips over the table toward the brawler's head, tiny musical-note sparks trailing along its path.
The brawler, the only other person at the table, leans back on his stool, one hand raised, face scrunched in pained confusion, ears visibly ringing. Tankards, bread and a candle sit on the table between them.
The violet glow falls on the brawler's face and the tabletop, contrasting with the warm orange firelight. Rich painterly texture, dramatic depth, engaging composition. Ultra HD, 4K, cinematic composition.
```

On a monster card the same rules apply, except the subject is the creature
and the "effect" is its pose/behaviour — see the giant-badger example.
- Settings: aspect ratio **3:4** (portrait card), 50 steps, `true_cfg_scale
  4.0`, fixed seed; negative prompt = official Chinese block + scene-specific
  additions (`extra people, extra animals, watermark, text, distorted anatomy`).

Template (fill from the description):

```text
Classical Dungeons & Dragons fantasy illustration, oil-painted storybook style, premium fantasy art.
<SCENE: location, time of day, weather/light, atmosphere>.
<VIEWPOINT + SUBJECT: the creature from the description, seen from where, physique, skin/fur/scales, claws, eyes, posture>.
<ACTION: one thing it is doing, subtle — stalking, sniffing, rearing>.
<PROPS & BACKGROUND DETAILS: environment elements, positioned explicitly>.
<LIGHTING: secondary light source, what it falls on, contrast with the key light>.
Rich painterly texture, dramatic depth, engaging composition. Ultra HD, 4K, cinematic composition.
```

Worked example for the giant-badger description above:

```text
Classical Dungeons & Dragons fantasy illustration, oil-painted storybook style, premium fantasy art.
A grassy forest clearing at dusk, low warm amber light slanting through the trees, light mist over the ground.
In the foreground, seen from a low three-quarter angle, a coyote-sized sturdy beast with a compact body, short legs and dense grey-brown fur striped darker along the back and head. Its wedge-shaped head carries small ears and an elongated snout; the huge forepaws end in long digging claws, and its small eyes glare warily while it sniffs the air.
The beast stands half-turned on a patch of disturbed earth, front paw raised, ready to dig.
Behind it, mossy boulders and ferns frame the clearing on either side; a shaft of cool blue evening light falls through a gap in the canopy behind the creature, rim-lighting the fur. Warm amber key light from the left plays across the striped back, contrasting with the cool blue backlight. Rich painterly texture, dramatic depth, engaging composition. Ultra HD, 4K, cinematic composition.
```

Negative prompt: official Chinese block from the guide + `extra people, extra
animals, watermark, text, distorted anatomy, blurry spell effect`.

## Checklist

- [ ] Override dumped to `tools/dnd5eapi-overrides/cs-CZ/monsters/<index>.json`
- [ ] Display keys translated; ability scores numeric; `d` not `k`; units/damage types Czech
- [ ] `description` added: appearance only, **no monster name**, no stats
- [ ] Description reads as prose a player can picture (web-research used if unsure)
- [ ] Card rendered to `cards/cs-monster-<index>.md`, frontmatter kept, `::: dndmonster :::` intact
- [ ] `make -C cards cz` builds it (or pandoc + Lua-filter validation passes; skip `make` entirely if TeX is not installed)
- [ ] Qwen prompt: style first, <200 words, no negation, no name/stats, 3:4, negative prompt set
- [ ] Spell prompt: scene invented (caster + target + place), effect visualised with a path, one effect only
- [ ] Negative prompt: official Chinese block + `extra people, extra animals, watermark, text, distorted anatomy` (+ `blurry spell effect` for spells)
