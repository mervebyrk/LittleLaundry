# Güncel kabul — 23 Kasım 2026

#51/#52/#53 kullanıcı onayıyla release'e alındı; kaynak `b5c3a02`.
21 model grubu geçti. Altı bölüm1444/0,10 sipariş ve16 diskten dönüş;
arka plan/kayıt591/0 ve83 kontrol noktasıyla tamamlandı.
Güncel sonuç [23 Kasım raporunda](nov23-integration-report.md) tutulur.
Eski APK/PCK sonuçları bu yeni kaynağa taşınmış kabul edilmez. Fiziksel cihaz,
main merge ve etiket hâlâ açıktır. Yeni #8 kayıt düzeltmesi ayrı PR'dır.

---

# v0.2.0 kabul kaydı — 20 Kasım 2026

Test edilen birleşmiş release: `189fc01`.23 geliştirme PR’ı bu committe
birleşti; kaynak ağacı son PR #48 ile aynı. Kullanıcı branch birleşimini onayladı.
Bu onay gerçek cihazda oynanış/erişilebilirlik testi yapılmış sayılmaz.

## Otomatik doğrulama

- [x]18 model/kayıt/ekonomi grubunun birleşim öncesi ve sonrası kabulü.
- [x] `test_final_chapter_chain_ui.gd`: Final chapter chain UI: 1606 checks, 0 failures, 11 orders, 17 restarts
- [x] `test_final_chapter_replay_ui.gd`: Final chapter replay UI: 18 checks, 0 failures
- [x] `test_supply_sort_ui.gd`: Supply sort pointer UI: 214 checks, 0 failures
- [x] `test_recovery_ui.gd`: Wash-only sock UI: 70 checks, 0 failures
- [x] `test_purchase_routes_ui.gd`: Purchase routes UI: 80 checks, 0 failures
- [x] `test_release_receipt_goals_ui.gd`: Release receipt goals UI: 328 checks, 0 failures
- [x] `test_delivery_results_ui.gd`: Delivery results UI: 525 checks, 0 failures
- [x] `test_background_resume_ui.gd`: Background resume UI: 590 checks, 0 failures, 83 checkpoints
- [x] `test_mobile_navigation_ui.gd`: Mobile navigation UI: 430 checks, 0 failures
- [x] `test_home_layout_ui.gd`: Home layout UI: 352 checks, 0 failures
- [x] `test_work_large_text_ui.gd`: Work large text UI: 1912 checks, 0 failures, 64 views
- [x] `test_mobile_header_ui.gd`: Mobile header UI: 1872 checks, 0 failures, 56 views
- [x] Kaynak klasöründen bağımsız PCK açılış/girdi testi:13/0.

Altı bölüm testinde11 gerçek InputEvent siparişi,17 diskten yeni sahneye
devam ve1606 kontrol geçti. Animasyon0.1 ölçek/yıkama1 saniye test ayarıdır;
stok/altın/kalite/bölüm hedefi eklenmez. Bu hız gerçek oyuncu süresi değildir.
Arka plan590/83 kontrolü desktop bildirim/snapshot testidir;83 gerçek süreç
öldürme veya mobil OS/pil kesilmesi testi değildir.

## Dış ortam ve kullanıcı kabulleri

- [x] Android QA APK189fc01 üretildi; imza v2/v3,ARM64,içerik ve16KB hizalama geçti.
- [ ] Gerçek Android cihazda oynanış: preflight0 yetkili cihaz.
- [ ] Gerçek iOS export/cihaz: Team ID ve tam Xcode yok.
- [ ] Gerçek platform yazı ölçeği, ekran okuyucu, güvenli alan ve sistem geri davranışı.
- [ ] Son görünüm/kullanımın kullanıcı tarafından gerçek telefonda değerlendirilmesi.
- [ ] Main’e alınma ve gerçek main commitinde versiyon etiketi.

Cihaz listesi [mobile-device-testing.md](../../development/mobile-device-testing.md).
Güncel kanıt ve merge listesi [integration-report.md](integration-report.md).
Eski dilimlerin tarihsel sonuçları ilgili `pr-*.md` paketlerinde korunur;
onların koşuları bu birleşmiş sürümün yeni sonucu diye sunulmaz.
