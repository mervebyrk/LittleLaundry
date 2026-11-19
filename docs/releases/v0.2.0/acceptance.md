# v0.2.0 ilk-release kabul listesi

Yeni özellik eklemeden mevcut ana sipariş, altı bölüm, çorap/raf, tek altın ve
Bakım → Makine → Teslim akışı hazırlanır. Geniş issue kapsamı ile bu sürümün
kabulü ayrı izlenir. PR açık olması, geliştirme yapılmadığı anlamına gelmez;
release'e entegre edilme durumu ayrıca kaydedilir.

| Paket | Durum ve kalan kabul |
|---|---|
| #2/#3 bölüm zinciri | **Test edildi:**1427/0,10 sipariş,16 diskten devam. İlk-release geliştirme kabulü geçti; kullanıcı incelemesi/release birleşimi bekliyor |
| #5 kaynak kurtarması | **Son UI kurtarması test edildi:**214/0; çorap70/0. Satın alma/iptal80 ve eski alım28 de geçti; kullanıcı/release kabulü bekler |
| #15/#19 ödül | **Hesap ve gösterim test edildi:** tüm10 teslimde ödeme/cüzdan eşit; teklif208, eski ödeme43/0. Hedef özeti ve eski iş sunum sınırı #19 devam paketinde uygulandı; final kullanıcı/release kabulü bekler |
| #17/#18 kullanım | **Otomatik kabul:** dokunma516/0, arka plan590/0 ve83 kontrol noktası; iki gerçek süreç öldürme/yeniden açma geçti. Kullanıcı görsel/kullanım ve fiziksel cihaz kabulü bekler |
| Ortak kabul | Kullanıcının görerek oynama onayı; ardından açık PR'ların onayla sıralı release birleşimi ve birleşmiş sürüm regresyonu |

## Sonraki sürüme ayrılanlar

