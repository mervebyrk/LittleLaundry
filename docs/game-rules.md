# Little Laundry · Oyun kuralları ve yapısı

Bu belge oyunun **şu an kodda çalışan** kurallarını tek yerde toplar. Sayılar koddaki sabitlerle aynıdır; bir kural değişince bu belge de güncellenmelidir. Parantez içindeki adlar ilgili sabit ya da fonksiyondur.

Can/ürün kuralı denetimi (#63): `release/v0.2.0@055aa9105330c27ec394a99b1d99a6b91b1f541e`. Bölüm 2’deki hata tablosu ile bölüm 3’teki ürün, kumaş hasarı ve bildirilen kurutma ayrımı bu kaynakla karşılaştırıldı. Bu dar denetim diğer bölümlerin bütün güncel kapsamını doğrulamaz.

Tasarımın ilk hâli `little_laundry_oyun_akisi.docx` belgesindedir. O belgede olup henüz koda girmemiş kurallar en sonda listelenir.

## 1. Oyunun özü

Oyuncu küçük bir çamaşırhane işletir. Her siparişte bir müşteri bir sepet kıyafet getirir; içlerinden bazıları lekelidir. Lekeli parçanın önce kumaşı hissedilir, sonra lekesi doğru ürün ve hareketlerle çıkarılır, lekeli parçalar hazırlanır, sonra bütün sepet renklerine ayrılır, sırayla yıkanır, kurutulur, katlanır ve teslim edilir. Her parçanın kendi **temizlik yüzdesi** vardır; hatalar o parçanın yüzdesini ve ücretini düşürür. Teslimat hiçbir zaman geri çevrilmez. Kazanılan altınla ürün ve istasyon alınır.

## 2. Sipariş akışı

| # | Adım | Oyuncu ne yapar | Hata sonucu |
|---|---|---|---|
| 0 | Hisset | **Yalnız oyuncunun henüz tanımadığı bir kumaş gelince çıkar**; tanınan kumaşta parça doğrudan leke formülüne gelir. Lekeli parça kumaşını söylemeyen adıyla gelir (Gömlek, Bluz, Tişört, Kazak, Pantolon). Oyuncu dört testten (Sık, Su damlat, Avuçla, Işığa tut) **en fazla ikisini** seçip kıyafetin üstünde hareketle yapar (bkz. "Kumaş testleri"), sonra kumaşı seçer: Pamuk, İpek, Yün, Kot kumaşı. Test yapmadan seçemez. Büyüteçli lamba varsa siparişte bir kez etiketi okuyup testsiz geçebilir | Yanlış kumaş: o parça −5 ve **1 can**. Gerçek kumaş söylenir, leke ona göre bakılır; kumaş bir sonraki sefer yine sorulur |
| 1 | Leke formülü | Her lekeli parça için 1. ürünü uygular, 1. hareketi yapar, 2. ürünü uygular, 2. hareketi (gerekirse birkaç kez) yapar. Taze kahve gibi tek adımlı lekelerde yalnız 2. ürün ve hareket vardır | Kumaşa zarar vermeyen yanlış ürün: o parça −5 ve 1 doz harcanır; **can eksilmez**, önceki ürün uyarısı onaylanmış olsa da kural değişmez. Yanlış hareket: −8. Sıcak su: −12 ve **1 can**. İpek/yünde alkol ya da limon: −15 ve **1 can** |
| 2 | Hazırla | Lekesi çıkan parçanın ceplerini boşaltır, düğme/fermuarını kapatır ya da etiketini okur, sonra ters çevirir. Başka lekeli parça varsa sıra ona geçer (Hisset'ten başlar) | Hata yok |
| 3 | Renklerine ayır | Her parçayı Beyazlar / Renkliler / Koyular sepetine koyar (sürükle veya dokun) | Yanlış sepet: o parça −12 |
| 4 | Sırayla yıka | Sepetleri açıktan koyuya seçer ve yükün içeriğine uygun programı seçer | Yanlış sıra: sırası gelen yükteki parçalar −15. Yanlış program: o yükteki parçalar −18; hassas yükü Normal programda yıkamak ayrıca **1 can**. Yanlış seçim yükü başlatmadığı için bu cezalar **her yük için bir kez** kesilir; aynı yanlışa tekrar dokunmak yalnız hatırlatır |
| 5 | Kurut | Parçayı **Güneşte as**, **Gölgede as** ya da **Düz ser**: beyaz pamuk güneşte; ipek, renkli tişört ve kot gölgede (renk solmasın); yün kazak düz | O parça −10; kurutma kuralının bildirildiği siparişte can eksilmez, sonraki siparişlerde **1 can** (bkz. "Bildirilen can kuralları") |
| 6 | Katla | Kıyafet üzerinde ok yönünde kaydırır ya da düğmeye dokunur | O parça −5 |
| 7 | Teslim | Müşterinin adı ve parça parça fişi görür (her parçanın durumu, yüzdesi, ücreti; tam ücret ve eksik), yeni siparişe geçer | — |

- Ceza miktarları `economy_rules.gd` içindeki `PENALTY_*` sabitleridir.
- Her ürün uygulaması 1 doz harcar; hareketler doz harcamaz.
- **Yıkama programı yükün içeriğine bağlıdır:** yükte tek bir hassas parça (ipek bluz, yün kazak) varsa **Hassas**, yoksa **Normal**. Aynı "Renkliler" yükü bir siparişte Normal, başka bir siparişte Hassas isteyebilir.
- `?` düğmesi yöntemi ve nedenini açıklar. **Yardım almak ücreti düşürmez.** Aynı kararda her hata ipucunu bir kademe netleştirir (ipucu → yönlendirme → cevap).
- Oyun içi metinler oyuncuya doğrudan konuşur: kısa, eylem odaklı cümleler ("Tuz kullan", "Şarabı emer, yayılmasını durdurur."), ders kitabı dili yok (`care_hints.gd`).

### Kumaş testleri

Her test kıyafetin üstünde yapılan bir harekettir; hareket sürerken kumaş gerçek davranışını gösterir (parmaklar ince kumaşta neredeyse birleşir, damla emilir ya da boncuklanır, avuç ısınır ya da serinler, ışık parlar ya da mat kalır). Parmak erken kaldırılırsa sonuç açılmaz (`fabric_probe.gd`, `FABRICS`).

| Test | Hareket | Pamuk | İpek | Yün | Kot kumaşı |
|---|---|---|---|---|---|
| Sık | basılı tut | ince | ince | kalın | kalın |
| Su damlat | basılı tut | emer | boncuklanır | boncuklanır | emer |
| Avuçla | biraz daha uzun basılı tut | ılık | serin | sıcak | ılık |
| Işığa tut | kıyafetin üstünde kaydır | mat | parlak | mat | mat |

- **İki test hakkı** (`FABRIC_TEST_LIMIT`): oyuncu dört testten hangi ikisini yapacağını kendisi seçer; ikisi yapılınca diğerleri kilitlenir. Bir testten sonra da kumaş seçilebilir.
- Sık ve Su damlat kumaşları ikiye ikiye ayırır: ikisi birlikte her kumaşı kesin söyler, biri tek başına söylemez. Avuçla ve Işığa tut yalnız ipeği ya da yünü tek başına ayırır. Hangi iki testi seçtiği, oyuncunun kumaşı kesin bulup bulamayacağını belirler.
- **Doğru seçim:** kumaş tanınan kumaşlara eklenir (`known_fabrics`); o kumaşta Hisset bir daha çıkmaz. Büyüteçli lambayla okunan kumaş da tanınmış sayılır.
- **Yanlış seçim:** o parça −5 ve 1 can (siparişteki can sınırı geçerlidir). "Bu kumaş Pamuk değil, İpek." denir ve leke gerçek kumaşa göre bakılır. Kumaş tanınmış sayılmaz: bir sonraki sefer Hisset yine gelir. Teslim fişinde "kumaş İpek, sen Pamuk dedin" yazar.

## 3. Yüzde, ödeme ve can

- Siparişteki her parça %100 ile başlar; hatalar yalnız ilgili parçanın yüzdesini düşürür.
- **Sipariş temizliği**, parçaların yüzdelerinin ortalamasıdır.
- **Teslimat her zaman kabul edilir; "yeniden yıka" yoktur.**
- **Ödeme parça başınadır:** lekeli parça 30 altın, temiz parça 10 altın (`STAINED_PIECE_PRICE`, `CLEAN_PIECE_PRICE`). Tam temizlenen (%100) parça tam ücret alır; diğerleri ücretinin yüzdesi kadar alır (örneğin %72 → 30 altının %72'si = 22 altın).
- **Sipariş temizliği %20'nin altındaysa** (`MIN_PAID_ORDER_PERCENT`) siparişin tamamı 0 altın getirir.
- Örnek: 6 parçalık, 2 lekeli kusursuz sipariş 2 × 30 + 4 × 10 = 100 altın getirir.
- **Can:** en fazla 5. Eksikse her 30 dakikada 1 can ücretsiz yenilenir. Can 0 iken yeni sipariş başlamaz; açık sipariş bitirilebilir.
- **Yenilenme ve devam (#60):** yeni boş döngüde5 can150 dakikada dolar; ilk can gelince yeni siparişe dönülebilir. Geçerli sayaç her açılışta yeniden başlamaz; uygulama kapalıyken geçen süre hesaplanır.
- **Can göstergesi:** kalbin içinde sayı, yanında saat ve geri sayım, altında ince yenilenme çizgisi; tam dolumda Dolu. Kalbe dokununca beş kalpli kısa bilgi ekranı açılır.0 canla bekledikten sonra ana ekrandaki devam düğmesi ilk canla açılır; daha önce görülen sonuç fişi tekrar açılmaz.
- **Can yalnız kıyafet gerçekten bozulunca ya da sipariş kaybedilince gider**, her olayda 1 can:
  - ipek ya da yünde alkol veya limon (renk açılır),
  - hassas parça içeren yükü Normal programda yıkamak (ipek ve yün yıpranır; tersi, sağlam yükü Hassas programda yıkamak yalnız yüzde düşürür),
  - sıcak suyla lekeyi sabitlemek,
  - siparişi %20'nin altında teslim etmek (ödeme de alınmaz),
  - Hisset'te yanlış kumaş seçmek,
  - kıyafeti yanlış yerde kurutmak (kurutma kuralının bildirildiği siparişten sonraki siparişlerde, aşağıya bakın).
- **Kumaşa zarar vermeyen yanlış ürün can götürmez:** parça kalitesi 5 puan düşer ve kullanılan 1 doz harcanır (`apply_formula`, `PENALTY_WRONG_PRODUCT`). Ürün öğretimini onaylamak, yeni siparişe geçmek veya eski kaydı yüklemek bu hataya can cezası eklemez. İpek/yünde alkol veya limonla gerçek kumaş hasarı ayrı kuraldır; aynı hatada −5 ile −15 birlikte kesilmez, hasar cezası −15 uygulanır.
- Can gidince üstteki kalp sayacı kızarıp sallanır ve altından "−1" düşer. %20 altı teslim kutlanmaz: konfeti ve başarı sesi yerine hata geri bildirimi ve "1 can gitti" notu görünür.
- **Ürün öğretimi ve bildirilen kurutma kuralı** (`TOLD_LIFE_RULES`, `announced_rules`):
  - İlk ürün seçiminde **“Yanlış ürün doz ve kalite kaybettirir”** kartı gösterilir. **Anladım** ile ürün öğretiminin görüldüğü kaydedilir; bu bilgi can cezasını şimdi veya sonraki siparişlerde etkinleştirmez. İpek/yünde alkol veya limonla kumaş hasarı ise baştan can kaybettirebilir.
  - İlk kurutmada **“Yanlış kurutma can götürür”** kartı gösterilir. **Anladım** ile kurutma kuralının bildirildiği sipariş kaydedilir. O siparişte yanlış kurutma yalnız kaliteyi düşürür ve uyarır; sonraki siparişlerde her yanlış kurutma 1 can götürür. Kart kaçırılırsa ilk yanlış kurutma kuralı bildirir. `rule_armed` ve `_told_rule_life` yalnız `drying` için can cezasını etkinleştirir.
  - Hızlı leke işlerinin ürün/hareket hataları ana siparişin canını azaltmaz; kullanılan dozlar geri verilmez.
- Bir siparişte en fazla **2 can** gider (`MAX_LIVES_LOST_PER_ORDER`). Diğer hatalar (hareket, sepet, katlama) yalnız parçanın yüzdesini düşürür. Teslim fişinde o siparişte kaybedilen can yazar.

## 4. Aşamalar ve zorluk

Bölümler belirli sipariş içerikleri teslim edilince açılır (`chapter_progression.gd`).
Altın veya tamamlanan toplam iş sayısı bölüm hedefinin yerine geçmez. Yeni ana
siparişler mevcut bölümün eksik hedefini garanti eder (`order_generator.gd`).

| Bölüm | Sepet hedefi | En fazla lekeli parça | İçerik |
|---|---|---|---|
| İlk müşteri | 1 | 1 | Kurumuş kahve, beyaz gömlek |
| Renkli sepet | 2 | 1 | Pamukta yağ, taze şarap ve renkli ayırma |
| Koyu kumaşlar | 3 | 1 | Kotta çim/çamur |
| Hassas bakım | 3 | 1 | İpekte mürekkep, hassas yıkama ve gölge |
| Kumaşa göre bakım | 4 | 2 | Yünde yağ, düz kurutma ve üç kumaş |
| İleri lekeler | 5 | 3 | Ter, pas ve sabitlenmiş şarap |

Ek lekeler yalnız açık ve daha önce temizlenmiş tariflerdir. Bir işte en fazla bir
yeni tarif vardır. Ürün seçenekleri açık ürünlerle sınırlıdır; ileri risk seçenekleri
bölümle açılır. Menü özelliklerinin eski sipariş sayısı eşikleri ayrı kalır; bunlar
bölüm veya yeni içerik hakkı sayılmaz. İlk üç teslimin yıkama süreleri 15/45/90 saniyedir.

- **Rehber yalnız ilk siparişte:** doğru ürün ve hareket yalnız ilk siparişte baştan vurgulanır. Sonrasında raf ve hareketler vurgusuz gelir.
- **Yeni leke gösterimi:** oyuncunun henüz hiç temizlemediği bir leke varyantı (`cleaned_variants`) bakım tezgâhına ilk geldiğinde tarifi kısa bir canlandırmayla oynar: ürün lekeye iner, hareket (bastır-kaldır, ovma, suda bekletme, durulama, fırçalama, macun, güneş, bekleme) kıyafetin üstünde gösterilir ve leke adım adım solar (`stain_demo.gd`). Gösterim her lekeli parçada bir kez kendiliğinden açılır; kıyafetin sol üstündeki oynat düğmesiyle tekrar izlenir. O leke temizlenene kadar ekranda ikonlu bir **tarif şeridi** durur (yapılan adımlar işaretli, sıradaki altın çerçeveli) ve görev başlığı adımın adını söyler ("Tuz kullan"); raftaki ürün yine de oyuncu tarafından bulunur, vurgulanmaz. Bir kez temizlenen tarif artık hafızaya ve Leke Kitabı'na kalır. Aynı lekenin yeni bir varyantı (ör. sabitlenmiş şarap) kendi tarifiyle yeniden gösterilir.
- **Hisset yalnız yeni kumaşta:** oyuncu dört kumaşla siparişler ilerledikçe tanışır; bir kumaşı doğru bildikten sonra o kumaşta Hisset bir daha çıkmaz (bkz. "Kumaş testleri").
- **Öğrenme hızlandırması:** ilk üç siparişte makine hızlandırılmış çalışır ve ekranda "normalde 3 dk" etiketi görünür (`LEARNING_WASH_SECONDS`).
- **Yanlış seçenekler:** raftaki diğer ürünler ve hareketler rastgele değil, aynı türden seçilir (başka tozlar, başka temizleyiciler, diğer formüllerdeki hareketler). Doğru şıkkın yeri her siparişte değişir, bu yüzden yer ezberlenemez.
- **Yumuşak uyarlama:** oyuncu arka arkaya iki siparişi %60'ın altında teslim ederse (`ASSIST_BELOW_PERCENT`) sonraki siparişte daha az ürün (−3) ve 3 hareket seçeneği gelir, yönlendirme bir hata erken çıkar. Oyuncuya gösterilmez; iyi bir siparişten sonra kapanır.

### Sipariş üretici

- Eksik hedefi karşılayan uygun tarif garanti edilir; kapalı kıyafetler dolgu olarak da gelmez.
- Aktif sepet bölüm açılınca değişmez. Yeni sipariş ancak açıkça başlatıldığında üretilir.
- Aynı bölüm/hedef/geçmiş ve seed aynı sepeti verir. Kayıttan dönüşte sepet yeniden üretilmez.
- Bütün hedefler tamamlandıktan sonra açık tariflerle serbest tekrar yapılır; az temizlenen lekeler daha yüksek ağırlık alır.
- Sıfır kaynak kurtarma/ürün alımı #5/#8, eski hakların göçü #6 kapsamında ayrıca tamamlanır.

## 5. Leke Kitabı

- Lekelerin çıkarma sırlarını tutar. Oyuncu bir lekeyle (varyantıyla birlikte) karşılaştığı an o lekenin sayfası açılır; hiç görülmemiş lekeler "Kapalı sayfa" olarak durur.
- Bir sayfada şunlar yer alır: lekenin varyantları ve kıyafeti, bir cümlelik özet, numaralı ve ikonlu tarif (her adımın adı ve neden işe yaradığı), kaçınılacak hata ve **"Nasıl yapıldığını izle"** düğmesi (tarif canlandırmasını oynatır). Temizlenen lekelerde "Temizlendi ×N" damgası görünür.
- **Sıkışınca:** leke ekranında kıyafetin sağ üst köşesindeki kitap düğmesi, öndeki lekenin sayfasını doğrudan açar (uzun sayfa kaydırılır; kısa ekranda özet cümlesi gizlenir). Kitaba bakmak ya da tarifi izlemek ücreti veya yüzdeyi düşürmez.
- Ana ekrandaki "Leke kitabı" kutucuğu ilk leke temizlenince açılır; bakım ekranındaki kitap düğmesi ilk siparişten itibaren çalışır.
- Kitabın üç sekmesi vardır:
  - **Lekeler:** yukarıdaki leke sayfaları.
  - **Bakım Defteri:** kıyafet türü başına bir kart (Beyaz pamuk, İpek, Renkli pamuk, Yün, Kot). Bir kart, o türden bir parça **%100** teslim edilince açılır; yıkama, bakım ve kurutma kuralını ve sık yapılan hatayı tutar. Yeni açılan kart teslim fişinde yazılır (`CARE_CARDS`).
  - **Tuzaklar:** oyunun gerçekten cezalandırdığı hatalar ve bedelleri (kumaş hasarı, sıcak su, ovmak, yanlış yıkama sırası, yanlış program, lekeye yanlış ürün, yanlış yerde kurutmak, kumaşı yanlış tanımak, çok kötü teslim; `TRAPS`). Can götürenler ayrıca belirtilir; bildirilen kurallarda "İlk seferinde yalnız uyarılırsın" notu vardır.

## 6. Yıkama ve makineler

- Bir yük 3 dakika yıkanır (`WASH_DURATION_SECONDS`). Öğrenme aşamalarındaki kısa süreler bölüm 4'te.
- Süre gerçek zaman damgasıyla tutulur; oyun kapalıyken de ilerler.
- Çamaşırhanede 3 makine vardır: **Makine 1 oyuncunundur**, Makine 2 ve Makine 3 **kiralanır** (`OWNED_MACHINES`, `RENTED_MACHINES`). Her kiralık makine ayrı ayrı 40 altına 30 dakika açılır (`MACHINE_RENTAL_PRICE`, `MACHINE_RENTAL_SECONDS`) ve kendi süresiyle çalışır.
- Üç yük tek makinede yaklaşık 9, iki makinede yaklaşık 6, üç makinede yaklaşık 3 dakikada biter.
- Kiralama tekrar tekrar alınır: süre bitince yeniden kiralanır, sürerken aynı bedelle +30 dakika uzatılır. Her makinenin kalan süresi en fazla 60 dakika olabilir (`MACHINE_RENTAL_MAX_SECONDS`).
- Kiralama yıkama sırasında biterse içindeki yük yine tamamlanır; makine o yük bitince kaybolur ve diğer makineleri engellemez. Süre bitince oyuncuya "Makine N kirası doldu" notu gösterilir.
- Yıkama ekranında yalnız kullanılabilen ya da içinde yük bitmekte olan makineler görünür, kiralık olanların altında kalan süre yazar ("Kiralık · 29:59"). Keşif aşamasından itibaren tüm açık makineler doluyken ve bekleyen yük varken sıradaki makine için "N. makineyi kirala" düğmesi çıkar (altın yetiyorsa). Çamaşır Odası'nda her kiralık makinenin kendi "Kirala" / "Uzat" düğmesi vardır.
- Tüm yükler bitince oyun kendiliğinden kurutmaya geçer.
- Makinenin altında **yük sırası** görünür: her yük için "sırada", "seçildi", kalan süre ya da "bitti". Birden fazla makinede her çalışan yükün sayacı ayrı görünür.
- Yükler bittiği hâlde açık bir yan iş varsa ekran "Yıkama bitti" der ve oyuncuyu yan işi bitirmeye ya da bırakmaya yönlendirir.

## 7. Hızlı bakım (yan işler)

- Çamaşırhane Yönetimi aşamasından itibaren açılır ve yalnız bir makine çalışırken alınabilir.
- **Pratik içindir:** yalnız daha önce temizlenmiş lekeler gelir; yeni leke yan işte tanıtılmaz. Tamamlanan yan iş, o lekenin temizlik sayısına eklenir.
- Aynı iki ürün + iki hareket kuralıyla temizlenir. Doz harcar; tamamlanınca **+12 altın** verir. Yanlış seçim ana siparişi etkilemez, **can götürmez**, yalnız doz harcar.
- Sipariş başına kapasite: `max(2, askı + katlama rafı − 1)`. Başlangıçta 2'dir, her yeni askı ya da raf +1 ekler.
- Açık bir yan iş varken yıkama bitse de kurutmaya geçilmez; yan iş bitirilmeli ya da bırakılmalıdır.

## 8. Ekonomi

Oyuncu 12 altın ve her üründen 1 paketle başlar. Bir üründen rafta **en fazla 2 paket** bulunur.

| Ürün | Paket fiyatı (altın) | Doz / paket |
|---|---:|---:|
| Limon | 8 | 2 |
| Tuz | 10 | 6 |
| Sirke | 15 | 5 |
| Karbonat | 15 | 5 |
| Talk pudrası | 18 | 5 |
| Sıvı sabun | 20 | 6 |
| Tıbbi alkol | 25 | 4 |
| Safra sabunu | 28 | 6 |
| Gliserin | 30 | 4 |
| Oksijenli ağartıcı | 35 | 5 |

| İstasyon | Başlangıç → üst sınır | Yükseltme bedeli (altın) | Etkisi |
|---|---|---|---|
| Askı alanı | 2 → 6 | 120, 220, 360, 520 | Siparişte +1 hızlı bakım işi |
| Katlama rafı | 1 → 4 | 180, 360, 700 | Siparişte +1 hızlı bakım işi |

Çamaşır makinesi kalıcı olarak satılmaz: Makine 1 sabittir, Makine 2 ve 3 ayrı ayrı 30 dakikalığına 40 altına kiralanır (bölüm 6).

Çamaşır Odası'nda tek seferlik **ekipman** de satılır (`EQUIPMENT`):

| Ekipman | Bedel (altın) | Etkisi |
|---|---:|---|
| Leke çekmecesi | 250 | Raf sınırı 2 paketten 3 pakete çıkar (Dolap, mağaza rafı ve reklam dozu buna göre) |
| Büyüteçli lamba | 220 | Her siparişte bir kez Hisset adımında etiketi okur; kumaş tahminsiz ve cezasız bulunur |
| Kedi minderi | 70 | Süs: ana ekrandaki odada minder durur, kedi arada uğrar |

**Temizlik Dolabı** kartında ürünün dozu ve raf durumu ("Raf: 1 / 2 paket") görünür. Ayrıca karşılaşılan hangi lekelerin tarifinde kullanıldığı ("Tariflerde: Kahve"), alkol ve limonda "İpekte ve yünde kullanma!" uyarısı ve Leke Kitabı'na giden "Tarifleri gör" düğmesi yer alır.

## 9. Ürün bitince

Gerekli ürün bittiğinde oyuncuya şu seçenekler sırayla sunulur:

1. **Altınla paket al** (Dolap fiyatı). Her zaman görünür; altın yetmiyorsa pasif olur.
2. **Reklam izle · 1 doz.** Günde **3 kez** kullanılabilir (`PRODUCT_AD_DAILY_LIMIT`). Sayaç cihazın yerel gününe göre gece yarısı sıfırlanır.
3. Günlük reklam hakkı bitince **Mağazaya git** düğmesi çıkar. Mağaza eksik ürün en üstte olacak şekilde açılır ve o andan sonra, 3 sipariş tamamlanmamış olsa bile açık kalır.

- Kalan hak sayısı ve "günde 3 kez" kuralı **oyuncuya gösterilmez**; reklam düğmesi hak bitince yerini mağaza düğmesine bırakır.
- Reklam sağlayıcısı olmayan bir sürümde reklam düğmesinin yerine, altın yetmiyorsa "Ücretsiz yardım · 1 doz" çıkar. Aynı günlük 3 hakkı kullanır.
- Haklar ertesi gün yenilendiği için stok bitmesi kalıcı kilit oluşturmaz.

## 10. Reklamlar

| Reklam | Ne zaman görünür | Ödül | Sınır |
|---|---|---|---|
| Ürün reklamı | Gerekli ürünün stoğu 0 iken leke ekranında | 1 doz | Günde 3 |
| Can reklamı | Eksik can varken teslim ekranında; Keşif aşamasından itibaren Odada da | +1 can | Sipariş başına 1, iki can reklamı arasında 10 dk |

- Ödül yalnız reklam sonuna kadar izlenirse verilir; erken kapatılırsa verilmez.
- Zorunlu ya da geçiş reklamı yoktur.

## 11. Mağaza (gerçek para)

Tüm mağaza ürünleri tüketilebilir (consumable) ürünlerdir.

| Kimlik | İçerik | Satılmadığı durum |
|---|---|---|
| `gold_250` | 250 altın | — |
| `gold_700` | 700 altın | — |
| `lives_full` | Canları 5'e tamamlar | Canlar zaten doluyken |
| `starter_bundle` | 300 altın + 5 can | — |
| `shelf_<ürün>` (10 adet) | O ürünün rafını tamamen doldurur | Raf zaten doluyken |

- Mağaza Keşif aşamasında (3 tamamlanmış sipariş) ana ekranda açılır. Daha önce açılabilmesinin tek yolu bölüm 9'daki yönlendirmedir.
- Mağaza bölümleri: Temizlik ürünleri (oyuncunun karşılaştığı ürünler; Keşif aşamasından itibaren hepsi), Altın, Can ve paketler.
- Fiyatlar şimdilik yer tutucudur (`MOCK_PRICES`). Gerçek fiyatlar App Store / Google Play'den gelecek.

## 12. Bildirimler

- Oyuncu oyundan çıkarken iki hatırlatma planlanır, oyuna dönünce iptal edilir:
  - **Yıkama:** tüm yükler başlatıldıysa son makine bitince "Çamaşırlar hazır"; başlatılmamış yük varsa yük alabilecek ilk makine boşalınca "Makine boşaldı" (süresi biten kiralık makine sayılmaz).
  - **Canlar:** eksik can varsa 5 can dolduğunda "Canların doldu".
- Oyuncu yalnız **bildirim almak isteyip istemediğini** seçer (Ayarlar → Bildirimler → Bildirim al). Başka bildirim ayarı ya da açıklaması gösterilmez.

## 13. Ayarlar

- **Dil:** Türkçe / English. İlk açılışta cihaz dili Türkçeyse Türkçe, değilse İngilizce seçilir.
- **Ses efektleri** ve **Titreşim:** açık/kapalı.
- **Bildirimler:** açık/kapalı.
- İlerleme sıfırlama **yoktur**.
- Ayarlar ilerlemeden ayrı bir dosyada tutulur (`user://settings.cfg`).

## 14. Dil desteği

- Kaynak dil Türkçedir: koddaki her görünür metin Türkçe yazılır ve `tr("...")` içine alınır.
- İngilizce karşılıklar `scripts/locale_en.gd` içindedir; anahtar Türkçe metnin kendisidir.
- Yeni bir metin eklenince İngilizcesi de bu dosyaya eklenmelidir. `%s` ve `%d` yer tutucuları aynı sırada kalmalıdır.
- Testler şunları denetler:
  - koddaki her `tr()` metninin İngilizcesi var,
  - yer tutucular iki dilde eşleşiyor,
  - sözlükte kullanılmayan girdi yok,
  - İngilizce ekranlarda Türkçe metin kalmıyor.
- Geliştirici alanı çevrilmez, yalnız Türkçedir.

## 15. Geliştirici alanı (dev)

Yalnız geliştirme sürümlerinde (editörden çalıştırma, debug export) ekranın sağ kenarında küçük bir **DEV** sekmesi görünür. Sekme oyun düzeninin dışında yüzer; üst çubuk ve ekranlar DEV'li ve DEV'siz sürümde aynıdır. Yayın (release) sürümünde sekme ve alan hiç yoktur (`OS.is_debug_build()`).

- **Gizleme:** geliştirici alanındaki "DEV düğmesini gizle" sekmeyi kaldırır. Geri açmak için Ayarlar → Geliştirici → DEV düğmesi (bu satır yalnız geliştirme sürümünde görünür). Tercih cihazda saklanır (`settings.cfg`, `dev/button_hidden`).

| Bölüm | İçerik |
|---|---|
| Altın | +100 / +1000 / +10000 ya da istenen miktar (eksi değer altın düşer) |
| Güçlendirmeler | **Hızlı yıkama** (yeni başlayan her yük 5 sn), **Reklamları atla** (test reklamı beklenmeden ödül), **Sınırsız can**, **Ürünler bitmez** |
| Hızlı işlemler | Canları doldur, Tüm rafları doldur, Yıkamayı bitir, Reklam haklarını yenile, İstasyon + ekipman (hepsi en üst seviyede ve odada), Kitabı tamamen aç (tüm leke sayfaları ve Bakım Defteri kartları; bütün leke türleri temizlenmiş sayılır, yeni leke canlandırması açılmaz) |
| Aşamaya atla | Altı aşamadan birinde (İlk Gün … Uzman) yeni sipariş başlatır; açık sipariş silinir. Öğrenmeyi, zorluk kademelerini ve açılan alanları denemek için |
| Durum | Tamamlanan sipariş, aşama, bugünkü reklam hakkı, mağazanın açık olup olmadığı |
| Bildirimler (test) | Bekleyen ve gösterilmiş test bildirimleri; "Şimdi planla" düğmesi oyundan çıkmayı taklit eder |
| Düğme | DEV düğmesini gizle (Ayarlar'dan geri açılır) |
| Kayıt | İlerlemeyi sıfırla (iki kez dokunarak onaylanır; kural kartları ve yeni leke durumu da sıfırlanır) |

- Güçlendirmeler bu cihazda saklanır, oyuncu kaydına yazılmaz.
- "Siparişe dön" düğmesi doğrudan açık siparişe götürür.

## 16. Kayıt dosyaları

| Dosya | İçerik |
|---|---|
| `user://little_laundry_save.json` | Oyun ilerlemesi: altın, stok, canlar ve o siparişte kaybedilen can, tanınan kumaşlar, açık sipariş (sepet, lekeli parçalar, kumaş testleri ve tahminleri, parça yüzdeleri, tohum, bu siparişte kesilmiş yıkama hataları), müşteri, Leke Kitabı sayfaları, temizlenmiş leke varyantları (yeni leke gösterimi için), bildirilen can kuralları ve bildirildikleri sipariş, Bakım Defteri kartları, temizlik sayıları, son iki siparişin yüzdesi, istasyonlar, ekipman ve lamba kullanımı, reklam hakkı, işlenmiş satın almalar. Kayıt v9 sağlama toplamı, atomik yazım ve son iyi yedek kullanır. Eski haklar ayrı korunur; bilinmeyen gelecek sürüm üzerine yazılmaz. Ayrıntı: `docs/development/save-migration.md` |
| `user://settings.cfg` | Dil, ses, titreşim, bildirim, dev güçlendirmeleri ve DEV düğmesinin gizli olup olmadığı |
| `user://mock_notifications.json` | Test modunda planlanmış bildirimler |

macOS'ta `user://` klasörü: `~/Library/Application Support/Godot/app_userdata/Little Laundry/`.

## 17. Test modu (mock) ve gerçek entegrasyon

Mağaza, ödüllü reklam ve bildirimler şimdilik **test modunda** çalışır: satın alma onay penceresi gerçek ödeme almaz, reklam 3 saniyelik örnektir, bildirimler telefona düşmez. Oyun kuralları gerçek sağlayıcılar bağlandığında değişmez. Hangi eklentinin hangi çağrıyla bağlanacağı `docs/economy-and-liveops.md` belgesindedir.

## 18. Kod haritası

| Dosya | Sorumluluk |
|---|---|
| `scripts/game_state.gd` | Sipariş akışı, parça yüzdeleri, ödeme, stok, can ve bildirilen can kuralları, yeni leke takibi, yanlış seçenekler, reklam hakları, satın alma ödülleri |
| `scripts/stain_catalog.gd` | Kıyafet türleri, lekeler ve varyantları, kumaş kuralları |
| `scripts/order_generator.gd` | Tohumlu sipariş üretici |
| `scripts/economy_rules.gd` | Ekonomi sabitleri, mağaza kataloğu, günlük reklam sınırı |
| `scripts/progression_rules.gd` | Aşama basamakları, zorluk ayarları, açılan alanlar, öğrenme yıkama süreleri |
| `scripts/wash_queue.gd` | Zaman damgalı makine işleri |
| `scripts/care_hints.gd` | Öğretici ipucu metinleri, tarif adımları ve hareket ikonları |
| `scripts/stain_demo.gd` | Yeni leke ve Leke Kitabı için tarif canlandırması |
| `scripts/fabric_probe.gd` | Hisset testlerinin kıyafet üstündeki hareket yüzeyi |
| `scripts/monetization_service.gd` | Mağaza ve reklam (test modu + gerçek sağlayıcı bağlantı noktası) |
| `scripts/notification_service.gd` | Bildirim planlama (test modu) |
| `scripts/app_settings.gd` | Ayarlar dosyası |
| `scripts/localization.gd`, `scripts/locale_en.gd` | Dil altyapısı ve İngilizce metinler |
| `scripts/dev_tools.gd` | Geliştirici alanı işlemleri |
| `scripts/save_data.gd` | Kayıt okuma/yazma |
| `scripts/main.gd` | Tüm ekranlar ve arayüz; tarif şeridi, Leke Kitabı sayfası, kural kartları, kalp animasyonu |
| `tools/run_tests.gd` | Otomatik testler |
| `tools/capture_ui.gd` | Ekran görüntüsü önizlemeleri (galeri: `docs/screen-gallery.md`) |

## 19. Tasarım belgesinde olup henüz kodda olmayanlar

Tasarım tuvalindeki (`Little Laundry — Tactile Puzzle.html`) panolarla karşılaştırma:

- **Tekrar yıka** ekranı kasıtlı olarak yok: teslimat geri çevrilmez.
- **Sırayla yıka:** beklerken "Köpük taştı: baloncukları patlat" mini oyunu ve yıkamayı iptal etme.
- **Kurut:** "Bulut geliyor: hassasları içeri al" hava olayı.
- **Leke formülü:** su sıcaklığı seçimi (soğuk/ılık) ve ürünle suyun "leke kasesinde" birleştirilmesi; "ürün azaldı" uyarı satırı.
- **Çamaşır Odası:** ekipman yuvaları (ör. 4/6) ve "Uzun çamaşır ipi" (askı alanı yükseltmesiyle aynı işi gördüğü için eklenmedi).
- **Bakım Defteri:** Havlu, Payetli elbise ve Karışım kumaş kartları (bu kıyafetler oyunda ve görsellerde yok); ileri sepetlerde etiketlerin kaybolması.
- Kısmi leke sonucu (%50–99 iz kalır), tutmayan karışımlar (sirke + karbonat), hassas parçalar için file torba, desenli/renkli gömlek türleri.
- Özel müşteri istekleri (ör. "kalite en az %90") ve ustalık yıldızları.
