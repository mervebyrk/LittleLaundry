# Little Laundry görsel yönü

> Bu belge mevcut uygulamanın tarihsel yönünü ve varlık envanterini korur. Yeni tasarım kararlarının bağlayıcı kaynakları [tasarım yenileme yol haritası](design-roadmap.md), [tasarım sistemi](design-system.md) ve [görsel üretim prompt standardıdır](asset-prompt-guide.md).

## Tipografi

Arayüz ailesi, ilk HTML tasarımında da kullanılan Nunito'dur. Latin Extended kapsamı Türkçe karakterleri destekler. Gövde metni 14–15 px, yardımcı metin 12–13 px, o anki işin başlığı 22 px ve karşılama başlığı 30 px kullanır. Düğmeler kısa ve cümle düzenindedir: “Başla”, “Lekeye uygula”, “Sola katla”.

Font dosyası `assets/fonts/Nunito-Variable.ttf`, lisansı `assets/fonts/OFL.txt` altında tutulur.

Değişken fontun varsayılan ağırlığı 200'dür (ExtraLight) ve suluboya zemin üzerinde soluk okunur. Arayüz bu yüzden `FontVariation` ile gövde metninde 600, vurgularda 800, başlıklarda 900 ağırlık kullanır.

Nunito'da ★, ♥, ✓ ve ok karakterleri yoktur; bu simgeler `scripts/ui_icon.gd` ile kodda çizilir. Ürün ve sepet ikonları artık `assets/reference/` altındaki bağımsız SVG dosyalarından alınır; büyük suluboya atlaslarından kırpılmaz.

## Referans ve stil

Kaynak `Little Laundry — Tactile Puzzle.html` içindeki Leke formülü, Hazırla, Renklerine ayır, Sırayla yıka, Kurut ve Katla panolarıdır. Oyun sırası `little_laundry_oyun_akisi.docx` ile karşılaştırılmıştır. İlk tuvalin ortak düzeni büyük bir kıyafet/makine sahnesi, üstte az sayıda gösterge ve altta kısa iş yönergesidir.

- Mor mürekkep `#4A3D5C`, koyu mor kontrol `#5B4A6E`, pastel mor duvar, krem araç alanı, açık ahşap zemin ve yeşil ana eylem.
- Leke bakımı/hazırlık/katlamada sıcak çalışma yüzeyi; kurutmada açık mavi oda tonu.
- Arka plan `scripts/room_backdrop.gd` ile çizilir. Duvarın hafif noktaları ve sade zemini kıyafetin arkasında kalır; yoğun oda illüstrasyonu oynanış arkasında kullanılmaz.
- Aktif kıyafet, ürün, leke, sepet ve makine görselleri özgün HTML'nin vektör çizimleridir. `tools/export_reference_art.py` 27 çizimi deterministik olarak çıkarır; iki ek istasyon SVG'si aynı dilde hazırlanmıştır. Eski PNG'ler geri dönüş için saklanır, ana ekranlar bunları yüklemez.
- Etiket ve yönergeler resme gömülmez. Dokunma işareti ve yön okları kodda çizilir.

## Ekran hiyerarşisi

1. Üstte geri, ekran adı, can ve altın bulunur. Küçük noktalar bakım sırasındaki konumu gösterir.
2. Ortada tek iş nesnesi vardır: kıyafet, makine veya teslim sepeti. Aynı alanın etrafına çok sayıda açıklama kartı eklenmez.
3. Alttaki sabit araç alanı bir iş başlığı, kısa yönerge ve o adımın araçlarını içerir. Oyuncu ana eylemi bulmak için ekranı kaydırmaz.
4. Ayrıntılı neden ve doğru yöntem `?` ile açılır. İlk sipariş doğrudan yönlendirir; sonraki siparişlerde açıklama istenebilir. Yardım almak kaliteyi düşürmez. Metinler oyuncuya doğrudan konuşan kısa cümlelerdir; zor bir adım paragrafla değil gösterimle öğretilir.
5. Leke Kitabı, Dolap ve Oda ana ekrandaki oda bağlantılarından açılır; Leke Kitabı ayrıca leke ekranında kıyafetin sağ üst köşesindeki kitap düğmesiyle açılır. Hiç temizlenmemiş bir lekede kıyafetin sol üst köşesinde tarifi yeniden oynatan ▶ düğmesi bulunur. Bakım sırasında oda menüsü görünmez; geri düğmesi iş kaybetmeden ana ekrana döner.

