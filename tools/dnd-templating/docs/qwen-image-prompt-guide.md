# Qwen-Image Prompt Guide (DnD Illustrations)

Prompting playbook for generating Dungeons & Dragons illustrations with the Qwen-Image model family.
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
   Translate spells/abilities into concrete visual effects (glowing ray, runes, aura, gesture).
4. **No negation words.** Official rewriter rule: never say "no X", "without X", "not". Phrase
   positively. "The gnome is the only other person in the alley" not "the robber is alone".
5. **Keep it under 200 words.** The official prompt enhancer caps rewrites at ~200 words; staying
   under keeps the model focused.
6. **Explicit spatial relationships.** Say where each subject is (foreground/background,
   left/right, upper corner) so characters don't merge or get dropped.
7. **Two-source lighting logic.** Name the key light (e.g. warm dusk) and any secondary magical
   light (spell glow), and say what each one falls on.
8. **When a face is not visible, say what carries the emotion.** Posture, hair, gestures, raised
   head — spell them out.
9. **Append the quality suffix:** `, Ultra HD, 4K, cinematic composition.`
10. **Use the negative prompt** (below) and check the aspect ratio.

## Prompt structure (order matters)

```
1. STYLE      – "Classical D&D fantasy illustration, oil-painted storybook style, ..."
2. SCENE      – location, time of day, atmosphere, key light
3. SUBJECT(S) – who/what, from where (viewpoint), physique, clothing, pose, expression
4. ACTION     – what is happening, the ONE magic/visual effect, its path (from X to Y)
5. DETAILS    – props, background elements, secondary characters (positioned explicitly)
6. LIGHTING   – secondary light sources, what they illuminate, color contrast
7. QUALITY    – "Rich painterly texture, dramatic depth, engaging composition."
               + magic suffix ", Ultra HD, 4K, cinematic composition."
```

## Template

```text
<STYLE>, <suffix such as "premium fantasy art">.
<SCENE: location, time of day, weather/light, atmosphere>.
<VIEWPOINT + SUBJECT: who, seen from where, body type, clothing, props, pose, expression>.
<ACTION + MAGIC EFFECT: what happens, the visual effect, its path from source to target>.
<SECONDARY CHARACTERS: who, where (position in frame), what they do, expression>.
<PROPS & BACKGROUND DETAILS: environment elements, positioned explicitly>.
<LIGHTING: secondary light sources, what they illuminate, color contrast with key light>.
<STYLE TEXTURE: painterly texture, depth, composition>. Ultra HD, 4K, cinematic composition.
```

## Negative prompt

Scene-specific additions:

```
extra people, extra animals, watermark, text, distorted anatomy, blurry spell effect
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
In the upper left background, a cat sits on a crate watching the spell, its eyes reflecting the
blue glow and faintly lit by it. The cool blue spell light softly falls on the gnome's face and
the cat's eyes, contrasting with the warm evening light. Rich painterly texture, dramatic depth,
engaging composition. Ultra HD, 4K, cinematic composition.
```

## Variant — black-and-white line art (laser printing)

For cards printed on black-and-white laser printers: tonal, painterly images
come out as gray mush or solid black blobs. Line art prints clean. Pure
outlines alone look flat, though — light hatching adds depth and prints fine.

**Style wording** (positive phrasing, style first):

```text
Black-and-white hand-drawn ink sketch on a plain white background, use pure
black ink lines, varying line weight, high contrast and detailed cross-hatching
for depth. Dense cross-hatching and stippling for shadows, subtle ink splatters.
```

**Allow hatching, skip dramatic lighting.** Fine parallel-stroke hatching
and sparse shading give the drawing depth and volume, and they print cleanly.
Words like *dramatic lighting, heavy shadows, glow, solid black areas,
painterly texture* pull the model into large dark filled areas that turn into
blobs on a laser printer. Keep any shading light, sparse and small.

**Structure adjustments:**

```
1. STYLE      – "Simple black line ink sketch, clean contour outlines, hatching for image depth."
2. SCENE      – location + objects only; no time-of-day or weather lighting
3. SUBJECT(S) – who/what, viewpoint, clothing, pose — contours with hatching
4. ACTION     – (only if expressing a spell) the ONE effect drawn as line or area (depends on the spell), consider using runes, radiating strokes, spell effect with its path from X to Y
5. DETAILS    – props/background, positioned explicitly, optionally add one more important unrelated character watching the scene from the background (e.g. cat when in city, spider when in a cave, rabbit when in wood - be creative, we want to add another entity to the image to make it a live scene, not dead boring image)
6. SHADE      – light hatching or sparse parallel strokes for depth, kept small and sparse
7. QUALITY    – "Clean linework, hatching for depth, clear readable shapes, clean uncluttered composition."
```

**Negative prompt addition** (append to the standard block):

```
solid black areas, heavy shading, dramatic lighting, gray wash, painterly texture
```

### Worked example — "Vicious Mockery", line-art variant

```text
Black-and-white hand-drawn ink sketch on a plain white background, pure black ink lines with varying line weight,
high contrast, detailed cross-hatching for depth, dense cross-hatching and stippling for shadows, subtle ink splatters.
A narrow town alley: in the foreground, seen from behind, a human woman bard in richly decorated clothing plays a small
ornate harp, elegant posture and slightly raised head, as she casts a spell — a wavy ray of runes and radiating strokes
arcs from the harp toward the head of a gnomish robber. The robber, the only other figure in the alley, stands backed
against a stack of crates, cowering, one hand holding up a dagger, a scarf wrapped over his hair, face wide-eyed with
fear, cross-hatching on the shaded side of his clothing. Wooden barrels and crates line the alley walls on either side,
drawn as outlines with hatching under the rims. In the upper left background, a cat sits on a crate watching the spell,
its ears perked. Clean linework, hatching for depth, clear readable shapes. Ultra HD, 4K, clean uncluttered composition.
```

Negative prompt: standard block + `solid black areas, heavy shading, dramatic lighting, gray wash, painterly texture`.

## Pre-submit checklist

- [ ] Style stated first, concrete and niche (not just "D&D style")
- [ ] Subject, clothing, pose, expression all described
- [ ] Game mechanics translated into visuals
- [ ] No negation words anywhere
- [ ] Under 200 words
- [ ] Positions explicit — nothing ambiguous about who is where
- [ ] Key light + magic light both named, with targets
- [ ] Quality suffix appended
- [ ] Aspect ratio chosen for the output format (3:4 for cards)
- [ ] Line-art variant only: light hatching allowed for depth, no dramatic-lighting/heavy-shadow vocabulary, no large black areas
