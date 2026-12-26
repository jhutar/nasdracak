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
   (or for line art: `Black-and-white hand-drawn ink illustration, bold pure black ink lines, ...`).
3. **Describe concrete magical visuals — every spell card must be visibly magical.**
   An illustration without magic is just an ordinary mundane scene. Every spell card must depict an unmistakable magical phenomenon, integrated naturally into the fantasy scene (never as video-game UI stickers or textbook dashed lines):
   - *Targeting & Divination spells (Hunter's Mark, True Strike, Guidance):* A delicate, glowing arcane targeting circle, sight ring, or concentric geometric rings of mystical light hovering in the air before the caster's aiming eye or weapon sight, framing the target in magical focus.
   - *Projectiles & Energy (Fire Bolt, Magic Missile, Thunderwave):* A visible stream, blast, crackling bolt, or wave of energy traveling from the focus/hands toward the target.
   - *Physical manifestations (Ensnaring Strike, Web):* Tangible physical magical matter (thorny vines bursting and tangling, thick sticky webbing, erupting ice shards).
   - *Auras & Barriers (Shield, Blade Ward, Bless):* A shimmering geometric or translucent barrier deflecting an attack, or luminous energy encircling the caster or weapon.
   - *Mental & Supernatural Afflictions (Vicious Mockery, Hex, Hold Person):* Visible magical distortion around the victim (distorted sound waves, cowering in psychic distress, or ethereal shadows clinging to limbs).
   - *Rule on marks:* If a spell marks or hexes a target, depict it as a floating halo of light or mystical aura in the air, NEVER stamped as a flat 2D tattoo on the creature's fur or skin.
   - *NEVER use dashed connecting lines:* Never ask for "a line of dashes connecting A to B" (diffusion models render this as a literal technical drawing line `- - -`).
4. **No negation words.** Official rewriter rule: never say "no X", "without X", "not". Phrase
   positively. "The gnome is the only other person in the alley" not "the robber is alone".
5. **Keep it under 200 words.** The official prompt enhancer caps rewrites at ~200 words; staying
   under keeps the model focused.
6. **Explicit spatial relationships and mutual line-of-sight.**
   - State where each subject is (foreground/background, left/right).
   - **Link characters through mutual gaze or action:** *"The ranger aims directly at the fleeing goblin; the goblin glances back in terror with eyes locked on the archer."* Do NOT use disconnected coordinate tags like "facing viewer's right" when characters are meant to be fighting or pursuing each other.
   - **Respect front-vs-back geometry:** If a target is fleeing away from the camera, their back and shoulders are visible; do NOT ask for chest details or front-facing features unless they are depicted in profile or running diagonally.
7. **Two-source lighting logic (Color illustrations).** Name the key light (e.g. warm dusk) and any
   secondary magical light (spell glow), and say what each one falls on. (Omit in pure B&W line art).
8. **Unambiguous weapon and hand poses.**
   - Always specify a clear, decisive state for hands and weapons: *aiming a drawn bow, gripping a hilt, fingers splayed forward*.
   - Never use ambiguous transitional states like "half-drawn from belt" or "holding bow against the ground" (these confuse the model into generating floating weapons or empty hands).
   - Never use "raised index finger" for combat or spellcasting; diffusion models interpret pointing index fingers as a person explaining, lecturing, or scolding.
9. **Side quest hook: OPTIONAL, and NEVER in combat scenes.**
   - A background hook (one minor figure/creature in the background) can add flavor to wide, peaceful narrative scenes (e.g. a maid at a window in a town alley).
   - **For combat, spell cards, and weapon duels, OMIT the side quest entirely.** Extra animals or bystanders (rabbits, goats, spiders, marmots) distract the model, cause attribute bleeding (e.g. monsters holding daggers), and break the dramatic tension.
10. **Concrete style descriptors, NO AI buzzwords.**
    - Official Qwen-Image 2.1 documentation explicitly advises against buzzwords like `Ultra HD, 4K, cinematic composition, masterpiece`.
    - End with concrete craftsmanship words: `, crisp black outlines, cross-hatched shadows, high contrast, dynamic composition.`
11. **Use the complete negative prompt** (below) and check the aspect ratio (3:4 for portrait cards).

## Prompt structure (order matters)

```
1. STYLE      – "Classical D&D fantasy illustration, oil-painted storybook style, ..."
                (or line art: "Black-and-white hand-drawn ink illustration, bold pure black ink lines, ...")
2. SCENE      – location, time of day/atmosphere (omit weather/light in B&W line art)
3. SUBJECT(S) – who/what, from where (viewpoint), physique, clothing, unambiguous weapon/pose
4. ACTION     – what is happening, mutual combat engagement, or focal spell effect (NO floating runes/dashed lines)
5. DETAILS    – environment props and terrain, positioned explicitly
6. SIDE QUEST – (OPTIONAL: calm narrative scenes only; NEVER in combat or spell cards)
7. LIGHTING   – (Color only) secondary light sources, what they illuminate, color contrast
8. QUALITY    – concrete craftsmanship and composition: "Crisp black linework, cross-hatched shadows, dynamic composition."
```

## Mapping the template to spell / weapon / monster

The main quest changes with the target; everything else stays the same.

- **Spell** — the subject is the caster (who, where, pose, weapon/gesture); the action is the focal
  magical interaction.
  - *Projectiles/Blasts (Fire Bolt, Magic Missile):* trace the visible path from hands/staff to target.
  - *Targeting/Divination (Hunter's Mark, True Strike):* active combat stance (aiming a drawn bow,
    sighting a crossbow) with a delicate glowing arcane sight ring / reticle hovering before the eye
    or weapon sight, framing the target in mystical focus.
  - *Physical Conjurations (Ensnaring Strike, Web):* physical magical vines, webs, or elemental matter.
  - *Auras/Shields:* a tangible protective shimmer or defensive guard around the caster.
  - *Victim/Quarry:* secondary character reacting naturally. Maintain geometric plausibility (if fleeing
    away from camera, show back/shoulders, never front/chest).
- **Weapon** — the subject is the weapon itself: get the camera on it (held aloft, planted in the
  ground, sheathed at hip) and describe material, craftsmanship, size, wear. The
  action is what declares its character: a magical weapon gets a signature effect (flame weeping
  along the blade, frost crawling down the haft), a mundane one gets a story hint
  (resting on a fallen foe, propped against an anvil). The wielder is scenery, not the focus.
- **Monster** — the subject is the creature: full body visible, anatomy, scale, texture,
  distinctive features (horns, spines, tail, plating). The action is a signature display or threat
  (roaring, crouching to spring, circling prey). Put it in its habitat and anchor its size with a
  familiar reference point (dwarfed trees, a tiny climber, a trampled wagon).

## Background hook — the side quest (OPTIONAL)

Every illustration tells a story. In wide, peaceful, or narrative scenes (e.g. town streets, busy tavern),
a second, smaller story happening at the edge of the frame adds depth (e.g. a maid in an upstairs window
taking in laundry while the bard plays in the alley below).

**CRITICAL RULES:**
- **NEVER use background hooks in combat cards, spell duels, or monster cards.** Adding extra animals
  or figures (rabbits, goats, spiders, marmots) splits the diffusion model's attention, causes attribute
  bleeding (weapons ending up in animal claws), and makes characters look away from the fight.
- **Calm scenes only:** Limit hooks strictly to calm environmental vignettes.
- **One hook maximum:** A single tiny figure or creature mid-action, dim, at the far edge of the frame.
- **Never interacts:** Completely absorbed in its own quiet business.

## Template

```text
<STYLE>, <craftsmanship descriptor such as "graphic novel ink art">.
<SCENE: location, atmosphere, terrain>.
<VIEWPOINT + SUBJECT: who, seen from where, clothing, unambiguous weapon ready, pose, expression>.
<ACTION: focal combat action, aiming, spell effect with mutual gaze and interaction>.
<SECONDARY CHARACTERS: who, where, reacting directly with consistent geometry>.
<PROPS & BACKGROUND DETAILS: environment elements filling the frame>.
<LIGHTING / SHADING: cross-hatching and shadow placement, or secondary light in color>.
<STYLE SUMMARY: crisp outlines, dynamic composition, high contrast>.
```

## Negative prompt

Use this complete negative prompt block for all card generations:

```
unrelated people, extra people, extra animals, duplicate characters, distorted anatomy, extra limbs, extra fingers, malformed hands, floating weapons, dotted lines, dashed lines, connecting lines, diagrams, solid black areas, heavy shadows, gray tones, gray wash, gradient shading, photographic, 3d render, blurry, faint thin lines, pale washed-out strokes, low contrast, empty background, watermark, text, signature
```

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

- **For full scenes with environment:**
  ```text
  Black-and-white hand-drawn ink illustration, bold pure black ink lines with strong varying line weight, thick confident contours, high contrast, detailed cross-hatching for shadows.
  ```
  *(Important: Do NOT add "on a plain white background" when describing a full forest, cavern, or street scene. Asking for both a plain white background and a dense scene creates confusing blank white voids in the middle of the frame).*

- **For isolated objects / monster vignettes (no background):**
  ```text
  Black-and-white hand-drawn ink sketch, bold pure black ink lines with strong varying line weight, thick confident contours, high contrast, detailed cross-hatching, isolated on a clean white background.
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
1. STYLE      – "Black-and-white hand-drawn ink illustration, bold pure black ink lines, thick outlines, cross-hatched shadows."
2. SCENE      – location + terrain; no time-of-day or weather lighting; fill the frame with
                background detail (trees, rocks, walls, crates) — no empty space
3. SUBJECT(S) – who/what, viewpoint, clothing, ready weapon pose — thick contours with hatching
4. ACTION     – focal combat or spell action:
                projectile spell — visible physical blast or beam
                martial / tracking spell — ready combat pose (aiming drawn bow, sighting crossbow, blades poised), mutual gaze
                weapon — the blade/head contour plus craftsmanship marks
                monster — posture, anatomy, scales/fur as contour textures
5. DETAILS    – props/background filling the frame, positioned explicitly
6. SIDE QUEST – OMIT entirely in combat and spell cards; optional in calm scenes only
7. SHADE      – cross-hatching and small filled black areas in shadows, bold varied line weight
8. QUALITY    – "Crisp black linework, cross-hatched shadows, high contrast, dynamic composition."
```

**Negative prompt:**

Use the complete unified negative prompt:

```
unrelated people, extra people, extra animals, duplicate characters, distorted anatomy, extra limbs, extra fingers, malformed hands, floating weapons, dotted lines, dashed lines, connecting lines, diagrams, solid black areas, heavy shadows, gray tones, gray wash, gradient shading, photographic, 3d render, blurry, faint thin lines, pale washed-out strokes, low contrast, empty background, watermark, text, signature
```

### Worked example — "Hunter's Mark", line-art combat spell

```text
Black-and-white hand-drawn ink illustration, bold pure black ink lines with strong varying line weight, thick confident contours, high contrast, detailed cross-hatching for shadows. A forest clearing hemmed in by dense birch trunks, ferns, bushes and mossy roots: in the foreground, seen from behind over the right shoulder, an elven woman ranger in leather armor crouches with a recurve bow fully drawn, aiming an arrow intently across the clearing at a fleeing goblin scout. Hovering in the air directly before her aiming eye and bowstring is a delicate, glowing arcane targeting circle made of fine white geometric light rings, framing the distant goblin in mystical focus. In the middle ground, the goblin stumbles through the ferns in panic, head turned back in terror with eyes locked on the archer. Parallel-stroke hatching on tree trunks and under the ranger's cloak, crisp white highlights, dynamic pursuit composition.
```

*(Notice: Active combat readiness with fully drawn bow, an organic divination targeting circle rather than cartoon dashed lines or flat skin tattoos, no lecturing fingers, no distracted background animals, and geometrically consistent: goblin is fleeing away, looking back over shoulder in terror at the hunter).*

### Worked example — "Vicious Mockery", line-art variant (calm narrative setting)

```text
Black-and-white hand-drawn ink illustration, bold pure black ink lines with strong varying line weight, thick confident contours, high contrast, detailed cross-hatching for shadows. A narrow town alley between timber-framed houses with shuttered windows, barrels and crates stacked along both walls: in the foreground, seen from behind, a human woman bard in richly decorated clothing plays a small ornate harp with confident posture and raised head, singing a mocking insult at a terrified gnomish robber backed against the crates. The robber cowers with wide eyes and hands over his ears, dropping his rusted dagger. Cross-hatching on the shadowed side of clothing and beneath crates, crisp black linework, detailed background, high contrast, engaging composition.
```

## Pre-submit checklist

- [ ] Style stated first, concrete and craft-focused
- [ ] Combat/spell pose shows active readiness (weapons drawn, aiming, lunging; no "half-drawn", no "pointing index finger")
- [ ] Mutual gaze and geometric plausibility (characters look at each other; no front/chest details if fleeing away)
- [ ] No artificial connecting dashed lines, no floating video-game HUD runes
- [ ] Side quest hook omitted in combat/spell cards (used only in calm narrative scenes)
- [ ] No negation words anywhere
- [ ] Under 200 words
- [ ] Positions and line-of-sight explicit
- [ ] No "Ultra HD / 4K / masterpiece" buzzwords; end with concrete craftsmanship descriptors
- [ ] Aspect ratio chosen for the output format (3:4 for portrait cards)
- [ ] Complete negative prompt block applied
- [ ] Line-art variant only: bold confident black lines, cross-hatched shadows, frame filled with background detail; no "on a plain white background" if full environment is described
