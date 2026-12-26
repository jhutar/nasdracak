# Qwen-Image Prompt Guide (DnD Illustrations)

Prompting playbook for generating Dungeons & Dragons illustrations — spell cards, weapon cards and
monster art — with the Qwen-Image model family.
Best practices distilled from official sources:

- [Qwen-Image GitHub README](https://github.com/QwenLM/Qwen-Image/blob/main/README.md)
- [Qwen-Image blog](https://qwenlm.github.io/blog/qwen-image/)
- [Hugging Face model card](https://huggingface.co/Qwen/Qwen-Image)
- [Official prompt-rewrite tool (`prompt_utils.py`)](https://github.com/QwenLM/Qwen-Image/blob/main/src/examples/tools/prompt_utils.py)

## Core rules

1. **Natural prose, not keyword soup.** Write full descriptive sentences: subject → appearance →
   action → scene → lighting. Official examples are all flowing natural language, never
   comma-separated tag lists.
2. **Style first.** Open the prompt with the art style, then describe the scene:
   `Classical Dungeons & Dragons fantasy illustration, oil-painted storybook style, ...`
3. **Describe the visual, not the game mechanic.** "Vicious Mockery" means nothing to the model.
   Translate the target into concrete visuals: a spell into its effect (glowing ray, runes, aura,
   gesture), a weapon into its material, craftsmanship and signature effect, a monster into its
   anatomy, posture and habitat.
4. **No negation words.** Official rewriter rule: never say "no X", "without X", "not". Phrase
   positively. "The gnome is the only other person in the alley" not "the robber is alone".
5. **Keep it under 200 words.** The official prompt enhancer caps rewrites at ~200 words; staying
   under keeps the model focused.
6. **Explicit spatial relationships.** Say where each subject is (foreground/background,
   left/right, upper corner) so characters don't merge or get dropped. State counts explicitly —
   "exactly one rabbit" — otherwise small background creatures get duplicated.
7. **Two-source lighting logic.** Name the key light (e.g. warm dusk) and any secondary magical
   light (spell glow), and say what each one falls on.
8. **When a face is not visible, say what carries the emotion.** Posture, hair, gestures, raised
   head — spell them out.
9. **Always add a background hook (the side quest).** Besides the main quest — illustrating the
   spell, weapon or monster — every illustration carries a small second-layer story tucked into
   the background: one minor figure or creature doing its own quiet thing. See the
   "Background hook" section below.
10. **Append the quality suffix:** `, Ultra HD, 4K, cinematic composition.`
11. **Use the negative prompt** (below) and check the aspect ratio.

## Prompt structure (order matters)

```
1. STYLE      – "Classical D&D fantasy illustration, oil-painted storybook style, ..."
2. SCENE      – location, time of day, atmosphere, key light
3. SUBJECT(S) – who/what, from where (viewpoint), physique, clothing, pose, expression
4. ACTION     – what is happening, the ONE focal effect and its path (from X to Y)
5. DETAILS    – props, background elements (positioned explicitly)
6. SIDE QUEST – the background hook: one minor figure/creature mid-action, small, at the frame's edge
7. LIGHTING   – secondary light sources, what they illuminate, color contrast
8. QUALITY    – "Rich painterly texture, dramatic depth, engaging composition."
               + magic suffix ", Ultra HD, 4K, cinematic composition."
```

## Mapping the template to spell / weapon / monster

The main quest changes with the target; everything else stays the same.

- **Spell** — the subject is the caster (who, where, pose, gesture); the action is the ONE effect
  with a clear path from source to target (ray arcing, rune burst, aura radiating). The spell's
  victim is a secondary character. Pick the depicted moment that follows from how the spell is
  actually used, so the scene survives a second look: a mark cast to track a quarry lands on prey
  already fleeing (the hunter needs to track it), a fear effect drives a crowd before the caster,
  a fireball meets a charging line.
- **Weapon** — the subject is the weapon itself: get the camera on it (held aloft, planted in the
  ground, half-drawn from its scabbard) and describe material, craftsmanship, size, wear. The
  action is what declares its character: a magical weapon gets a signature effect (flame weeping
  along the blade, runes igniting, frost crawling down the haft), a mundane one gets a story hint
  (resting on a fallen foe, propped against an altar). The wielder is scenery, not the focus.
- **Monster** — the subject is the creature: full body visible, anatomy, scale, texture,
  distinctive features (horns, spines, tail, plating). The action is a signature display or threat
  (roaring, crouching to spring, circling prey). Put it in its habitat and anchor its size with a
  familiar reference point (dwarfed trees, a tiny climber, a trampled wagon).

## Background hook — the side quest

Every illustration tells two stories. The main quest is the commissioned subject — the spell,
weapon or monster. The side quest is a second, smaller story happening at the edge of the frame:
the merchant fleeing from his wagon full of goods while the wizard duels the goblin horde, the
maid in an upstairs window taking in laundry while the bard humiliates a robber in the alley below.

Rules of the hook:

- **One hook per image.** Exactly one small element. It is the bait for looking twice, not a
  second action scene.
- **Small scale, quiet significance.** A single figure or creature mid-action at the frame's edge
  or deep in the background — smaller, further away, more dimly lit than the main subject. Only
  viewers who look carefully notice it.
- **Never interacts with the main subject.** The hook is its own micro-story, absorbed in its own
  business, not reacting to the spell, weapon or monster.
- **Grows out of the area.** Draw it from the everyday life of the location: a town street gets a
  vendor packing up, a messenger boy, a laundress at a window; a cave gets a stray bat, a miner's
  forgotten lantern still guttering; a forest gets a hunter's fire, a fox slipping through the
  ferns, a crow eyeing a scrap of travel rations; a dungeon gets a rat with a stolen bone, a
  discarded torch still smoking, a mural half-hidden behind moss.
- **Never repeats.** Each illustration gets a fresh hook. Avoid stock choices — a cat watching the
  fight in every city scene gets stale fast. If you already used the cat-in-a-window, the next
  city illustration needs a different hook entirely. Keep a mental list of hooks used per area.
- **Position, hide and count it explicitly.** Say exactly where it is (lower right corner, upper
  background window, behind the crates), hide it partly behind foreground elements (ferns, a
  barrel, a rock), and anchor the count — "exactly one rabbit, half-hidden behind ferns" — a
  stated count is required, as the model tends to duplicate small background creatures otherwise.

Fewer words, smaller figure, further from the action — that is the whole trick.

## Template

```text
<STYLE>, <suffix such as "premium fantasy art">.
<SCENE: location, time of day, weather/light, atmosphere>.
<VIEWPOINT + SUBJECT: who, seen from where, body type, clothing, props, pose, expression>.
<ACTION + FOCAL EFFECT: what happens, the visual effect, its path from source to target>.
<SECONDARY CHARACTERS: who, where (position in frame), what they do, expression>.
<PROPS & BACKGROUND DETAILS: environment elements, positioned explicitly>.
<SIDE QUEST HOOK: one minor figure/creature mid-action at the frame's edge, small and dimmer>.
<LIGHTING: secondary light sources, what they illuminate, color contrast with key light>.
<STYLE TEXTURE: painterly texture, depth, composition>. Ultra HD, 4K, cinematic composition.
```

## Negative prompt

Standard block (same for all three target types):

```
watermark, text, distorted anatomy, blurry spell effect, duplicated figures
```

Do **not** add "extra people" or "extra animals": every illustration now intentionally contains
exactly one background hook figure, and a negative prompt that bans extras fights that figure and
invites the model to drop it. Rely on explicit positioning in the prompt instead.

## Worked example — "Vicious Mockery" spell card

```text
Classical Dungeons & Dragons fantasy illustration, oil-painted storybook style, premium fantasy art.
A narrow, grimy town alley at dusk, warm golden evening light slanting between the buildings.
In the foreground, seen from behind, a shapely mid-size human woman bard in expensive, richly
decorated bard clothing plays a small ornate harp, elegant posture and slightly raised head as
she casts Vicious Mockery: a gentle wavy ray of glowing blue light arcs from the harp toward the
head of a terrified gnomish robber. The gnome, the only other person in the alley, stands backed
against a stack of crates, cowering, one hand holding up a dagger, a scarf wrapped over his hair,
face wide-eyed with fear. Wooden barrels and crates line the dirty alley walls on either side.
In the upper left background, a young maid leans out of a second-floor window to take in laundry,
one hand on the sill, glancing down at the commotion below, her face faintly lit by the blue glow.
The cool blue spell light softly falls on the gnome's face and the maid's cheek, contrasting with
the warm evening light. Rich painterly texture, dramatic depth, engaging composition.
Ultra HD, 4K, cinematic composition.
```

The barbed insult of the spell is the main quest; the maid folding laundry in the window while a
robber is being humiliated below is the side quest.

## Worked examples — weapon and monster

**Weapon — Flame Tongue longsword**

```text
Classical Dungeons & Dragons fantasy illustration, oil-painted storybook style, premium fantasy art.
A torchlit armory interior at night, warm firelight from a hanging brazier, heavy iron weapon racks
along the stone walls. In the center foreground, a gleaming longsword held aloft with both hands by
a scarred veteran knight in battered plate armor, the blade wreathed in rippling orange fire,
sparks drifting upward, his face half-lit by the flame. The fire's glow falls on the knight's armor
and the nearest weapon rack behind him. In the upper right background, through a small barred
window, a night watchman hurries across the moonlit courtyard with a lantern, glancing back toward
the armory door. Cool blue moonlight edges the knight's shoulder, contrasting with the warm flame
light on the blade. Rich painterly texture, dramatic depth, engaging composition.
Ultra HD, 4K, cinematic composition.
```

**Monster — young white dragon**

```text
Classical Dungeons & Dragons fantasy illustration, oil-painted storybook style, premium fantasy art.
A high mountain pass in a blizzard, pale grey daylight, snow drifting across jagged rocks.
In the center foreground, a young white dragon crouches on the ridgeline, head lowered, wings
half-spread, ice-blue scales and frost-coated spines, a plume of frost breath curling from its
jaws as it snarls toward the viewer. Snow sprays from under its claws and shards of ice cling to
the rocks below it. In the lower right background, far down the slope, a tiny hooded climber
presses flat against the rock wall, one hand on a rope, motionless, hoping not to be seen. Pale
blue light from the frost breath falls on the rocks in front of the dragon, contrasting with the
cold white daylight. Rich painterly texture, dramatic depth, engaging composition.
Ultra HD, 4K, cinematic composition.
```

Note how the side quests differ deliberately — a watchman on his rounds, a frozen climber — even
though both scenes are at night in the cold; and how the climber doubles as the scale reference
that sells the dragon's size.

## Variant — black-and-white line art (laser printing)

For cards printed on black-and-white laser printers: tonal, painterly images
come out as gray mush or solid black blobs. Line art prints clean. Pure
outlines alone look flat, though — and timid wording produces the opposite
failure: faint, thin, washed-out strokes on an almost empty background. Ask for
bold confident ink and a fully drawn background, and keep only the large solid
black masses in check.

**Style wording** (positive phrasing, style first):

```text
Black-and-white hand-drawn ink sketch on a plain white background, bold pure
black ink lines with strong varying line weight, thick confident contours for
every figure and background object, high contrast, detailed cross-hatching and
stippling for shadows.
```

**Bold lines, rich background, small black masses.** Thick confident contours
and cross-hatching give the drawing weight, and small filled black areas (under
barrels, inside hoods, behind rocks) print fine. Words like *sparse, light,
subtle, faint, delicate, clean, uncluttered* pull the model toward thin
washed-out strokes and empty backgrounds. Words like *dramatic lighting, heavy
shadows, glow, solid black areas, painterly texture* pull it into large dark
filled regions that turn into blobs on a laser printer. Aim for bold varied
lines, hatched shadows and every part of the frame filled with background
detail.

**Structure adjustments:**

```
1. STYLE      – "Black line ink sketch, bold pure black contours, thick outlines, cross-hatched shadows."
2. SCENE      – location + objects only; no time-of-day or weather lighting; fill the frame with
                background detail (trees, rocks, walls, crates) — no empty space
3. SUBJECT(S) – who/what, viewpoint, clothing, pose — thick contours with hatching
4. ACTION     – the ONE focal effect (see the mapping section):
                spell — drawn as line or area (runes, radiating strokes), path from X to Y
                weapon — the blade/head contour plus its signature marks or runes
                monster — posture and silhouette, scales/fur as contour textures
5. DETAILS    – props/background filling the frame, positioned explicitly, no empty zones
6. SIDE QUEST – the background hook, exactly as in the color version: one small figure from the
                area's everyday life, small, at the frame's edge, never repeated across illustrations
7. SHADE      – cross-hatching and small filled black areas in shadows, bold varied line weight
8. QUALITY    – "Bold dark linework, cross-hatched shadows, detailed background, crisp high contrast."
```

**Negative prompt addition** (append to the standard block):

```
solid black areas, heavy shading, dramatic lighting, gray wash, painterly texture,
faint thin lines, pale washed-out strokes, low contrast, empty background
```

### Worked example — "Vicious Mockery", line-art variant

```text
Black-and-white hand-drawn ink sketch on a plain white background, bold pure black ink lines with strong varying line
weight, thick confident contours for every figure and background object, high contrast, detailed cross-hatching and
stippling for shadows. A narrow town alley between timber-framed houses with shuttered windows
and hanging signs, barrels and crates stacked along both walls: in the foreground, seen from behind, a human woman bard
in richly decorated clothing plays a small ornate harp, elegant posture and slightly raised head, as she casts a spell —
a wavy ray of runes and radiating strokes arcs from the harp toward the head of a gnomish robber. The robber stands
backed against a stack of crates, cowering, one hand holding up a dagger, a scarf wrapped over his hair, face wide-eyed
with fear, cross-hatching on the shadowed side of his clothing and small filled black shadow under the crates. In the
lower right corner, along the open gutter, a small rat scurries away with a scrap of bread in its mouth, head low,
intent on its prize. Bold dark linework, cross-hatched shadows, detailed background, crisp high contrast.
Ultra HD, 4K, detailed composition.
```

Negative prompt: standard block + `solid black areas, heavy shading, dramatic lighting, gray wash, painterly texture, faint thin lines, pale washed-out strokes, low contrast, empty background`.

## Pre-submit checklist

- [ ] Style stated first, concrete and niche (not just "D&D style")
- [ ] Target type translated into visuals — spell effect path / weapon materials & effects / monster anatomy & habitat
- [ ] Subject, clothing, pose, expression all described
- [ ] Game mechanics translated into visuals
- [ ] No negation words anywhere
- [ ] Under 200 words
- [ ] Positions explicit — nothing ambiguous about who is where
- [ ] Side quest hook present: one small second-layer story, area-appropriate, not reused from past illustrations, positioned explicitly, secondary in scale and light
- [ ] Key light + magic light both named, with targets
- [ ] Quality suffix appended
- [ ] Aspect ratio chosen for the output format (3:4 for cards)
- [ ] Line-art variant only: bold confident black lines, cross-hatched shadows, frame filled with background detail; no sparse/faint/delicate vocabulary, no dramatic-lighting/heavy-shadow vocabulary, no large solid black areas
