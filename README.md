# Little Laundry

Little Laundry, çamaşır bakımını küçük dokunsal bulmacalara dönüştüren, dikey mobil ekran için tasarlanmış bir Godot oyun prototipidir.

## Oynanabilir ilk dilim

Mevcut prototip şu akışı baştan sona oynatır:

1. Yeni bir kumaş gelince kumaşı tanıma (Hisset): dört dokunsal testten (sık, su damlat, avuçla, ışığa tut) oyuncunun seçtiği ikisiyle; yanlış seçim 1 can götürür, doğru bilinen kumaş bir daha sorulmaz. Ardından sekiz farklı leke ve varyantları için ürün ve kumaş hareketlerini doğru sırayla uygulama
2. Kıyafeti yıkamaya hazırlamak için ters çevirme
3. Beş parçayı Beyazlar, Renkliler ve Koyular sepetlerine ayırma
4. Sepetleri açıktan koyuya seçip yükün içeriğine uygun Normal veya Hassas programda üç dakikalık yıkama
5. Kumaşa göre güneşte, gölgede ya da düz sererek kurutma
6. Yönlü sürükleme hareketleriyle kuruyan parçaları katlama
7. Müşteri adıyla parça bazlı teslim fişi ve ödeme

Her parçanın kendi temizlik yüzdesi vardır; bakım hataları o parçanın yüzdesini ve ücretini düşürür. Teslimat geri çevrilmez: tam temizlenen parça tam ücret alır, diğerleri yüzdesi kadar alır, %20'nin altındaki sipariş ödeme almaz. Can kıyafeti bozan hatalarda (lekeye yanlış ürün, yanlış yerde kurutmak, ipek/yünde alkol ya da limon, hassas yükü Normal programda yıkamak, sıcak suyla lekeyi sabitlemek), Hisset'te yanlış kumaş seçiminde ve %20'nin altındaki teslimde gider; bir siparişte en fazla 2 can gider. Yanlış ürün ve yanlış kurutma kuralları ilk karşılaşmada bir kartla anlatılır ve o sipariş yalnız uyarır. Oyun kuralları `little_laundry_oyun_akisi.docx` belgesindeki güncel tasarımdan alınmıştır.

Meta ilerleme de kullanılabilir durumdadır:

- Karşılaşılan lekelerin numaralı, ikonlu tariflerini tutan ve her tarifi canlandırarak gösterebilen, bakım ekranından da açılabilen Leke Kitabı; kusursuz teslimle açılan Bakım Defteri kartları ve Tuzaklar sayfası
- Yeni bir leke ilk kez gelince tarifini adım adım canlandıran kısa gösterim ve o leke temizlenene kadar ekranda kalan ikonlu tarif şeridi
- Tohumlu sipariş üretici: Keşif'te her siparişte yeni leke, sonra en az temizlenen lekeler; taze/kurumuş/sabitlenmiş ve kumaşa göre değişen leke varyantları
- On ürünün paket fiyatı, doz miktarı ve iki paketlik raf sınırıyla Temizlik Dolabı
- Altın, ürün stokları ve keşfedilmiş lekeler için yerel JSON kayıt sistemi
- Beş can ve ücretsiz zamanlı can yenileme; can kıyafet hasarında (yanlış ürün ve yanlış kurutma dahil), yanlış kumaş seçiminde ve çok kötü teslimde gider (siparişte en fazla 2); can gidince kalp sayacı sallanır
- Uygulama kapalıyken de ilerleyen üç dakikalık, zaman damgalı makine işleri
- Makine çalışırken tamamlanabilen, stok tüketip altın kazandıran sınırlı hızlı leke işleri
- Bir sabit makine ve altınla ayrı ayrı 30 dakikalığına kiralanan, tekrar kiralanıp uzatılabilen iki makine; altınla açılan askı alanı ve katlama rafı kapasitesi; Leke çekmecesi, Büyüteçli lamba ve Kedi minderi ekipmanları
- Oynarken görülen bakım masası, satın alınan ekipmanlar, yük/süre göstergeli makineler ve kapasiteye bağlı askı/raf alanları
- Doğrulanmış mağaza işlemi ve tamamlanmış ödüllü reklam callback'i bekleyen sağlayıcıdan bağımsız gelir katmanı
- Mağaza: altın, can ve başlangıç paketlerinin yanında her temizlik ürünü için ayrı raf doldurma paketi (şimdilik test modunda, gerçek ödeme alınmaz)
- Ürün bitince reklam izleyerek 1 doz alma; günde 3 kez, sonrasında mağazaya yönlendirme
- Sipariş başına bir kez `+1 can` reklam desteği
- Yıkama bitince ve canlar dolunca yerel bildirim (şimdilik test modunda, oyuna dönünce gösterilir)
- Ayarlar: Türkçe/İngilizce dil seçimi, ses efektleri, titreşim ve bildirimler (ilerleme sıfırlama yok)
- İlk siparişte rehberli üç seçenekten başlayıp dolap, oda, yan işler ve teklifleri sırayla açan kademeli öğretim; can götüren yeni kuralları ilk karşılaşmada anlatan "Canını koru" kartları