Ana ekran bir giriş alanıdır; ilk açılışta veya kayıtlı oyuna dönüşte kıyafet göstermez. `home_room.gd`, PDF'nin Çamaşır Odası panosundaki yuvarlak pencere, makine ve rafları mevcut mor/krem/ahşap paletle sade bir oda çizimine dönüştürür. Çizim dekoratiftir; üzerine basılabilen gizli alanlar yoktur.

- Tek yeşil ana eylem: “Oynamaya başla / Devam et / Fişi aç”. Kıyafet ve bakım araçları ancak bu düğmeden sonra görünür.
- Altta üç alan: Leke kitabı, Dolap ve Oda. Kilitli alanlarda açılma şartı kısaca yazılır; düğme devre dışıdır. Keşif ve sipariş ilerlemesi mevcut kilitleri açar; giriş ekranı bunları atlatmaz.
- Mağaza yalnız mevcut açılma koşulu sağlanınca ikincil bağlantı olarak görünür. Ana ekranda stok listesi, bakım araçları, kalite kartları ve uzun öğretici metin bulunmaz.
- Küçük/yatay ekranlarda ikinci karşılama cümlesi kaldırılır ve oda çizimi küçülür. Ana eylem ve alan bağlantıları sabit kalır; oda çizimi kaydırmadan görünür.
- Oyuna girip ana ekrana dönmek doz tüketmez, siparişi sıfırlamaz ve katlama adımını değiştirmez.

Başarılı her dokunuşta ayrıca metin kutusu açılmaz; işin ilerlemesi görünür. Hatalarda kısa süreli geri bildirim gösterilir.

## Adım adım öğretim

- Leke: önce ürünü seç, sonra uygula. İlk üç ürün yan yana görünür; katalog büyüdüğünde raf yatay kayar. Hareket aşamasında ürün rafı kapanır; hareketler iki sütunlu, simgeli düğmelerdir. Bilinen hareket kıyafete veya düğmeye dokunarak yapılır.
- Yeni leke: tarif önce kısa bir canlandırmayla oynar (ürün lekeye iner, hareket kıyafetin üstünde yapılır, leke adım adım solar; altta "2 / 4 · Serp ve beklet" ve tek cümlelik neden). Leke temizlenene kadar kıyafetin altında ikonlu tarif şeridi kalır: yapılan adımlar yeşil ve işaretli, sıradaki adım altın çerçeveli. Kısa ekranlarda şerit yalnız simgeleri gösterir; yatay ekranda canlandırma ile açıklamalar yan yana durur.
- Leke Kitabı sayfası: numaralı, simgeli tarif; her adımın altında nedeni, kırmızı çarpıyla "yapma" satırı ve "Nasıl yapıldığını izle" düğmesi. Uzun sayfa pencerede kaydırılır.
- Can kuralları: yanlış ürün ve yanlış kurutma ilk karşılaşmada kalp simgeli "Canını koru" kartıyla anlatılır. Can gidince üstteki kalp sayacı kızarıp sallanır ve altından küçük bir "−1" düşer.
- Hazırlık: cep, kapama ve ters çevirme ayrı ayrı gösterilir; gelecek işlemler aynı anda listelenmez.
- Ayırma: büyük kıyafetin altında üç resimli sepet vardır. Sürükleme ve sepete dokunma desteklenir.
- Yıkama: önce sepet, sonra program seçilir. Makine çalışırken geri sayım ve bir sonraki uygun eylem görünür; ek bakım işi ayrı açılır.
- Kurutma: üç kısa, ikonlu seçenek (Güneşte as, Gölgede as, Düz ser). İlk gömlek için asma yöntemi açıkça söylenir.
- Katlama: kıyafet üzerinde tek yön oku ve aynı hareket için dokunma alternatifi.
- Teslim: kısa kalite/ödeme fişi ve sonraki sipariş düğmesi. Tarif açıklaması yardımda kalır. Ödemeli teslimde konfeti atılır; %20 altı teslim kutlanmaz.
- Stok yokluğu: kullanılamayan ürün rafı yerine paket alma ve uygun destek seçenekleri gösterilir. Bağlı olmayan reklam/ödeme sağlayıcılarına ait teknik metinler oyuncuya gösterilmez.