Paketleme, düğme, ütü, dört iş ortak teklif sistemi (#8/#14), çoklu sipariş (#9),
yeni bakım/ileri içerik (#10–#12) ve gerçek reklam/IAP/bildirim adaptörleri (#13).
Bunlar ilk-release ana bölüm zincirinin önkoşulu yapılmaz. İnsan araştırması #7
otomatik test sonucuyla tamamlanmış sayılmaz.

## Test sınırları

- Otomatik UI oynanışı render edilmiş Godot üzerinde gerçek InputEvent kullanır;
  manuel oyuncu veya fiziksel telefon testi olarak sunulmaz.
- Hızlandırılmış animasyon ve yıkama süresi açıkça belirtilir. Altın/ürün/kalite,
  sipariş üretimi veya bölüm hedefleri debug ile tamamlanmaz.
- Sahneyi yeniden oluşturup diskten yükleme, süreç/işletim sistemi öldürmesiyle
  aynı test değildir. Başarısız ilk koşular final başarıya dahil edilmez.
- Kullanıcı onayı olmadan issue PR'ı/release/main birleştirilmez; branch'ler
  upstream'siz kalır. Main'e merge edilmeden sürüm etiketi oluşturulmaz.

Son #2/#3 kabul paketi: PR #41 (`757c5ce`), #40 bağımlı; açık/taslak ve release'e alınmadı.

#19 hedef/legacy sunum paketi PR #42 (`5d1142c`), #41 bağımlı; açık/taslak ve release'e alınmadı. Hedef256,legacy80,sonuç525,ilk sipariş86 kontrol geçti.

#18 dokunma/devam paketi: [pr-18-tap-resume.md](pr-18-tap-resume.md). İki temsilî native SIGKILL testi, sahne yeniden oluşturma testlerinden ayrı yürütüldü; cihaz/pil kesilmesi testi değildir.

Son #18 koduyla bölüm zinciri yeniden geçti:1592/0,11 gerçek sipariş ve17 diskten devam. Son bölüm serbest tekrar18/0. Önceki PR #41 sayıları kendi koşusunun tarihsel sonucudur; rastgele üretilen ek sipariş nedeniyle son koşu11 sipariş içerir.

## #44 — 18 Kasım mobil oyuncu geri bildirimi

Sonuç/bölüm geçişi, ürün detayları ve kilitli bölüm açıklamaları sadeleştiriliyor.
Bu iş ilk-release görsel kabulünün önkoşuludur; önceki taşma testleri bilgi
yoğunluğu için kullanıcı onayı değildir. Paket: [pr-44-mobile-density.md](pr-44-mobile-density.md).
Kullanıcının yeni ekranları tekrar oynayarak kabul etmesi ve fiziksel telefon
kontrolü bekler. Release/main birleşimi yapılmadı.

#44 geliştirme/otomatik sonuçları:128 ürün/kilit,56 öğretim,86 ilk sipariş,256 hedef,130 harita,80 alım,525 sonuç;17 model ve37 genel kontrol geçti. Kod `78c5c24`; kullanıcı/telefon kabulü hâlâ bekler.

## #44 ikinci geri bildirim — görsel sadeleştirme

Kullanıcı ilk görünümü hâlâ metinli buldu; onay verilmedi. Aynı PR #45'te
altın/alış simgeleri, gerçek bölüm ilerleme çubuğu, küçük Fiş/i girişleri ve
tek geri oku uygulandı. Kod `a00e70f`; son gerçek testler128 ürün/kilit,
304 ödeme/hedef/fiş/çubuk,130 harita,525 sonuç,97 gerçek sipariş ve37 genel
kontrol geçti. Kanıt `docs/testing/mobile-density/visual/`. Yeni görünümün
kullanıcı kabulü, tüm ürünlerde büyük metin ve fiziksel cihaz kontrolü açık;
release'e birleşim yapılmadı. Önceki6 bölüm1592 sonucu son görsel turda
tekrar koşulmuş sayılmaz.

## #44 bölüm içeriği ve kısa fiş devamı

Kod `d17fdd3`: yeni bölüm önizlemesinde “Bu bölümde açılanlar”; fişte kısa
satırlar, en üstte gerçek ödeme, yalnız varsa kesinti ve kısa bilgilendirme.
Gerçek testler328 hedef/fiş/başlık,56 maliyet/net,43 eski ödeme,525 sonuç,
85 gerçek sipariş ve37 genel kontrol geçti. Kanıt
`docs/testing/mobile-density/receipt-simple/`. Kullanıcı görsel kabulü/fiziksel
cihaz ve onaylı release birleşimi hâlâ açık; otomatik merge yapılmadı.

## #44 tüm ürün ayrıntılarında büyük yazı

Kod/test `bf5d672`:10 gerçek açılmış ürün ×4 boyut ×TR/EN=80 durum;
yüzde35 artırılmış fontla1057 kontrol/0 hata. TR normal/EN azaltılmış hareket
kombinasyonlarıdır. Malzeme uyarısı, isim/fiyat görünürlüğü, ücretsiz bilgi,
tek paket alımı/eski olay, sıfır altın ve dolu raf test edildi. Görsel incelemede
yakalanan “4 left” birimi “4 doses” oldu; kırpılan ikinci başlık kaldırıldı.
37 genel kontrol de geçti. Kanıt `docs/testing/mobile-density/all-products/`.
Bu ürün ayrıntısı kabulüdür; gerçek cihaz/OS yazı ölçeği ve bütün uygulama
accessibility denetimi değildir. Telefon hedefi soruldu; kullanıcı yanıtı beklenir.
Birleşim sırası `pre-merge-review.md` içinde; release'e birleşim hâlâ yapılmadı.

## #46 — iki platform test build hazırlığı

Android/iOS hedefi kullanıcı tarafından ikisi olarak seçildi. Android QA APK
`80cdbdf` kaynağından üretildi:imza/hizalama/paket denetimi geçti, PCK13 ve
37 genel kontrol geçti. Yetkili bağlı Android cihazı0; fiziksel kurulum/oynanış
yapılmadı. iOS Team ID kullanıcıda henüz yok; tam Xcode da yok. iOS export'u
başarılı sayılmaz ve issue açık kalır. Paket `pr-46-mobile-builds.md`, cihaz
listesi `../../development/mobile-device-testing.md`. Release/main birleşimi yok.
