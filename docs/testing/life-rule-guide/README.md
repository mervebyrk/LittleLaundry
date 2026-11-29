# #63 — Can kuralı rehberi doğrulaması

Kaynak: release/v0.2.0@055aa9105330c27ec394a99b1d99a6b91b1f541e.
Testler aynı kaynakta, önceden import edilmiş `/private/tmp/littlelaundry-legacy-variant` çalışma dizininde çalıştırıldı. Belge branch’inde scripts/scenes/tools/project.godot değişikliği yoktur.

- `Godot --headless --path <kaynak> --script res://tools/test_product_life_policy.gd`: 31 kontrol, 0 hata, çıkış 0. Yeni/eski ürün onayı, JSON devamı, doz/kalite ve ipek hasarı.
- `Godot --headless --path <kaynak> --script res://tools/run_tests.gd`: PASS 37 genel regresyon grubu, çıkış 0. Yanlış kumaş, sıcak su, hassas yıkama, kurutma öğretimi ve kayıt kontrolleri dahildir; ham günlük `general.log`.
- `Godot --path <kaynak> --script res://tools/test_product_life_policy_ui.gd`: 84 kontrol, 0 hata, çıkış 0; ham günlük `product-ui.log`. Render edilmiş masaüstü Godot ve gerçek InputEvent pointer girdileri, TR/EN × 320×568/844×390. Öğretim, yanlış ürün, diskten devam ve ücretsiz Tuzaklar bilgisi.
- Ekran görüntüleri yerel `/tmp/ll-fix29-product-ui/`; `320-tr-teaching.png` görsel olarak incelendi. Bunlar otomatik masaüstü kontrolleridir; manuel oynanış/fiziksel telefon testi değildir.
- `git diff --check`: geçti.

Kaynak karşılaştırması: `GameState.apply_formula`, `identify_fabric`, `run_wash_program`, `dry_current`, `_penalize_wrong_move`, `_lose_life`, `announce_rule`, `rule_armed`, `_told_rule_life`; `EconomyRules.PENALTY_*`; `StainCatalog.damages_fabric`; `Main._maybe_rule_notice`. Can başına 30 dakika ve sipariş başına 2 can sınırı değiştirilmedi.

Yalnız rehberin bölüm 2 hata tablosu ve bölüm 3 ürün/can açıklamaları düzeltildi. Diğer eski ekonomi/mağaza bölümlerinin tam güncelliği bu işin kabulü değildir.
