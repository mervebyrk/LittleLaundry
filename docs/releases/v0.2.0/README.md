# v0.2.0 — Birleşmiş release adayı

23 Kasım 2026: Kullanıcı onayıyla son can sistemi/görsel düzeltmeleri PR #61
release'e alındı. Güncel üretim/test kaynağı `b00b913`; [can birleşim raporu](life-integration-report.md).
Birleşmiş kaynakta23/23 model ve2448/0 native kontrol geçti: can168,
ana ekran352 ve mobil başlık1928 (56 görünüm). Son sayı hizası da entegredir.
Main merge/tag/yayın yapılmadı. Önceki3da3437 altı bölüm1458/0 ve b5c3a02
arka plan591/0 sonuçları kendi tarihsel raporlarında korunur; yeni kaynakta
tekrar çalıştırılmış gibi sunulmaz.

## Can sistemi birleşimi — 23 Kasım

PR #61 `b00b913bea887ee8452c02fc230472ac0d08a351` merge commit'inde entegredir.
30 dakikada1 can,5 kapasite ve ilk canla devam; kalp içi sayı, saat/süre,
yenilenme çizgisi, Dolu ve dokunarak açılan beş kalpli bilgi ekranı vardır.
Kullanıcı son yerleşimden sonra release'e birleşimi açıkça istedi. #60'ın
kapsamı tamamlandı; yapılanlar/testleri yazılarak mervebyrk'e atanıp kapatılır.
[Kanıt ve kapsam](life-integration-report.md).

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
| #60 | 30-dakika tek-can sistemi, görsel can göstergesi ve ilk canla devam | #61 |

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
