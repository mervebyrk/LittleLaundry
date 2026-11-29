> Son birleşim raporu öncesinin tarihsel metnidir. Güncel durum [README.md](README.md).

# v0.2.0 — Birleşmiş release adayı

23 Kasım 2026: Kullanıcının diğer açık işleri birleştirme onayıyla PR #55
(eski varyant devamı) ve #58 (tekrarlı ekonomi araştırması) da release'e alındı.
Güncel üretim/model kaynağı `771d540`; UI yükleme hazırlığı `7b991a8`.
[Son ortak birleşim raporu](remaining-integration-report.md).

25/25 model ve2290/0 native kontrol geçti: eski varyant124, eski bakım80,
ücretli bakım305, can168 ve altı bölüm1613 (11 sipariş,17 diskten yeni sahne).
Üretim can/diğer oynanış koduna test onarımı eklenmedi; üç test sürücüsü kayıt
yükledikten sonra ekranı yenileyecek şekilde düzeltildi. Önceki testler kendi
kaynaklarıyla tarihsel raporlarda kalır. Main merge/tag/yayın yapılmadı.

## Diğer hazır işler — 23 Kasım

- PR #55 / #8: `be1a0d5`, tam tarihî varyant/adım/tekrar devamı; eski12-altın sözleşmesi.
- PR #58 / #57: `771d540`, gerçek paket/doz/cüzdan araştırması; üretim fiyatı değişmez.
- #57 zaten model kapsamıyla tamamlanıp atanarak kapatılmıştı; artık entegredir.
- Geniş #8/#15/#7 ve doküman #63/cihaz #46 kapsamları ayrıca açık kalır.

## İncelemedeki dört küçük iş — #14

`issue/14-four-customer-jobs`, taban `055aa91`: paketleme, düğme ve ütü,
mevcut çorapla aynı kayıtlı teklif/askı/ödül akışına bağlandı. Kullanıcı onaylı
test ücreti her türde5 altın. Başlangıç26/26 model grubu; son19334/0 model ve PASS37 genel grup.
Gerçek giysi hizalama761/0 ve son kesinti126/0 geçti.
Çorap eş uçuşu, doğrudan düğmede iğne/iplik ve giyside ütü animasyonları
`5faae07` ile eklendi; portre504/0, yatay500/0, animasyon256/0, çorap112/0 geçti.
Kullanıcı ilk animasyonları uygun bulmadı. Dikiş yakın plan kumaş/iğne/iplik
geçişleriyle, ütü ise tabanın geçtiği kırışıklığı silerek yeniden düzenlendi
(`c02fb52`, `e7d6623`); son kaynak testleri ve kabulü ayrı raporlanır.
Son geri bildirimle kutusuz delik işaretleri, ölçekli delik/iğne ve düğme
altında sabitleme halkası eklendi (`47b7362`, yatay sınır düzeltmesi `084d9e6`).
Birlikte son görsel inceleme sürüyor. Bu iş henüz release’e
alınmadı; eski sürüm kapsamı kendiliğinden genişlemedi.
[PR paketi](pr-14-four-customer-jobs.md), [atanmış işlerin kabul eksikleri](assigned-acceptance-audit.md).
## Release’e alınan doküman düzeltmesi — #63

`issue/63-life-rule-guide`, taban `055aa91`: ürün/can rehberi düzeltmesi PR #65 ile113e6a7 içinde release’e alındı. Ürün modeli31/0, genel37 grup PASS, native ürün öğretimi84/0. [PR paketi](pr-63-life-rule-guide.md).

## Can sistemi birleşimi — 23 Kasım

PR #61 `b00b913bea887ee8452c02fc230472ac0d08a351` merge commit'inde entegredir.
30 dakikada1 can,5 kapasite ve ilk canla devam; kalp içi sayı, saat/süre,
yenilenme çizgisi, Dolu ve dokunarak açılan beş kalpli bilgi ekranı vardır.
Kullanıcı son yerleşimden sonra release'e birleşimi açıkça istedi. #60'ın
kapsamı tamamlandı; yapılanlar/testleri yazılarak mervebyrk'e atanıp kapatıldı.
[Kanıt ve kapsam](life-integration-report.md).

## Stok kurtarma birleşimi — 23 Kasım

Kullanıcı “Evet, akış anlaşılır” ekran kabulünden sonra release birleşimini açıkça
istedi. PR #56 merge commit’i `3da343761a58bdb0d054c9f0a34e1ba594b1c1b3` ile
release'e alındı. Stok bekleyen ücretli işe raf kazancı→paket alımı→aynı adıma dönüş
artık entegredir. Üst #8/#5 kapsamları tamamen bitmediğinden açık kalır.
[Birleşim ve regresyon raporu](stock-recovery-integration-report.md).

Bu tarihsel #56 kaynağında #55/#58 henüz dahil değildi; sonraki kullanıcı onayıyla
yukarıdaki diğer hazır işler birleşiminde entegre edildiler.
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
| #8 | Çorap teklifi, ücretsiz pratik, ücretli bakım, eski tam varyant kaydı ve stok kurtarması | #51,#52,#53,#55,#56 |
| #60 | 30-dakika tek-can sistemi, görsel can göstergesi ve ilk canla devam | #61 |
| #57 / #15 | Tekrarlı ücretli bakımda paket/sarf/cüzdan model araştırması | #58 |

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