## Uyarlama ve doğrulama

Dikey ekranda sahne ile araç alanı alt alta, yatay ekranda yan yana yerleşir. Küçük telefonlarda illüstrasyon ve boşluklar küçülür; etkileşim alanları korunur. Kısa alanda sahne/oda içeriği kayabilir; araç alanı görünür kalır. Sayaçlar yalnız etiketleri günceller, basılmakta olan düğmeleri her saniye yeniden oluşturmaz.

Kontroller 320×568, 390×844, 768×1024, 844×390 ve 1366×768 boyutlarında gerçek arayüz sınırlarını ölçer. İlk sipariş, ekrandaki düğmeler aracılığıyla leke bakımından ödemeye kadar test edilir. `tools/capture_ui.gd` kayıt dosyasına dokunmadan örnek ekranlar oluşturur; masaüstü pencere sınırından bağımsız gerçek boyutlu Godot görüntüsü alır.

## Üretilen assetler

### Referansa uyumlu güncel set

`assets/reference/`: 5 kıyafet, 10 ürün, 8 leke, 3 sepet, 1 makine ve 2 istasyon (29 SVG). Kaynak HTML değişmez. Tarayıcıya özgü `sc-camel-*` öznitelikleri standart SVG'ye çevrilir; Godot'ta desteklenmeyen filtreler çıkarılır. Filtre olmadan sert çizgilere dönüşen dekoratif kumaş vurguları kaldırılır; silüet ve dikişler korunur. Ambalaj ve makine üzerindeki sabit yazılar çıkarılır; gerçek isim, doz ve zaman Godot kontrollerinde çevrilebilir kalır.

Kahve de diğer lekeler gibi bağımsız katmandır. Leke konumu sahnenin genişliğine değil kıyafetin gerçek çizim alanına bağlıdır; yatay ekranda kumaştan kopmaz. Katlama ve ovalama aynı animasyon altyapısını kullanır.

Dolap, Leke Kitabı ve Bakım Defteri önce kısa bir liste gösterir. Ürün açıklaması/satın alma, leke tarifi ve kumaş kuralları ayrı detay görünümünde açılır. Üst geri düğmesi detaydan listeye döner. Oda, İstasyonlar/Ekipman sekmelerine ayrılır. Teslimde sepet küçültülerek ödeme fişine öncelik verilir. Kilitli içerikler açılmaz; ekonomi, kayıt ve sipariş kuralları değişmez.

Güncel sayfa görselleri ve kapsam: [Ekran galerisi](screen-gallery.md).

### Canlı istasyon alanları

`station_area.gd`, oyun durumunu değiştirmeden mevcut vektör paletiyle çalışma ortamını çizer. Bakım masasında yalnız satın alınmış lamba, leke çekmecesi ve minder gösterilir. Hisset aşamasında lambanın en az 44 px dokunma alanı vardır; mevcut sipariş başına tek etiket okuma kuralını kullanır. Yan leke işleri de aynı masa üzerinde gösterilir.

