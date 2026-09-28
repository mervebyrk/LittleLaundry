# Konsept üretim promptları

Dört görsel de yerleşik `imagegen` aracıyla üretildi.

## `cozy-atelier-reference-v01.png` · onaylanan ana referans

```text
Use case: ui-mockup
Asset type: high-fidelity mobile game home-screen concept
Primary request: create a polished portrait mobile home screen concept for Little Laundry's “Sakin Atölye / Calm Workshop” direction
Scene/backdrop: a calm boutique laundry workshop with an arched daylight window, one cream front-loading washer, a simple honey-wood folding bench, a tiny product shelf and one plant; uncluttered dusty-lavender wall and warm wood floor
Subject: the central room vignette is the hero; no garment in progress and no people
Style/medium: original 2D/2.5D game illustration; warm gouache and cut-paper feel; clean readable silhouettes; restrained low-frequency paper and fabric texture; softly rounded shapes; polished production UI mockup, not generic concept art
Composition/framing: 9:16 portrait mobile screen; top status bar, generous centered room scene, lower paper task card, and three compact secondary navigation tiles; clear hierarchy and thumb-friendly spacing
Lighting/mood: gentle daylight from upper left; calm, caring, quietly playful; soft contact shadows
Color palette: deep plum ink, warm ivory paper, dusty lavender, workshop green, muted amber, pale aqua and honey wood; restrained saturation
Materials/textures: believable wood, folded cotton, wicker, foliage, matte wall and cream enamel
Text (verbatim): "Little Laundry", "Çamaşırhanen", "Biraz özen, biraz huzur.", "Kaldığın yerden devam", "Devam et", "Leke Kitabı", "Dolap", "Oda"
Constraints: one workshop-green primary action only; 48 px-feeling touch targets; room art stays visually dominant; readable Turkish typography; practical shippable layout; no brand marks beyond the given game title; no watermark
Avoid: glossy plastic 3D, neon, harsh black outlines, anime styling, excessive UI cards, fake phone hardware, tiny labels, bottom-tab-bar clichés
```

Bu ilk keşif promptu tek parça konsept üretmiştir. Üretim assetlerinde güncel [katman ve animasyon sözleşmesi](../asset-prompt-guide.md#animasyon-paket-sözleşmesi) ayrıca uygulanır.

## `calm-workshop-home-v01.png`

```text
Use case: ui-mockup
Asset type: high-fidelity portrait mobile game home-screen concept
Primary request: create a calm, practical Little Laundry home screen in the same flat 2D visual language as a polished cozy mobile puzzle game
Scene/backdrop: extremely simple dusty-lavender wall and honey-wood floor; one small arched pale-aqua window, one cream front-loading washer, one plain folding bench, one tiny two-bottle shelf, one small plant; no other decor
Subject: a compact centered laundry-room vignette, clearly secondary to the UI hierarchy but still warm and recognizable; no garment in progress and no people
Style/medium: FLAT 2D editorial game illustration; simple geometric cut-paper shapes; very subtle gouache paper texture; crisp readable silhouettes; minimal shading; explicitly no 3D, no photorealism, no realistic interior rendering
Composition/framing: 9:16 portrait mobile screen; compact top bar; large breathing space around the centered room vignette; one ivory task card in the lower third; three equal secondary navigation tiles at the bottom
Lighting/mood: soft flat daylight from upper left; calm, caring, quietly playful
Color palette: deep plum ink #463A57, ivory paper #FFF9EF, dusty lavender #F1E6F2, workshop green #5D9678, muted amber #D89D32, pale aqua and honey wood; restrained saturation
Text (verbatim): "Little Laundry", "Çamaşırhanen", "Biraz özen, biraz huzur.", "Kaldığın yerden devam", "Devam et", "Leke Kitabı", "Dolap", "Oda"
Constraints: only the specified text; one workshop-green primary button; 48 px-feeling touch targets; clean Turkish typography; practical shippable layout; no decorative slogans; no writing inside room art; no logos; no watermark
Avoid: photorealism, 3D render, realistic sunlight, detailed city view, rugs, baskets, framed quotes, hanging fabric, dense shelves, many plants, glossy materials, excessive cards, fake phone hardware, bottom navigation bar
```

## `stain-care-v01.png`

```text
Use case: ui-mockup
Asset type: high-fidelity portrait mobile game stain-care screen concept
Primary request: create a practical shippable screen concept for Little Laundry's stain-removal step, following a calm tactile workshop design system
Scene/backdrop: very quiet warm-ivory and pale dusty-lavender workshop backdrop with one simple honey-wood care table; almost no decorative props
Subject: one large complete white button-up shirt centered above the table, with a clearly visible dried coffee-ring stain; the garment is the dominant focal object
Style/medium: FLAT 2D editorial game illustration with subtle gouache paper texture and cut-paper layering; crisp clean silhouettes; minimal shading; explicitly not 3D, not photorealistic, not an interior render
Composition/framing: 9:16 portrait mobile game UI; compact top bar with back button, screen title, heart and coin counters; large uncluttered garment stage; directly below it a four-step recipe strip; bottom third contains one ivory task panel with a short instruction, three large product choices, help button, and one full-width primary action
Lighting/mood: gentle flat daylight from upper left; calm, caring, quietly playful
Color palette: deep plum ink #463A57, ivory paper #FFF9EF, dusty lavender #F1E6F2, workshop green #5D9678, muted amber #D89D32, pale aqua and honey wood; restrained saturation
Text (verbatim): "Lekeyi Çıkar", "Gliserin kullan", "Kurumuş kahveyi yeniden yumuşatır.", "Sıvı sabun", "Safra sabunu", "Gliserin", "Lekeye uygula"
Constraints: one green primary action only; 48 px-feeling touch targets; strong hierarchy; readable Turkish typography; no text on the garment or product packaging; only the specified UI text; no logo; no watermark
Avoid: photorealism, 3D render, detailed room scene, shelves, plants, glossy materials, neon, harsh black outlines, anime, excessive cards, fake phone hardware, tiny text, decorative clutter
```

## `responsive-comparison-v01.png`

```text
Use case: ui-mockup
Asset type: responsive game UI comparison board
Primary request: show how the same Little Laundry stain-care screen adapts across a portrait phone, portrait tablet, and landscape tablet under the “Calm Workshop” design system
Scene/backdrop: clean warm-ivory presentation board with three device canvases floating without hardware frames
Subject: each canvas shows the same white shirt with a coffee stain, the same four-step recipe, and the same product-choice task panel; demonstrate hierarchy and layout adaptation rather than different content
Style/medium: flat 2D product-design presentation with subtle gouache and cut-paper game art; crisp practical UI; minimal shading; not photorealistic and not 3D
Composition/framing: wide 16:9 comparison; portrait phone on left, portrait tablet centered, landscape tablet on right; phone stacks stage above task panel; portrait tablet uses a wider centered single column; landscape tablet places garment stage left and task panel right
Lighting/mood: calm neutral presentation; gentle paper texture only
Color palette: deep plum ink #463A57, ivory #FFF9EF, dusty lavender #F1E6F2, workshop green #5D9678, muted amber #D89D32, pale aqua and honey wood
Text (verbatim): "PHONE", "TABLET", "LANDSCAPE", "Lekeyi Çıkar", "Gliserin kullan", "Lekeye uygula"
Constraints: preserve one green primary action on each canvas; large touch targets; practical readable hierarchy; the garment stays dominant; show generous safe margins; only the specified text; no logos; no watermark
Avoid: device bezels, hands, photographic mockup, 3D render, glossy presentation, busy room decor, tiny annotation text, neon, excessive cards, three unrelated screens
```
