# PR #22 — #3 garantili bölüm siparişleri

Issue: https://github.com/mervebyrk/LittleLaundry/issues/3
PR: https://github.com/mervebyrk/LittleLaundry/pull/22
Branch: `issue/3-order-generation` → `release/v0.2.0`; upstream yok.
Bağımlı taban: #21 / `125fc10`; önce #21 sonra #22 alınmalıdır. Otomatik merge yok.

Yeni ana sipariş açık bölümün ilk eksik hedefini karşılar. Kapalı giysi/tarif dolgu
olarak da üretilmez. Bir yeni tarif ve ileri bölümlerde bilinen ek lekeler sunulur.
Mevcut sepet, kimlik ve hedef bilgisi bölüm açılması/save-load ile yeniden üretilmez.
Geliştirici bölüm atlama açık işi yeniler; tek hedef tamamlama altın ve mevcut sipariş
kimliğini değiştirmez. Yardımcı worktree sonunda detached bırakılır.

## Gerçek test sonuçları

- `test_chapter_orders.gd`: PASS, 200 seed ve 2.048 garantili sipariş.
- `test_chapter_progression.gd` ve `test_chapter_delivery.gd`: PASS.
- `run_tests.gd`: PASS, 37 regresyon grubu.
- Görünür macOS/OpenGL Godot penceresinde otomatik gerçek fare girdileri: PASS,
  51 kontrol. İlk teslim → bölüm 2 → garantili yağ hedefi doğrulandı. Manuel test değildir.
  Sonuç logu `/tmp/ll-issue3-ui.log`; ekran görüntüsü
  `/tmp/ll-chapter-playthrough/04-guaranteed-next-order.png`.

## Açık kabuller

Sıfır kaynakta reklamsız kazanma/ürün alımı #5/#8; eski kayıt haklarının göçü ve güvenli
disk yazımı #6; dört yeni küçük iş #14. Bu uçtan uca kabuller tamamlanmadan #3
kapatılmaz. Issue kullanıcıya atanıp yapılanlar/testler yazıldı. Yeni yinelenen issue
oluşturulmadı. GitHub push ve açık taslak PR #22 tamamlandı; release/main değişmedi.
