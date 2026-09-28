# Little Laundry görsel üretim prompt standardı

Bu belge, projede üretilecek bütün bitmap görseller için zorunlu prompt çerçevesidir. Ana ekran resmi, oda arka planı, kıyafet, leke, ürün, efekt ve animasyon ana kareleri aynı çekirdeği kullanır. Repo içi SVG ikonlar ve Godot ile çizilen kontroller bu sürecin dışındadır; onlar [design-system.md](design-system.md) tokenlarını izler.

## Değişmeyen sanat yönetimi bloğu

Aşağıdaki blok her yeni üretim promptuna eklenir:

```text
Style/medium: original stylized 2.5D storybook game diorama; painterly realism with warm handcrafted character; believable wood, textile, wicker, foliage and matte enamel; clean mobile-readable silhouettes; polished production asset, not a flat stock vector and not a photograph
Lighting/mood: warm window daylight from upper left; calm, lived-in, caring and quietly playful; soft contact shadows and gentle depth; no dramatic rim light
Color palette: Little Laundry “Calm Workshop” palette — deep plum ink, warm ivory paper, dusty lavender, workshop green, muted amber, pale aqua, honey wood; restrained saturation
Perspective: front-facing or very slight top-down view; consistent soft perspective across the asset set
Constraints: preserve clear edges and generous safe padding; readable at small mobile size; no embedded UI; no readable text; no letters; no numbers; no brand; no logo; no watermark
Avoid: literal photography, glossy plastic mobile-game 3D, neon colors, harsh black outlines, anime styling, uncontrolled clutter, dramatic cinematic lighting, flat stock-vector look, illegible micro-detail
```

## Zorunlu prompt şeması

Promptlar bu sırayla yazılır; gereksiz satırlar çıkarılabilir ama `Constraints` ve `Avoid` bırakılamaz.

```text
Use case: <stylized-concept | ui-mockup | background-extraction>
Asset type: <game environment / garment cutout / product cutout / stain layer / effect frame / style exploration>
Primary request: <tek cümlede istenen görsel>
Scene/backdrop: <ortam veya genuine transparent background>
Subject: <tek ana konu ve zorunlu ayrıntılar>
Style/medium: <değişmeyen sanat yönetimi bloğu>
Composition/framing: <oran, kamera, konu yerleşimi, safe padding>
Lighting/mood: <değişmeyen blok>
Color palette: <değişmeyen blok + varlığa özel renk>
Materials/textures: <kumaş, kâğıt, ahşap, emaye gibi gerçek yüzeyler>
Animation continuity: <varsa önce/sonra karede değişmeyecekler>
Layer plan: <background / midground / focal object / foreground / light overlay; which pieces must move independently>
Pivot/anchor: <normalized anchor and rotation pivot for every animated layer>
Constraints: <alfa, kırpma, korunacaklar, metinsizlik>
Avoid: <değişmeyen blok + varlığa özel hatalar>
```

Metin gereken bir ekran görüntüsü taslağında metin sonradan Godot içinde eklenir. Yalnız fikir araştırması için UI mockup üretilirse bile sonuç doğrudan oyuna konmaz.

## Varlık aileleri

### Ana ekran / oda atmosferi

```text
Use case: stylized-concept
Asset type: game environment background
Primary request: a warm, lived-in boutique laundry workshop with the inviting material richness of the approved cozy atelier reference
Scene/backdrop: tall arched daylight window, one cream washer, honey-wood folding bench, open shelves with folded towels, restrained product bottles, wicker baskets and trailing plants; organized rather than empty
Subject: the room itself, with a deliberately quiet central gameplay area
Composition/framing: master composition safe for 9:16, 4:3 and 16:9 crops; important furniture stays inside the central 70%; edges may extend naturally; no focal detail behind UI zones
Materials/textures: dusty plaster wall, sun-warmed honey wood, matte cream enamel, soft folded cotton, woven wicker and natural leaves; painterly but believable
Layer plan: export empty room shell, window light, washer, furniture, shelves/towels, plants, foreground leaves and light overlay separately; never bake every moving object into one image
Pivot/anchor: plants pivot at stem base; hanging items pivot at hook; washer drum is a centered circular layer; light overlay uses the full canvas origin
Constraints: no garment in progress; no people; no text; no controls; crop-safe for phone and tablet; the playable center remains quiet; background contrast stays below foreground asset contrast
Avoid: chaotic shelves, illegible tiny props, sterile showroom symmetry, photographic depth of field, dark corners
```

