# PR #21 — gerçek teslimle bölüm ilerlemesi

Issue: https://github.com/mervebyrk/LittleLaundry/issues/2
PR: https://github.com/mervebyrk/LittleLaundry/pull/21
Branch: `issue/2-chapter-progression` → `release/v0.2.0`; upstream yok.

Altı bölümlük hedef motoru gerçek GameState teslimine bağlandı. Tarif, program ve
kurutma kanıtları olmadan hedef sayılmaz. Düşük kalite ve yardım tamamlanan içeriği
geçersiz yapmaz. Aynı sipariş tekrar sayılmaz; aynı teslim yeni açtığı bölüme taşmaz.
Ana ekran ve teslim fişi bölüm/hedef özetini TR/EN gösterir. Kayıt v8 bölüm, sipariş
kimliği ve bakım kanıtlarını korur; JSON sonrası devam ve tekrar olay test edildi.

## Testler

- Saf hedef motoru: PASS.
- Gerçek GameState bakım/teslimiyle altı bölüm ve JSON devam: PASS.
- Mevcut 37 regresyon paketi: PASS.
- Görünür Godot penceresinde gerçek fare girdileriyle ilk sipariş oynanışı; komut:
  `/Applications/Godot.app/Contents/MacOS/Godot --path . --script tools/test_chapter_ui_playthrough.gd`.
  Sonuç: PASS, 45 kontrol, macOS/OpenGL. Fişte “Yeni bölüm açıldı!” ve bölüm 2 / 0/3 hedef metni doğrulandı. Ekran görüntüleri `/tmp/ll-chapter-playthrough`.

## Kalan bağımlılıklar

#3 bölüm havuzu/garantili hedef siparişi; #6 eski kayıt haklarının göçü ve güvenli disk
yazımı; #16 tam harita; #19 kapsamlı sonuç ekranı. Eski üretici ve zorluk eşiği henüz
bölüm kataloğuna geçirilmedi. Debug hedef atlama kabulü de açık. Issue #2 bu kalan
kabuller bitmeden kapatılmaz. PR açık tutulur; otomatik release/main merge yapılmaz.