Oyunun tüm güncel kuralları ve yapısı `docs/game-rules.md` belgesinde toplanır. Sistemin nasıl çalıştığını (sipariş durum makinesi, makine kiralama, ekonomi akışı, kod mimarisi) şemalarla anlatan ekip kılavuzu `docs/system-guide.md` belgesindedir. Ekonomi dengesi, etik gelir ilkeleri ve üretim entegrasyonu sınırları `docs/economy-and-liveops.md` belgesinde açıklanır.

Tasarım yenilemesinin bağlayıcı sırası `docs/design-roadmap.md`, görsel ve responsive kuralları `docs/design-system.md`, üretilecek bütün bitmap varlıkların ortak prompt çerçevesi ise `docs/asset-prompt-guide.md` içindedir. Yeni ekran ve görsel çalışmaları bu üç kaynaktan ilerler.

Geliştirme sürümünde (editörden çalıştırınca) ekranın sağ kenarında küçük bir **DEV** sekmesi görünür: altın ekleme, hızlı yıkama, reklam atlama, sınırsız can/ürün, aşamaya atlama ve ilerleme sıfırlama buradadır. Sekme oyun düzeninin dışında durur; geliştirici alanından gizlenir, Ayarlar → Geliştirici'den geri açılır. Yayın sürümünde bu alan yoktur.

## Responsive arayüz

Güncel tasarım ve yeni detay sayfaları: [Ekran galerisi](docs/screen-gallery.md). Kıyafetlerde `assets/generated/` içindeki mevcut sıcak-pastel üretim renderları; lekelerde görünürlük ve gerçek zamanlı solma için ayrı prosedürel SVG katmanları kullanılır. v05 kaynak/lisans araştırması: [asset provenance](docs/design-v05/asset-provenance.md).

- 320×568 küçük telefonlardan tablet ve yatay masaüstü pencerelerine kadar akışkan içerik genişliği
- Dikey tabletlerde 760 px okunabilir sütun; yatay tabletlerde sahne ve görev panelini kullanan 1180 px'e kadar iki bölgeli tuval
- Kısa ekranlarda kaydırılabilir içerik ve sıkıştırılmış boşluklar
- Mobil güvenli alan (çentik ve ana ekran göstergesi) payları
- İlk tasarım tuvaline uygun pastel oda, sade ahşap zemin ve büyük kıyafet sahnesi
- Dikey ekranda altta, yatay ekranda sahnenin yanında kalan sabit araç alanı
- Türkçe karakter destekli Nunito arayüz fontu ve yumuşak oda geçişleri
- Ayırma ekranında sürükle-bırak ve dokunma ile çalışan hibrit giriş
- Katlamada sürükleme hareketi ve erişilebilir dokunma alternatifi
- Ovalamada parmak izi, dolaşan bez/köpük ve kademeli leke solması; tamponlamada bastır-kaldır hareketi
- Katlamada kumaşın parça parça kapanması, önceki katların korunması ve son katın rafa yerleşmesi
- Ayırmada kıyafetin doğru sepete uçup küçülmesi; yanlış seçimde kısa geri tepme; kurutmada asma/düz serme hareketi
- Doğru/yanlış hamleler için prosedürel ses, panel animasyonu ve mobil haptik; can gidince kızarıp sallanan kalp sayacı ve "−1"
- Ödemeli teslimde kod tabanlı konfeti efekti (%20 altı teslim kutlanmaz, hata geri bildirimi verir)
- Yeni lekede ürünün lekeye inişini, hareketi ve lekenin solmasını gösteren kodla çizilmiş tarif canlandırması