Onaylanan ana ekran iki sabit zeminden ve ayrı dekor katmanlarından kurulur: telefon için 9:16 `atelier_room_portrait_v01.png`, yatay ekran için 4:3 `atelier_room_base_v01.png`. Ekran yönüne göre uygun kaynak seçilir; hiçbir zemin esnetilmez. Hareketli makine, masa ve bitki katmanlarının gerçek yerleşim/pivot değerleri `assets/art/home/home_scene.motion.json` içinde tutulur.

### Kâğıt UI yüzeyleri

Onaylanan ilk görseldeki başlık, görev ve alt alan kartları görsele gömülmez. `assets/art/ui/torn_paper_wide_v01.png` başlık/görev oranı, `torn_paper_nav_v01.png` alt alan kartı oranı için kullanılır. Metin, ikon, kilit durumu ve düğmeler Godot tarafından çizilir. Bir kâğıt dokusu kendi hedef oranından başka bir orana dokuz-dilimle zorlanmaz; farklı oran yeni yüzey ailesidir.

### Kıyafet kesiti

```text
Use case: background-extraction
Asset type: transparent garment game asset
Primary request: one complete <garment> made from <fabric>, prepared for a tactile laundry-care game
Scene/backdrop: genuinely transparent background
Subject: one garment only; full silhouette; fabric-specific seams, weave and natural soft folds
Composition/framing: centered; front or very slight top-down view; 12% transparent padding on every side; nothing cropped
Materials/textures: recognizable <cotton / silk / wool / denim> with restrained painted texture
Animation continuity: silhouette, camera, light and scale must match the clean/stained/foldable variants
Layer plan: garment base, stain overlay, highlight/shadow overlay and foldable regions stay separate
Pivot/anchor: center-bottom registration point plus documented fold pivots
Constraints: genuine alpha; clean edge without halo; no hanger; no hand; no table; no label text; no stain unless requested
Avoid: fashion photography, mannequin shape, deep wrinkles, asymmetrical perspective, floating accessories
```

### Ürün kesiti

```text
Use case: background-extraction
Asset type: transparent care-product game asset
Primary request: one clearly recognizable <product> container for a small mobile inventory tile
Scene/backdrop: genuinely transparent background
Subject: one container with a distinctive silhouette and material; generic unbranded packaging
Composition/framing: centered, straight-on, 16% transparent padding, strong thumbnail silhouette
Animation continuity: camera, light, scale and container identity remain unchanged between idle, selected and applied states
Layer plan: container body, cap/nozzle and liquid/highlight are separate only when the product application animates
Pivot/anchor: bottom-center registration point and an additional pour pivot at the cap/nozzle
Constraints: genuine alpha; no readable label; no letters; no numbers; no logo; no loose props
Avoid: commercial packaging, medical branding, glossy render, multiple containers
```

### Leke katmanı

```text
Use case: background-extraction
Asset type: transparent stain overlay
Primary request: one <stain type> mark readable as a mobile-game overlay
Scene/backdrop: genuinely transparent background
Subject: irregular organic stain with a distinctive outline, center density and feathered edge appropriate to the substance
Composition/framing: centered square canvas; 25% transparent padding; no fabric beneath it
Animation continuity: outline, center and texture seed remain stable while only opacity/spread changes with cleaning progress
Layer plan: stain color body and wet/specular highlight are separate when the recipe changes moisture
Pivot/anchor: normalized stain center plus the garment contact anchor used by the recipe
Constraints: genuine alpha with soft internal transparency; visible at 48–120 px; color remains distinct from other stain families
Avoid: paint splatter cliché, perfect circle, opaque sticker edge, background cloth, shadow beneath the stain
```

### Organik efekt / animasyon ana karesi

