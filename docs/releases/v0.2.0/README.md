# v0.2.0 — Bölüm, sipariş ve kayıt altyapısı

Hedef: `release/v0.2.0`. Süreç: [release-workflow.md](../../development/release-workflow.md).

| Sıra | Issue | Branch | Durum |
|---|---|---|---|
| 1 | #2 Bölüm/hedef | issue/2-chapter-progression | PR #21 açık; gerçek teslim/kayıt/özet bağlantısı test edildi; release’e alınmadı; issue açık |
| 2 | #3 Sipariş üretimi | issue/3-order-generation | Geliştirildi; #21 tabanlı açık PR paketi; üretici/testler hazır, bağımlı kabuller açık |
| 3 | #6 Kayıt/göç | issue/6-save-migration | Test edildi; PR #23 açık; issue kapalı; release’e alınmadı |
| 4 | #4 Tarif defteri | issue/4-chapter-notebook | Test edildi; PR #24 açık; issue kapalı; release’e alınmadı |
| 5 | #16 Bölüm haritası | issue/16-chapter-map | PR #25 açık; belirgin ana giriş, mobil kartlar ve düz hedef listesi test edildi; kullanıcı geri bildirimi uygulandı; release’e alınmadı |

| 6 | #5 Malzeme/altın ekonomisi | issue/5-gold-stock-economy | PR #27 taslak açık; başlangıç seti, malzeme planı, ücretli ana iş ilerlemesi, stok çıkmazında raf işi ve yalnız makine beklerken çorap işi test edildi; genel ekonomi kabulleri açık; release’e alınmadı |
| 7 | #15 Ödül/net hesap | issue/15-reward-net-calculation | Test edilmiş ilk dilim; 12 tarif tablosu, kesirli sarf ledgerı ve isteğe bağlı kazanç detayı; genel denge kapsamı açık, PR #28 taslak/açık; release’e alınmadı |

Son #5 dilimi, gelecek bölüm temel tarif malzeme tahmini ve TR/EN salt-okunur sekmelerini
ekledi. 178 model, 66 gerçek InputEvent UI, dört boyutta 120 yerleşim kontrolü ve
37 regresyon grubu geçti. PR açık/taslak kalır; release’e alınmadı.

## Teslim sınırı

Bu release birleşik oyuncu testini veya yeni görselleri tamamlanmış saymaz. #2'nin
backend kataloğu, #3'ün hedef odaklı üretimi ve #6'nın eski kayıt göçü birlikte
entegre edilmeden yeni ilerleme kullanıcıya hazır ilan edilmez.

## Kontroller

- [x] #2 backend testleri ve açık taslak PR paketi (release’e alınmadı; genel issue kapanmıyor).
- [ ] #3 garantili bölüm odaklı üretim ve görünür oynanış testleri geçti; taslak PR #22 açık, bağımlı kabuller tamamlanmadı.
- [x] #6 eski kayıt/kesinti/çift olay testleri ve görünür yeniden açma akışı.
- [ ] Release birleşik gameplay regresyonu.
- [ ] Yeni issue/release branch'lerinde upstream boş.
- [ ] Main'e alınma ve v0.2.0 etiketi (henüz yapılmadı).

Commit/base kimlikleri PR paketlerinde gerçek değerlerle kaydedilir. Branch’ler remote’a upstream olmadan gönderildi.
Taslak PR açık tutulur ve otomatik birleştirilmez. Issue branch’i release’e, release de main’e kullanıcı incelemesi/onayı olmadan alınmaz.

## #15 senaryo kanıtı

PR #28'in simülasyon dilimi:10 senaryo iki kez,2792 kontrol/0 hata. Gerçek sipariş
üretimi, eş tohumlu kontroller, tam paket nakdi/kesirli sarf ayrımı, gerçek raf
kurtarması ve can kapısında durma raporlandı. Üretim/UI kuralı değiştirilmedi.
Rapor: [reward-scenario-report-v1.md](../../research/reward-scenario-report-v1.md).
Can sözleşmesi bulgusu #29'a açıldı. #15 ve PR #28 taslak/açık; release'e alınmadı.


## Kapsamlı fix doğrulaması — 15 Kasım 2026

`fix/29-comprehensive-regression`, taban5759606 / PR #28 bağımlılığı. #29 kullanıcı
kararına göre zararsız yanlış üründe can cezasını kaldırır; #30 eski sepetten kalan
alım olayını sipariş kimliğiyle reddeder.13 model grubu ve12 native UI grubu
(1187 pointer/UI-durum kontrolü) geçti. PR #31 açık. Paket: [pr-fix-29.md](pr-fix-29.md).
Kanıt: [results.json](../../testing/fix29/results.json). Release'e alınmadı.


