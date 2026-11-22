# v0.2.0 — Birleşmiş release adayı

23 Kasım 2026: Kullanıcı onayıyla #51/#52/#53 ve stok kurtarma #56 release'e
alındı. Güncel üretim/test kaynağı `3da3437`; [son birleşim raporu](stock-recovery-integration-report.md).
Birleşmiş kaynakta22/22 model ve1792/0 native kontrol geçti: kurtarma264,
yan iş geçişi70 ve altı bölüm1458 (10 gerçek sipariş,16 diskten yeni sahne).
Main merge/tag/yayın yapılmadı. Önceki23 Kasım kaynağı b5c3a02'nin arka plan591/0
sonucu tarihsel olarak [önceki raporda](nov23-integration-report.md) korunur;
son kaynakta yeniden çalıştırılmış gibi sunulmaz.

## Stok kurtarma birleşimi — 23 Kasım

Kullanıcı “Evet, akış anlaşılır” ekran kabulünden sonra release birleşimini açıkça
istedi. PR #56 merge commit’i `3da343761a58bdb0d054c9f0a34e1ba594b1c1b3` ile
release'e alındı. Stok bekleyen ücretli işe raf kazancı→paket alımı→aynı adıma dönüş
artık entegredir. Üst #8/#5 kapsamları tamamen bitmediğinden açık kalır.
[Birleşim ve regresyon raporu](stock-recovery-integration-report.md).

Açık #55 tarihî varyant düzeltmesi bu birleşime dahil değildir. Yeni #57 model
araştırması ayrı branch/PR'da incelenir; uygulama `528a8d5`, release'e alınmadı.
Main/tag/yayın yoktur. Önceki189fc01 QA APK yeni kaynağı içermez.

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
| #8 | Kalıcı çorap teklifi, ücretsiz yönlendirmeli pratik, doğrudan ücretli varyant bakımı ve stok bekleyen işe kurtarma | #51,#52,#53,#56 |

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
