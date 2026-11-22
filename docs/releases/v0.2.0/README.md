# v0.2.0 — Birleşmiş release adayı

23 Kasım 2026: Kullanıcı onayıyla #51/#52/#53 de release’e alındı.
Güncel kaynak `b5c3a02`; [23 Kasım entegrasyon raporu](nov23-integration-report.md).
Main merge/tag/yayın yapılmadı. Güncel release üzerinde21 model grubu geçti;
altı bölüm1444/0 (10 sipariş,16 diskten dönüş) ve arka plan591/0
(83 kontrol noktası) ile tamamlandı. 23 Kasım onaylı #8 dilimleri entegredir.

## İnceleme bekleyen ek paket

#8 stokta bekleyen ücretli işe raf kurtarmasından dönüş: `issue/8-paid-stock-recovery`,
uygulama `39f792b`, base `7336330`; upstream yok.22/22 model ve783/0 native kontrol.
[PR paketi](pr-8-paid-stock-recovery.md) kullanıcıyla test/inceleme bekler;
**release'e entegre değildir**. Açık #55 tarihî varyant düzeltmesinden bağımsızdır.
Bu ek paket geniş #8 kapsamını kapatmaz.

## 20 Kasım temel entegrasyonu

20 Kasım 2026: Kullanıcı onayıyla23 geliştirme PR’ı `release/v0.2.0` içine
merge commitleriyle alındı. Kaynak `189fc01`; main `11f8ef8` kaldı.
Yeni issue/release branch’lerinde upstream yok. Main merge/tag/yayın yapılmadı.

| Issue | Release’e alınan kapsam | PR |
|---|---|---|
| #2 | Altı bölüm, hedef kataloğu, gerçek teslim ve garantili ilerleme | #21,#34,#41 |
| #3 | Bölüme uygun ana sipariş üretimi ve ortak içerik erişimi | #22,#35 |
| #6 | Atomik kayıt, göç ve eski hakların korunması | #23 |
| #4 | Bölümle açılan ücretsiz tarif defteri | #24 |
| #16 | Bölüm haritası ve hedef bağlantıları | #25 |
| #5 | Başlangıç seti, stok kurtarması, güvenli paket alımı | #27,#36 |
| #15 | Kesirli sarf/net ve sürümlü ödül teklifi | #28,#37 |
| #29,#30 | Zararsız yanlış ürün/can ve eski alım olayı düzeltmeleri | #31 |
| #26 | Mobil sonuç düzeni | #32 |
| #17 | Sade ana ekran, üç sekme ve ayrılmış mağaza | #33,#39 |
| #19 | Görünen teklif/gerçek ödeme, fiş ve tamamlanan hedef | #38,#42 |
| #18 | Bakım/Makine/Teslim, dokunma alternatifi ve kesintiden devam | #40,#43 |
| #44 | Sonuç/ürün/bölüm metninin sadeleştirilmesi | #45 |
| #46 | Android QA build’i ve iOS hazırlığı; fiziksel kabul bitmedi | #47 |
| #20 | Büyük yazı taşmaları, kontrast ve48px düğme hedefleri | #48 |
| #8 | Kalıcı çorap teklifi, ücretsiz yönlendirmeli pratik, doğrudan ücretli varyant bakımı | #51,#52,#53 |

Bu tablo uygulanan dilimin entegrasyonudur; geniş issue kapsamını otomatik
kapatmaz. #8’in yeni ücretli/pratik/teklif dilimleri de entegredir; #14’ün dört türünün
tamamı ve geniş #8 kapsamı bitmiş değildir.

Gerçek merge commitleri, kaynak ağaç doğrulaması ve test sınırları:
[integration-report.md](integration-report.md).
Makine tarafından okunabilir kanıt: `docs/testing/release-integration/`.

## 20 Kasım kabulü — tarihsel kaynak189fc01

- [x]23 PR’ın kaynak/merge commitleri release geçmişinde.
- [x] Birleşmiş release üzerinde18 model/kayıt/ekonomi grubu.
- [x] Altı bölüm:1606 kontrol,11 gerçek InputEvent siparişi,17 diskten devam.
- [x] Android QA189fc01 imza, içerik,ARM64 ve16KB hizalama denetimi.
- [x]12 native UI grubu:7997 kontrol/0 hata; bağımsız PCK açılışı13/0.
- [ ] Gerçek Android/iOS, ekran okuyucu ve güvenli alan kabulü (#46/#20).
- [ ] Main’e alınma ve yalnız gerçek main commitinde sürüm etiketi.

Önceki kaynağın QA APK’sı ana checkout’ta (yeni b5c3a02 kaynağını içermez):
`exports/mobile/LittleLaundry-0.2.0-qa-189fc01.apk` (Git dışı).
iOS Team ID ve tam Xcode yok; cihaz preflight’ında yetkili Android0.
Bu engeller otomatik masaüstü testiyle tamamlandı sayılmaz.

Ürün sınırı [scope.md](scope.md); süreç
[release-workflow.md](../../development/release-workflow.md).