## #26 mobil sonuç düzeni — tamamlandı, PR #32 açık

`issue/26-mobile-results-layout`, taban3efa398 / açık PR #31 bağımlılığı. Sonuç
başlık/gerçek altın/kısa bölüm/3 önizlemeye indirildi; fiş tek pencerede, devam
kaydırmadan erişilen ayrı dock'ta.524 sonuç,97 tam oynanış,130 harita,56 fiş
hesabı ve120 ana ekran/malzeme yerleşim kontrolü geçti;37 model regresyonu geçti.
Kanıt `docs/testing/ui26/`; paket [pr-26.md](pr-26.md). Kullanıcı altını, bölüm
açılımını ve devam eylemini anlaşılır buldu; #26 kapatıldı. PR incelemeye açık,
release'e alınmadı.


## #17 ana ekran düzeltmesi — 15 Kasım 2026

`issue/17-mobile-home-layout`, PR #33 taslak/açık; taban `766d080` / PR #32 bağımlılığı.
Devam eylemi tek sütunda, bölüm/malzeme kısayolları aynı container içinde;
eski kayıt modu Ayarlar'da. Başlık oda içinde, alt görsel menü kompakt.
352 ana ekran ve120 mevcut malzeme yerleşim kontrolü gerçek native/InputEvent
ile geçti. Malzeme alımı66 ve tam sipariş/kayıt/göç98 kontrol /0 hata. Paket: [pr-17.md](pr-17.md); görseller: `docs/testing/ui17/`.
Bu, #17'nin acil düzeltme dilimidir; genel gezinme/mağaza/teklif kapsamı açık.
Release/main'e alınmadı; kullanıcı incelemesi beklenir.


## İlk release kabul devamı — #2

Onaylanan kapsam: [scope.md](scope.md). `issue/2-chapter-release-acceptance`, PR #34 taslak/açık;
#33/a6ea814 tabanlı #21 devam paketi; bölüm tanımları ve erişilebilirlik doğrulaması
güçlendirildi.63 katalog kontrolü,98 native ilk-sipariş kontrolü ve bütün model
grupları geçti. Paket: [pr-2-release-acceptance.md](pr-2-release-acceptance.md).
#2 geniş kapsamı ve release birleşim kabulü açık; hiçbir PR merge edilmedi.


## #3 ilk-release ortak erişim ve tam zincir kabulü

`issue/3-release-order-access`, PR #35 taslak/açık; taban874fc8b / PR #34. Üretici, defter, giysi ve
ürün satın alma kapıları ortak bölüm erişimini kullanır.199 yeni erişim kontrolü
ve bütün16 model grubu geçti. Native/InputEvent altı bölüm10 siparişte903/0;
defter87, malzeme alımı66 kontrol hatasız. Yalnız test animasyonu ve yıkama süresi
hızlandırıldı; ekonomi/ilerleme atlanmadı. Paket: [pr-3-release-access.md](pr-3-release-access.md).
Kanıt: `docs/testing/order-release/`. #3 geniş kapsamı/ertelenen yan iş sözleşmesi
ve birleşmiş release kabulü açık. Release/main'e merge yapılmadı.


## #5 ilk-release satın alma/iptal sınırı

`issue/5-safe-material-purchases`, PR #36 taslak/açık; tabane7bdc38 / PR #35. Bütün ürün alımları
sepet kimliği ve korumalı kayıt kontrolü kullanır; UI kaynağı görünür/etkin
olmalıdır. Aynı sepette kapatılmış panelin veya eski düğmenin olayı para harcamaz.
74 yeni model kontrolü,17 model grubu; native alım74,plan eski olay/iptal28,
malzeme66,raf kurtarması214 ve defter87 kontrol hatasız. Son UI kaynak koruması
sonrasında37 genel grup ayrıca geçti. Fiyat/ödül/kayıt şeması değişmedi.
Paket: [pr-5-safe-purchases.md](pr-5-safe-purchases.md); kanıt: `docs/testing/material-purchases/`.
#13/#15/#19 ve çoklu iş sözleşmesi genel issue kapsamında açık; release'e alınmadı.


## #15/#19 ilk-release teklif ve ödeme sözleşmesi