## Ekranlar ve öğretici ipuçları

Her adım ilk HTML tasarımındaki kalıbı izler: küçük üst gösterge, büyük kıyafet sahnesi, kısa yönerge ve o işe ait araçlar. Ana eylem görünür kalır; ayrıntılı açıklamalar `?` ile açılır.

- Ana ekran kıyafetsiz bir çamaşırhane girişidir: sade oda çizimi ve tek belirgin “Oynamaya başla / Devam et / Fişi aç” eylemi bulunur
- Leke Kitabı, Dolap ve Çamaşır Odası ana ekranda üç küçük bağlantıdır; kilitli alanlar açılma şartını gösterir, bakım sırasında oda menüsü gizlenir
- Geri düğmesi siparişi kaybetmeden ana ekrana döner; “Devam et” aynı adıma götürür
- Leke bakımında ürün seçimi ve hareket ayrı gösterilir; hazırlıkta yalnız yapılacak işlem açılır
- `?` düğmesi doğru yöntemi ve nedenini açıklar. Yardım almak kaliteyi düşürmez
- Yalnız ilk sipariş doğru seçimi baştan vurgular; hiç temizlenmemiş bir leke ise önce tarifini canlandırır ve tarif şeridiyle yol gösterir. Bilinen lekelerde sıkışan oyuncu Leke Kitabı'na bakar ya da tarifi yeniden izler
- Sipariş iş yükü kademelidir: 1 → 3 → 5 parça; Keşif, Usta ve Uzman aşamalarında 1'den 3'e kadar lekeli parça, kumaş tuzakları ve yükün içeriğine göre değişen yıkama programı (ayrıntılar `docs/game-rules.md`)
- Öğrenme siparişlerinde makine hızlandırılmış çalışır: yük başına 15 sn, 45 sn ve 90 sn; dördüncü siparişten itibaren normal 3 dakika
- Hazırlıkta cep, kapama ve ters çevirme adımları nedenleriyle birlikte tek tek yapılır
- Leke çıkınca ve teslimde kısa sonuç görünür; tarif ve “neden işe yaradı?” açıklaması yardımda kalır
- Yanlış ürün ve yanlış kurutma ilk karşılaşmada bir kartla anlatılır; o sipariş yalnız uyarır, sonrakilerde can götürür. Aynı yanlış yıkama seçimine tekrar dokunmak ikinci kez ceza kesmez

İpucu metinleri oyuncuya doğrudan konuşan kısa cümlelerle `scripts/care_hints.gd` içindedir; tarif canlandırması `scripts/stain_demo.gd` dosyasındadır. Testler ilk siparişin ekran düğmeleriyle tamamlandığını, araçların ve tarif canlandırmasının beş farklı ekran boyutunda görünür kaldığını, can kurallarının yalnız bildirildikten sonra işlediğini doğrular.

[Yeni giriş ekranı](docs/previews/home-home.png) · [Alanlar açıldıktan sonra](docs/previews/home-home-unlocked.png)

Üretimde kullanılan hazır kıyafet renderları `assets/generated/` klasöründedir; görsel yön ve üretim notları `docs/visual-direction.md` dosyasında tutulur.

## Çalıştırma

Proje OpenGL 3 uyumluluk işleyicisiyle (`gl_compatibility`) çalışır; Metal/Vulkan desteği olmayan eski Mac'lerde de açılır.

Editörde açmak için:

```sh
tools/open_editor.sh
```

Bu betik şu komutu proje klasörüyle çalıştırır:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --editor --path /Users/mervebayrak/Documents/GitHub/LittleLaundry --rendering-driver opengl3 --rendering-method gl_compatibility
```

Oyunu editörsüz doğrudan başlatmak için:

```sh
tools/run_game.sh
```

Godot farklı bir konumdaysa `GODOT=/yol/Godot tools/open_editor.sh` şeklinde belirtin.

## Test

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tools/run_tests.gd
```

