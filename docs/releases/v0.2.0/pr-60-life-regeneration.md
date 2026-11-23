# #60 — Can yenilenmesi ve görsel can göstergesi

Issue: https://github.com/mervebyrk/LittleLaundry/issues/60
PR: https://github.com/mervebyrk/LittleLaundry/pull/61
Branch `issue/60-life-regeneration`, upstream yok. Base/hedef `release/v0.2.0@dafd0df`.
İlk motor/UI050a9e3; araştırma/görsel uygulama `f8f642d`. Kullanıcı son tasarımı
deneyip değerlendirecek; issue/PR açık, release'e alınmadı. Main/tag/yayın yok.

## Oyuncunun gördüğü

Kalbin içinde can sayısı; yanında saat simgesi ve MM:SS, altında ince dolum
çizgisi. Açıklama metni ana göstergede yoktur. Tam dolumda saat ve çizgi gizlenir,
Dolu görünür. Kalp48px dokunma hedefidir. Dokununca sayılı başlık, beş kalp,
büyük süre ve30-dakika kuralıyla kısa bilgi paneli açılır. Panel0 canda bekleme,
1–4 canda oynanabilirlik,5 canda doluluğu gösterir; açıkken can gelirse canlı güncellenir.

Ana sayfada0 canda Canın yenileniyor/Can bekleniyor; ilk can gelince Kaldığın
yerden devam et etkinleşir. Can beklemesiyle bırakılmış/görülmüş fişi yeniden
açmadan sıradaki sepete gidilir. Aktif sepet ve görülmemiş bölüm duyurusu korunur.

## Kural ve kayıt

Mevcut1800 saniyede1 can/5 üst sınırı korunur. Yeni boş döngü150 dakikada dolar.
Geçerli zaman damgası her açılışta yeniden başlatılmaz; geçmiş süre toplu
hesaplanır.30 dakikadan ileride kalmış eski/test/saat-kayması tarihi bir aralığa
normalleştirilir. Sonraki canlar kendi1800-saniye aralığıyla gelir.

Can bekleyen tamamlanmış iş kimliği mevcut extensions.life_wait_delivery_v1
alanındadır; yalnız aynı iş için kullanılabilir. Kayıt ana sürümü değişmez. Geç
eski/kapalı olay sepeti atlayamaz veya tekrar ödeme yapamaz. Bilgi paneli
altın/stok değiştirmez. Mevcut can kaybı ve ücretsiz yardım kuralları korunur.

## Araştırma ve gerçek test

[Resmi kaynak araştırması](../../research/mobile-lives-patterns.md): King, Dream
Games ve Peak5 standart can ve30-dakika kuralını doğrular. Özel grafik düzen
resmi belgede görülmüş birebir UI olarak sunulmaz; proje tasarım kararıdır.

Son kaynak:23/23 model grubu; yeni can sınırı24/0. Gerçek native Godot/InputEvent:
görsel can168/0 (4 senaryo), ana ekran352/0, mobil başlık1928/0 (56 görünüm);
toplam2448/0. TR/EN, dar/yatay, büyütülmüş yazı, diskten yeni sahne,0→1,
can panelinin canlı güncellenmesi, tek canla devam ve5 canda Dolu dahil.

Kanıt `docs/testing/life-pattern-review/`. Önceki050a9e3/989 kontroller eski
görünüme aittir; yeni koşuya eklenmez. İlk çeviri/derleme hataları tarihsel
kanıtlarda ayrı tutulur; final kaynak hatasızdır. Otomatik masaüstü testidir;
fiziksel telefon veya yeni insan kabulü değildir. Testte ilk deadline2 saniyeye
çekilerek gerçek runtime tiki beklenir;30 dakika gerçek insan bekledi iddiası yoktur.

Önizleme: `tools/preview_life_regeneration.gd -- --pattern-review`; ayrı kayıt
`/tmp/little-laundry-life-pattern-review/progress.json`. Eski inceleme/oyuncu
kaydı korunur. F8 yalnız QA'da sonraki canın sınırını geçirir. Normal oyun30
dakika kullanır. Kullanıcı görünüm testinden sonra ayrıca birleşim onayı beklenir.

## Son görsel düzeltme — kalpteki sayı hizası

Kullanıcı sayıyı kaymış gördü. `fe8986b` Label'ı4px yukarı taşıyan ek ofseti
kaldırır.0/1/5 rakamları normal ve%35 büyük fontta,320×568/844×390 gerçek
Godot renderinde12 gösterge görüntüsüyle incelendi. Kanıt:
`docs/testing/life-pattern-review/alignment/`. Ekonomi/oynanış değişmedi;
önceki2448/0 testi f8f642d kaynağı olarak korunur, tekrar koşulmuş sayılmaz.
Yeni kullanıcı görünüm kabulü ve release birleşimi hâlâ beklenir.

Son kullanıcı incelemesinde sayı2px daha aşağı istendi; üst/alt ofsetler+2px oldu.12 render ile tekrar kontrol edildi. Kanıt `docs/testing/life-pattern-review/alignment-down2/`.

## Gerçek release birleşimi

Kullanıcı son hizalama sonrasında açıkça release birleşimini istedi. PR #61
`b00b913bea887ee8452c02fc230472ac0d08a351` içinde entegredir. Önceki açık PR/
birleşim bekleniyor ifadeleri geliştirme geçmişine aittir. Birleşmiş kaynakta
23/23 model ve2448/0 native kontrol tekrar geçti. [Rapor](life-integration-report.md).
#60 tamamlanma/test açıklamasıyla mervebyrk'e atanıp kapatılır. Main/tag/yayın yoktur.