```text
Use case: background-extraction
Asset type: transparent game effect frame
Primary request: <foam / water / powder / fabric fold accent> at animation moment <start / action / settle>
Scene/backdrop: genuinely transparent background
Subject: one restrained effect that reveals rather than hides the garment
Composition/framing: centered around a documented anchor point; generous alpha margin; consistent scale across the frame set
Animation continuity: camera, light, anchor, silhouette language and palette remain identical; change only the described motion state
Layer plan: effect body, droplets/particles and highlight are separate when they use different timing
Pivot/anchor: normalized center and the exact contact point on the garment
Constraints: genuine alpha; no garment baked in; no hand unless the mechanic explicitly requires it; no text
Avoid: particle explosion, magical glow, opaque cloud, frame-to-frame style drift
```

## Animasyon üretim kuralı

Bir animasyon için önce tek bir onaylı ana kare üretilir. Sonraki karelerde prompt her seferinde şu değişmezleri tekrarlar: kamera, ölçek, ışık yönü, palet, anchor, nesne kimliği ve alfa. Her iterasyonda yalnız tek hareket durumu değiştirilir. Üretilen kareler doğrudan zamanlama yerine referans olabilir; mümkün olduğunda gerçek animasyon Godot içinde deterministik yapılır.

### Animasyon paket sözleşmesi

Hareket ihtimali olan hiçbir sahne tek parça görsel olarak teslim edilmez. Her paket şunları içerir:

- Sabit arka plan ve ön atmosferden ayrı hareketli katmanlar.
- Bütün katmanlarda aynı tuval ölçüsü veya açıkça tanımlanmış normalize anchor.
- Her hareketli katman için `pivot_x`, `pivot_y`, varsayılan ölçek ve z-sırası.
- Döngü türü: `idle`, `action`, `success`, `error` veya `transition`.
- Başlangıç/eylem/yerleşme ana kareleri; kareler arasında değişmemesi gerekenler.
- Gerçek alfa, taşmayan kenar ve animasyon sırasında gerekli güvenli pay.
- Godot’ta tween/iskelet ile hareket edecek parça için tek temiz master; yalnız organik biçim gerçekten değişiyorsa kare dizisi.

Önerilen dosyalar: `scene_home_bg.png`, `scene_home_plant_fg.png`, `scene_home_washer_drum.png`, `scene_home_light_overlay.png` ve bunlarla aynı klasörde `scene_home.motion.json`.

## Dosya ve varyant kuralı

- Kaynak adları İngilizce `snake_case`: `garment_wool_sweater_v01.png`.
- Onaylanmamış varyant mevcut dosyanın üstüne yazılmaz; `v02`, `v03` kullanılır.
- Şeffaf varlıklar PNG ve gerçek alfa taşır.
- Oda master’ı ile kırpılmış çıktılar ayrı tutulur: `_master_4x3`, `_portrait_9x16`, `_landscape_16x9`.
- Her kabul edilen varlığın son promptu aynı isimli `.prompt.md` kaydında veya bu belgenin varlık manifestinde saklanır.
- UI içinde kullanılan dosya `assets/` altında olmalıdır; yalnız üretim aracının çıktı klasöründe bırakılamaz.

## Üretim öncesi kontrol

- Varlık gerçekten bitmap olmak zorunda mı; SVG veya Godot çizimi daha doğru olur mu?
- Kullanıldığı ekran ve hedef boyut belli mi?
- Şeffaflık, kırpma ve safe-padding tanımlı mı?
- Aynı ailedeki referans varlığın rolü açıkça yazıldı mı?
- Prompt değişmeyen sanat yönetimi bloğunu içeriyor mu?

## Kabul kontrolü

- Silüet 64 px önizlemede ayırt ediliyor.
- Işık sol üstten ve diğer varlıklarla tutarlı.
- Palet tokenlara yakın; doygunluk odağı çalmıyor.
- Kenarlarda halo, yanlış alfa veya kırpılma yok.
- Metin, harf, sayı, logo ve filigran yok.
- Telefon 9:16, tablet 4:3 ve yatay 16:9 kullanımında ana konu korunuyor.
- Varlık oyun içi gerçek ekran görüntüsünde değerlendirildi; yalnız beyaz fonda onaylanmadı.