Gerçek render sürücüsüyle kayıt dosyasını değiştirmeden 390×844 ekran önizlemeleri almak için (`--lang=en` İngilizce ekranları verir):

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --script tools/capture_ui.gd -- --output=/tmp/little-laundry.png --size=390x844 --screen=home,formula,prepare,sort,program,waiting,dry,fold,delivery
/Applications/Godot.app/Contents/MacOS/Godot --path . --script tools/capture_ui.gd -- --output=/tmp/little-laundry.png --lang=en --screen=restock,exhausted,ad,store,purchase,settings
/Applications/Godot.app/Contents/MacOS/Godot --path . --script tools/capture_ui.gd -- --output=/tmp/little-laundry.png --screen=newstain,demo@3.9,book-new,rule-product,rule-dry,life-lost
```

`demo@<saniye>` tarif canlandırmasının o anını, `demo=ink:silk@6` belirli bir leke türünü gösterir. Galerideki bütün ekranları yeniden üretme komutu `docs/screen-gallery.md` belgesindedir.

İngilizce metinler `scripts/locale_en.gd` içindedir; anahtarlar Türkçe kaynak metnin kendisidir. Testler koddaki her `tr()` metninin İngilizce karşılığı olduğunu ve İngilizce ekranlarda Türkçe metin kalmadığını denetler.

## İşlem animasyonları

[Ovalama önizlemesi](docs/previews/rubbing.gif) · [Katlama ve rafa yerleştirme](docs/previews/folding.gif) · [Sepete düzenleme](docs/previews/sorting.gif)

[Yaşayan atölye ortam hareketi](docs/previews/home-ambient.gif), pencere bitkileri, lamba ışığı ve çalışan makine için kullanılan yavaş arka plan hareketinin önizlemesidir.

Animasyonlar mevcut kıyafet dokularından Godot içinde üretilir. `scripts/fold_cloth.gd` kıyafeti doku parçalarına ayırarak katlar; her katın şekli sonraki adımda korunur. `scripts/rub_surface.gd` parmak/fare hareketini gösterir ve her bırakışta tek işlem sayar. `scripts/care_motion.gd` aynı hareket sürerken tekrar işlem yapılmasını engeller. Oyun ilerlemesi hareket başında kaydedilir; ekran döndürülür veya uygulama arka plana alınırsa animasyon kayıtlı son duruma geçer.

Gerçek oyun animasyonunun karelerini ve macOS'ta GIF önizlemesini üretmek için:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --script tools/capture_motion.gd -- --motion=fold --output=/tmp/laundry-fold-frames
swift tools/make_motion_gif.swift /tmp/laundry-fold-frames /tmp/laundry-fold.gif
```

`--motion=rub`, `--motion=sort` ve `--motion=home` da desteklenir. Ana ekran gibi yavaş döngüler için GIF kare gecikmesi ayrıca verilebilir: `swift tools/make_motion_gif.swift /tmp/laundry-home-frames docs/previews/home-ambient.gif 0.16`. Önizleme araçları oyuncunun kaydını değiştirmez.

## Sonraki üretim adımları

- Mobil cihazda 3B ürünlerin malzeme ve performans ince ayarı
- Kumaşa özgü ek sesler ve dokunsal geri bildirimleri zenginleştirmek
- Çoklu sipariş kuyruğunu kurutma ve katlama istasyonu kapasitesine bağlamak
- Test modundaki mağaza, reklam ve bildirim sistemlerine gerçek eklentileri bağlamak (bkz. `docs/economy-and-liveops.md`)
- Mobil export profilleri

Onaylı on ürünün ilk oyun entegrasyonu tamamlandı: Dolap detayında döndürülebilir 3B modeller, ürün seçiminde/mağazada/tariflerde saydam ikonlar ve ayrı ürün kataloğu kullanılır. Yapı, yeniden üretim komutları ve gerçek oyun önizlemeleri: [3B ürün entegrasyonu](docs/3d-product-integration.md).

Çamaşırhane alanları v06: [Gerçek oyun ekranlarını incele](docs/newdesign/v06-visual-review.html) · [PDF eşlemesi ve kontroller](docs/newdesign/v06-laundry-workshop.md).

Güncel v07: [Başlangıç ekranı, yeni Blender renderları ve gerçek oynanış incelemesi](docs/newdesign/v07-visual-review.html) · [Kontroller ve varlık kaynakları](docs/newdesign/v07-laundry-workshop.md).
