# İlk sipariş için hikâye kitabı katmanları

Yetkili stil kaynağı:
`docs/art-direction/v0.3.0/approved-style/user-selected-reference.png`.
Etiketlenmiş eski S1/S2 panoları kaynak değildir.

- `workshop_room_v01.png`: bu referansla built-in imagegen üzerinden üretilen,
  ayrı kontrol edilmiş oda katmanı. İçinde makine, bakım masası, giysi veya UI
  yoktur. Duvar/zemin birleşimi yaklaşık y=0.558. Özgün çıktı korunmuştur.
- `washer_v01.svg`, `table_v01.svg`, `plant_v01.svg`: düzenlenebilir özgün
  vektör prop'lar. Konumları mevcut HomeRoom zemin koordinatından hesaplanır;
  arka plan resmi içine gömülmezler.
- `paper_*_v01.svg`: düzenlenebilir krem kâğıt/ince kontur/botanik çerçeveler.
- `assets/reference/shirt.svg`: mevcut etkileşim geometrisi ve viewBox korunarak
  sıcak kontur/ivory kumaş ve büyük sade kıvrımlarla güncellendi. Leke ayrı kalır.

Ortak renk/ölçüler `scripts/design_tokens.gd`, kart ve düğme üretimi mevcut
`Main._panel_style`, `_style_button`, `_focus_ring` yardımcılarından gelir.
Fırça yalnız `action_id == brush` için gösterilir; tahta sırt üstte, kıl uçları
kumaş tarafında. Model işlemleri görsel animasyon callback'lerine taşınmadı.

Blender sahnesi değiştirilmedi; bu pilot 2D katmanlardan oluşur. Ücretli eklenti
veya ayrı API/üretim kredisi satın alınmadı. Bütün kozmetik ve defter çizimlerinin
yenilenmesi bu ilk sipariş pilotunun tamamlanma iddiasına dahil değildir.

## Ekran oranına göre atölye arka planları

`workshop_room_wide_v01.png` geniş yatay telefon kadrajıdır
(1672×941). `workshop_room_tablet_v01.png` 4:3 yatay tablet kadrajıdır
(1448×1086). Dikey ekranlar mevcut `workshop_room_v01.png` çizimini
kullanır. Makine, masa ve yer bitkisi ayrı çalışma zamanı katmanlarıdır.

İki yeni PNG, yerleşik ImageGen aracıyla `workshop_room_v01.png`
referans alınarak üretildi. Kullanılan istemler:

**Yatay telefon**

> Production 2D game background only. Create the WIDE HORIZONTAL REFRAME of this exact existing hand-illustrated Turkish laundry atelier, landscape 16:9 or wider, with the same muted dusty lavender textured plaster, warm amber plank floor, ink outlines in warm brown and subtly watercolored paper. Same left tall wood-framed sunlit window, creamy flower pitcher and cloth on the sill, and right wall-mounted narrow wooden shelf with ivory/sage towels and a trailing plant. Recompose these built-in elements to be fully visible within a wide game camera: window and pitcher in the leftmost 22 percent, shelf and trailing plant at the right around x=76–93 percent in the upper wall, central wall open for runtime props. Camera orthogonal to the back wall, no side wall, horizontal straight baseboard across the entire frame with the TOP of the baseboard at about 57 percent frame height, clear honey toned open wood plank floor filling lower 43 percent, receding plank lines, soft oblique daylight on left. Keep both frame edges calm so a 4:3 crop still has recognizable composition. Scene only, no washing machines, no table, no freestanding objects on the floor, no people, no text, no graphics, no borders. This is the same room in the supplied reference, at another aspect ratio, not a new visual style. Crisp handmade outlines and quiet repeat-free natural watercolor paper texture.

**Yatay tablet**

> Production 2D game background only, landscape TABLET aspect ratio 4:3 (e.g. 1400 by 1050). Reframe the exact same laundry workshop from the reference for 4:3: warm dark ink outline, dusty lavender watercolor plaster and warm amber plank floor in quiet illustrated paper texture. Fully framed left sunny wood window and cream floral pitcher within x=7–25%, right mounted towel shelf and trailing sage plant within x=73–93%, central wall open. Back wall front-on, straight horizontal baseboard from edge to edge with top at approximately 58 percent of frame height; bare perspective floor beneath. Keep built-in features well inside the side margins so center crops retain them. No washing machine, floor furniture, characters, text, badges, labels, logos, borders, or UI. Fixed architecture only. This is the approved reference room recomposed for a landscape tablet, same exact storybook color temperature and finish.