Yıkamada sahip olunan 1–3 makine, her birinin yük adı, kalan süresi ve boş/hazır durumu görünür. Çalışan makinenin tamburu döner. Bir yük bittiğinde diğer makinenin çamaşırı görsel olarak yer değiştirmez. Kurutmada 2–6 askı yeri, katlamada 1–4 raf gözü çizilir. Tamamlanan son parçalar mevcut yer sayısıyla sınırlı küçük görseller olarak gösterilir; bunlar yeni bir depolama veya kapasite engeli eklemez. Altın, süre ve kayıt kuralları değişmez.

İstasyon dekoru dokunma hareketlerini engellemez. Kıyafet, leke ve katlama animasyonu aynı sahnede kalır. Alanlar telefon, tablet ve yatay yerleşime ölçeklenir; makine gövdeleri en-boy oranını korur. Güncel görüntüler [istasyon galerisindedir](screen-gallery.md#oyun-içi-istasyonlar).

### Oynanış hareketleri

Hareketler ekranın odağındaki kıyafete uygulanır; yeni bilgi panelleri açılmaz. Ürün uygulamasında damlalar, ovalamada küçük daireler çizen bez ve köpük, tamponlamada kısa bastır-kaldır hareketi görünür. Leke opaklığı aynı hareket sırasında yeni temizlik oranına ulaşır. Parmağın kumaş üzerinde izlediği kısa yol da gösterilir; tek sürükleme bir hamledir.

Katlama, kıyafetin kenarını menteşe etrafında çeviren 2D doku parçalarıyla yapılır. Kapanan yüz hafifçe gölgelenir. Bir sonraki adımda önceki katlar korunur; son kat tamamlanınca kıyafet küçülüp raf çizgisine yerleşir. Bu, fizik tabanlı kumaş simülasyonu değildir.

Ayırmada kıyafet yaklaşık 0,45 saniyede doğru sepete gider; yanlış seçimde yerinde kısa bir geri tepme olur. Kurutmada asma ve düz serme ayrı hareketlerdir. Ovalama yaklaşık 0,58 saniye, normal katlama 0,62 saniye, son kat ve yerleştirme 0,9 saniye sürer.

Hareket sırasında ikinci giriş aynı siparişi yeniden işlemez. Model tek kez güncellenip kaydedilir; görsel değişimi animasyon bitince tamamlanır. Yeniden boyutlandırma ve arka plana geçişte hareket güvenle son duruma alınır. Küçük ekran ölçüleri, seri dokunmalar, dokunma/fare emülasyonu ve kat durumunun korunması test edilir.

### Önceki bitmap seti (arşiv)

- `laundry_room_background.png`: Telefon ve tablet oranlarında kırpılabilecek, merkezinde UI için sakin alan bulunan 9:16 çamaşır odası.
- `white_shirt_coffee.png`: Şeffaf zeminli, kurumuş kahve lekeli beyaz gömlek.
- `laundry_baskets.png`: Beyaz, renkli ve koyu yükleri gösteren üçlü şeffaf hasır sepet seti.
- `washing_machine.png`: Köpüklü çamaşırlar görünen şeffaf zeminli krem çamaşır makinesi.
- `silk_blouse.png`: Pudra-pembe, bağlamalı ipek bluz; şeffaf zeminli tam kıyafet kesiti.
- `red_tshirt.png`: Mercan tonlu, küçük güneş desenli pamuklu tişört; şeffaf zeminli tam kıyafet kesiti.
- `wool_sweater.png`: Adaçayı yeşili, kablo örgülü yün kazak; şeffaf zeminli tam kıyafet kesiti.
- `blue_jeans.png`: Soluk mavi, sıcak sarı dikişli kot pantolon; şeffaf zeminli tam kıyafet kesiti.
- `clean_white_shirt.png`: Kahve lekeli gömleğin temizlenmiş, şeffaf zeminli oyun karşılığı.
- `drying_rack.png`: Kurutma aşaması için ahşap raf, ip, mandal ve katlı havlu vignette'i.
- `folding_table.png`: Katlama aşaması için üzerinde yön çizgileri bulunan ahşap masa vignette'i.
- `cleaning_products_shelf.png`: On bakım ürününü iki rafta, metinsiz ambalajlarla gösteren Temizlik Dolabı vignette'i.
- `stain_wine.png`, `stain_grass.png`, `stain_oil.png`, `stain_ink.png`, `stain_mud.png`, `stain_sweat.png`, `stain_rust.png`: Kıyafetten bağımsız, şeffaf zeminli leke katmanları.
- `care_foam.png`, `care_brush.png`, `care_rinse.png`: Leke bakım hareketleri sırasında kıyafetin üzerinde gösterilen şeffaf efekt ve araç katmanları.
- `delivery_basket.png`: Beş temiz kıyafeti, kurdeleli boş fişle birlikte taşıyan şeffaf teslim sepeti.

Tüm görseller yerleşik `imagegen` aracıyla, mevcut konsept panosu yalnızca stil ve palet referansı olarak kullanılarak üretildi. Kompozisyonlar özgündür.

## Üretim prompt özeti

Arka plan: sıcak ve güneşli butik çamaşır odası; ahşap raflar, havlular, bitkiler; merkezde oynanış katmanı için negatif alan; metin, logo ve UI yok.

Gömlek: tek, eksiksiz beyaz düğmeli gömlek; alt ön bölümde kurumuş kahve halkası ve damlaları; sıcak gün ışığı; temiz gerçek alfa; metin, askı, masa ve el yok.

Sepetler: aynı ölçekte üç sıcak hasır sepet; beyaz, pastel renkli ve koyu çamaşır grupları; yatay sıra; temiz gerçek alfa; metin ve etiket yok.

Çamaşır makinesi: krem emaye, adaçayı ve pirinç detaylı tek önden yüklemeli makine; camda köpük ve soluk çamaşırlar; temiz gerçek alfa; marka ve yazı yok.

Kıyafet seti: tek ve eksiksiz kıyafet, hafif üstten ön görünüş, geniş şeffaf pay; kumaşa özgü ipek, pamuk, örgü ve denim dokusu; aynı sıcak gün ışığı ve guaj/suluboya işçiliği; metin, askı, masa, el ve marka yok.

Temiz gömlek: kahveli gömleğin silüet ve perspektifini koruyan, lekesiz ve şeffaf karşılık; yıkama sonrası aşamalarda kullanılır.

Kurutma ve katlama vignette'leri: sıcak bal rengi ahşap, yumuşak guaj dokusu, yatay mobil oyun kartı kompozisyonu; rafın ipi kıyafet yerleşimi için boş, masanın yüzeyi kat izlerini göstermek için sade tutulur.

Temizlik Dolabı: iki katlı ahşap rafta limon, tuz, sirke, karbonat, talk, sıvı sabun, alkol, safra sabunu, gliserin ve oksijenli ağartıcı; marka ve okunabilir etiket olmadan renk ve kap biçimiyle ayrıştırılır.

Leke katmanları: kare tuvalde merkezlenmiş ve geniş alfa payı bırakılmış şarap, çim, yağ, mürekkep, çamur, ter sarısı ve pas izleri; her biri küçük ekranda farklı silüet ve renkle okunur. Oyun içinde temizleme ilerlemesi arttıkça katman opaklığı azalır.

Bakım efektleri: tamponlama/ovma/yumuşatma için hafif köpük, kuru çamur için kısa ahşap fırça, durulama ve bekletme için kıvrımlı su sıçraması; kıyafeti tamamen kapatmayacak alfa yoğunluğunda kullanılır.

Teslim sepeti: beyaz gömlek, mercan tişört, pudra bluz, adaçayı kazak ve kotun katlı halde bulunduğu bal rengi hasır sepet; fiş metni Godot arayüzünde ayrı çizilir.

## Sıradaki asset sırası

1. Oyuna henüz eklenmeyen kıyafet türleri için aynı vektör dilinde varlıklar
2. Mevcut 2D katlamaya kumaşa özgü ek kıvrım detayları
3. Gelecekteki hava ve köpük olayları için animasyonlar (oynanış kapsamı ayrıca belirlenmeli)