#15 `issue/15-versioned-reward-quotes`, PR #37 /5e2ce1b, tabaneb69e06 /#36.
Ana sepet ücreti ve kalite politikası sürümlü kabul snapshot'ında tutulur;
teslim sonucu ve maliyet/net donmuştur. Mevcut30/10 ana ücretleri ve5 küçük iş
ödülü değişmedi. Eski küçük iş sürümü korunur; ilk ana teklif eksikse tahmin
olarak ayrılır.147 yeni kontrol ve18 model grubu geçti.

#19 `issue/19-visible-reward-contract`, PR #38 taslak/açık; taban5e2ce1b /#37. Home'daki mevcut
kısa satır fiyat üst sınırını, çalışma ekranındaki küçük düğme ücretsiz
ayrıntıyı gösterir. Sonuç/fiş aynı donmuş sonuçtan okur; eski gerçek ödeme
yeniden hesaplanmaz. Native/InputEvent teklif208,ilk sipariş98,sonuç525,
çorap70,raf214,eski ödeme43 kontrol hatasız. Son çeviriyle37 genel grup da geçti.
Paketler: [#15](pr-15-reward-contract.md), [#19](pr-19-visible-rewards.md).
Kanıt: `docs/testing/reward-contract/`, `docs/testing/reward-ui/`. Geniş denge/
yeni iş/gerçek sağlayıcı ve birleşmiş release kabulleri açık; merge yapılmadı.

## Son gezinme ve çalışma ekranı paketleri

- #17: `issue/17-three-tab-navigation`, `338f92b`, PR #39 açık/taslak.
  İşler/Atölye/Kitap, ayrı yalnız-altın mağazası ve kaynak görünüme dönüşler
  test edildi; kanıt `docs/testing/navigation/`. Release'e alınmadı.
- #18: `issue/18-three-stage-workflow`, `99d153e`, PR #40 açık/taslak. PR paketi
  [pr-18-work-stages.md](pr-18-work-stages.md). #39 tabanlı üç aşamalı gösterge ve
  hazırlık kaydı dilimi; genel issue kapsamı açık. Release'e alınmadı.

İki paket de upstream'sizdir. Release/main birleşimi ve etiket oluşturulmadı.

### #18 odaklı çalışma devamı

PR #40 içinde çalışma alanındaki sürekli tarif şeridi/yüzde ve yinelenen bölüm
özeti azaltıldı. Tam tarif, demo ve gerekçeler ücretsiz kalır. Jest yüzeyinin
Kitap/demo tıklamalarını engellemesi düzeltildi. Ayrı test kanıtı
`docs/testing/focused-work/` içinde tutulur; issue genel kapsamı ve release
entegrasyonu tamamlanmış sayılmaz. Branch `issue/18-three-stage-workflow` ve
release hedefi değişmez.

Odaklı çalışma devamı: `2c54669`; native odaklı UI388, ilk sipariş86 kontrol hatasız.
17 model grubu ve son genel37 grup geçti; PR #40 açık kalır.

### #18 ana iş olay güvenliği devamı

Aynı PR #40 içinde eski düğme bağlamı, serbest bırakılan kontrol referansları,
sepet sürükleme kimliği ve hızlı ikinci fiziksel tıklamanın yeni düğmeye geçmesi
ele alındı. Kanıt `docs/testing/work-action-guards/`. Release entegrasyonu ve
issue'nun kalan kesinti/jest/kullanıcı kabulleri açık kalır.

Olay güvenliği dilimi: TR/EN × normal/azaltılmış hareket172 kontrol/0 hata.
17 model grubu + son genel37 grup geçti; otomatik tıklama/kayıt ve gecikmiş
Callable enjeksiyonu ayrıntıları PR paketindedir. Fiziksel mobil cihaz kabulü yok.

Olay güvenliği commit: `c09154f`; ilk sipariş 86 kontrol geçti. PR #40 açık; release ve main'e birleştirilmedi.

## #2/#3 son geliştirme zinciri kabulü

`issue/2-final-release-chain`, taban `fb60210` / açık PR #40; upstream yok.
Son UI ile altı bölüm **1427 kontrol/0 hata,10 gerçek sipariş,16 diskten devam**
ile tamamlandı. Her bölümde bakım ortasında ve her teslimde yeni sahneye yükleme,
sabit teklif, gerçek cüzdan artışı ve eski Continue tekrarı doğrulandı. İlk-release
ana zinciri paketleme/düğme/ütü veya ücretli bölüm açmaya bağımlı değildir.

Son gerçek teslim kaydından serbest tekrar ayrıca18 kontrol/0 hata ile geçti:
yeni sepet açılır, tamamlanmış bölümler/haklar korunur, tekrar ödeme oluşmaz ve
yeni sepet diskten devam eder.18 model grubu hatasız. Üretim oyun kuralı değişmedi;
test ve kabul belgeleri eklendi. Boş hedef kümelerinin kayıt normalleştirmesi testte
anlamsal olarak karşılaştırıldı; ilk başarısız koşu final başarı sayılmadı.

Aynı tabanda sıfır kaynak raf→altın→malzeme→bakım214, çorap70, görünür teklif208
kontrol de geçti. Kanıt: `docs/testing/final-chapter-chain/`; paket
[pr-2-final-chain.md](pr-2-final-chain.md). Sürümde kalan kapılar
[acceptance.md](acceptance.md) içindedir. Bu, birleşmiş release veya kullanıcı/
fiziksel cihaz kabulü değildir. Release/main'e merge ve etiket oluşturulmadı.

Son kabul PR #41 açık/taslak: `issue/2-final-release-chain`, test/kabul commit `757c5ce`.
Önceki açık PR zinciri → #40 → #41; release'e alınmadı. Upstream yok.

## #19 teslim hedefi ve ilk-release yan iş sınırı devamı

`issue/19-release-receipt-goals`, taban `46a5161` / PR #41; upstream yok.
Sonuçta bu teslimin gerçek hedefi, fiş ayrıntısında bütün eşleşen hedefler okunur.
Yeni eski-tip hızlı leke teklifi kaldırılır; kayıtlı iş devam/iptal ve eski ödülü
korur. Yeni özellik/ücret/save sürümü eklenmez. Paket
[pr-19-release-goals.md](pr-19-release-goals.md), kanıt `docs/testing/release-receipt-goals/`.
Release/main'e birleştirilmedi; genel kullanıcı/release kabulleri açıktır.

Son #19 dilimi: hedef256, eski kayıtlı iş80, sonuç525, ilk sipariş86 kontrol hatasız;18 model grubu + son genel37 grup geçti. Çok-hedefli küçük İngilizce fişte tekrarlanan çöküş, kaydırma genişliği ayrılarak giderildi; başarısız ilk koşular ayrı kaydedildi.

#19 devam paketi PR #42 açık/taslak; kod/test commit `5d1142c`, taban `46a5161` / #41. Branch upstream'siz; release/main'e alınmadı.

#18 dokunma ve kesintiden devam otomatik kabulü: [PR paketi](pr-18-tap-resume.md). Kullanıcı incelemesi için [oynama rehberi](review-guide.md); release birleşimi henüz yapılmadı.

#44 kullanıcı incelemesi sonrası mobil metin yoğunluğu düzeltmesi: [paket](pr-44-mobile-density.md). Kullanıcı yeniden kabulü ve fiziksel cihaz doğrulaması bekler; release birleşimi öncesi sıradadır.

Birleşim öncesi sıra/cihaz kapıları: [pre-merge-review.md](pre-merge-review.md). Bu liste merge veya kullanıcı onayı değildir.

#46 Android QA APK/iOS hazırlığı: [PR paketi](pr-46-mobile-builds.md). iOS ve fiziksel iki cihaz kabulü açık; release'e alınmadı.


## #20 — İlk-release büyük yazı ve başlık dilimi

PR #48 açık/taslak. `issue/20-mobile-header-accessibility`,
taban3fc6a5b / açık PR #47 bağımlılığı.
Başlık/durum çubuğu, defter sekmeleri, dar kiralama satırları ve yatay ana ekran
özeti düzenlendi; erişilebilir durum adları eklendi. Paket:
[pr-20-mobile-header.md](pr-20-mobile-header.md), gerçek kanıt `docs/testing/ui20/`.
Genel #20 tamamlanmadı; fiziksel cihaz/kontrast/diğer ekran kabulleri açık.
Yeni Android QA APK8fb4ebd üretildi; imza/içerik/hizalama geçti, fiziksel
cihazda oynanmadı. Önceki80cdbdf dosyası korundu. Release'e alınmadı;
onaysız merge yok, #46 fiziksel Android/iOS kabulü hâlâ bekler.

#20/PR #48 çalışma ekranı devamı: bölüm girişi dar ekranda ayrı satır,
sepetlerde kısa ad/tam erişilebilir ad, yatayda daha kısa kart/boşluk ve
ürün seçiminde kısa doz satırı. Kod12ea7e4. Gerçek ilk sipariş85/0,
genel37/0 ve başlık1108/0 yeniden geçti; son çalışma matrisi/Android
kanıtları `docs/testing/ui20/work/` ve ilgili PR paketindedir. Fiziksel
telefon veya birleşmiş release testi değildir; release'e entegre edilmedi.
