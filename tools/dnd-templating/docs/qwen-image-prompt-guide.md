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

Official (Chinese, from the README):

```
低分辨率，低画质，肢体畸形，手指畸形，画面过饱和，蜡像感，人脸无细节，过度光滑，画面具有AI感。构图混乱。文字模糊，扭曲。
```

Scene-specific additions (English, appended):

```
extra people, extra animals, watermark, text, distorted anatomy, blurry spell effect
```

## Settings

| Parameter        | Value                       |
| ---------------- | --------------------------- |
| aspect ratio     | 3:4 or 4:3 (portrait = cards) |
| num_inference_steps | 50                       |
| true_cfg_scale   | 4.0                         |
| seed             | fixed (for reproducibility) |
| negative_prompt  | see above                   |

Official ratio set: 1:1, 16:9, 9:16, 4:3, 3:4, 3:2, 2:3.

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

Negative prompt: official Chinese block + `extra people, extra animals, watermark, text, distorted anatomy, blurry spell effect`.

## Variant — black-and-white line art (laser printing)

For cards printed on black-and-white laser printers: tonal, painterly images
come out as gray mush or solid black blobs. Line art prints clean.

**Style wording** (positive phrasing, style first):

```text
Simple black line art, clean thin contour outlines on a plain white background,
like a coloring-book page. Mostly open white space, sparse linework.
Depth shown by overlapping outlines and varied line weight only.
```

**Skip the LIGHTING and STYLE TEXTURE sections.** Words like *light, shadow,
glow, tonal shading, cross-hatching, stippling, painterly texture, dramatic
lighting* pull the model into dark filled areas. In line art, "light" is just
ink on paper versus bare paper — say nothing about it.

**Structure adjustments:**

```
1. STYLE      – "Simple black line art, clean contour outlines on a plain white background."
2. SCENE      – location + objects only; no time-of-day or weather lighting
3. SUBJECT(S) – who/what, viewpoint, clothing, pose — described as contours
4. ACTION     – the ONE effect drawn as lines: an arc, a spiral, runes, radiating strokes, with its path from X to Y
5. DETAILS    – props/background, positioned explicitly, kept minimal
6. QUALITY    – "Sparse linework, open white space, clear readable shapes."
               + ", Ultra HD, 4K, clean uncluttered composition."
```

**Negative prompt addition** (append to the standard block):

```
shading, cross-hatching, stippling, solid black areas, gray tones, shadows, painterly texture
```

### Worked example — "Vicious Mockery", line-art variant

```text
Simple black line art, clean thin contour outlines on a plain white background, like a coloring-book page.
A narrow town alley drawn with sparse linework: in the foreground, seen from behind, a human woman bard in
richly decorated clothing plays a small ornate harp, elegant posture and slightly raised head as she casts
a spell — a wavy ray drawn as two curved parallel lines arcs from the harp toward the head of a gnomish
robber. The robber, the only other figure in the alley, stands backed against a stack of crates, cowering,
one hand holding up a dagger, a scarf wrapped over his hair, face wide-eyed with fear. Wooden barrels and
crates line the alley walls on either side, drawn as simple outlines. In the upper left background,
a cat sits on a crate watching the spell, its ears perked. Sparse linework, open white space, clear
readable shapes. Ultra HD, 4K, clean uncluttered composition.
```

Negative prompt: official Chinese block + `extra people, extra animals, watermark, text, distorted anatomy, blurry spell effect` + the line-art addition above.

## Pre-submit checklist

- [ ] Style stated first, concrete and niche (not just "D&D style")
- [ ] Subject, clothing, pose, expression all described
- [ ] Game mechanics translated into visuals
- [ ] No negation words anywhere
- [ ] Under 200 words
- [ ] Positions explicit — nothing ambiguous about who is where
- [ ] Key light + magic light both named, with targets
- [ ] Quality suffix appended
- [ ] Negative prompt in place
- [ ] Aspect ratio chosen for the output format (3:4 for cards)
- [ ] Line-art variant only: outlines-only wording, no lighting/texture/shading vocabulary
