# Little Laundry görsel yönü

## Tipografi

Arayüz ailesi Nunito Variable'dır. Yuvarlak terminalleri oyunun sakin ve dokunsal tonuna uyar; Latin Extended kapsamı Türkçe karakterleri destekler. Varsayılan metin 15 px, yardımcı metin 12–14 px, bölüm başlıkları 17–18 px ve ana ekran başlıkları 27 px kullanır. Tamamı büyük harf yalnız kısa adım, rozet ve düğme etiketlerinde kullanılır; uzun açıklamalar normal cümle düzeninde kalır.

Font dosyası `assets/fonts/Nunito-Variable.ttf`, lisansı `assets/fonts/OFL.txt` altında tutulur.

Değişken fontun varsayılan ağırlığı 200'dür (ExtraLight) ve suluboya zemin üzerinde soluk okunur. Arayüz bu yüzden `FontVariation` ile gövde metninde 600, vurgularda 800, başlıklarda 900 ağırlık kullanır.

Nunito'da ★, ♥, ✓ ve ok karakterleri yoktur; bu simgeler `scripts/ui_icon.gd` ile kodda çizilir. Ürün ikonları `cleaning_products_shelf.png` görselinden, sepet ikonları `laundry_baskets.png` görselinden `AtlasTexture` kırpımıyla alınır.

## Stil

- Sıcak, el boyaması hikâye kitabı görünümü
- Yumuşak guaj ve suluboya dokusu, hafif kâğıt grenleri
- Yuvarlatılmış, dost canlısı şekiller ve kolay okunan silüetler
- Krem, şeftali, bal rengi ahşap, adaçayı yeşili, pudra pembe ve soluk kot mavisi
- Görsellere metin gömülmez; etiketler Godot içinde çizilir

## Ana ekran ve devam hiyerarşisi

Ana ekran bir vitrin değil, aktif çamaşırhanenin sakin kontrol noktasıdır. Oyuncu uygulamayı açtığında önce ne yaptığı, ne kadar ilerlediği ve sıradaki tek anlamlı eylem görünür. Böylece beş dakikalık yıkama süresinden dönen oyuncu siparişi yeniden öğrenmek zorunda kalmaz.

1. Üst çubukta marka, can ve altın kalıcıdır.
2. Açılmış ana bölümler yatay gezinmede görünür; kilitli odalar gösterilmez.
3. Büyük illüstrasyon kartı mevcut aşamaya göre kıyafet, makine veya teslim sepetini kullanır. Başlık ve kısa açıklama bu görselin anlamını söyler.
4. Sipariş kartı aşama, kalite, genel ilerleme ve varsa kalan yıkama/can süresini tek bakışta özetler.
5. Tek yeşil ana eylem bağlama göre “İlk siparişe başla”, “Siparişe devam et” veya “Teslim fişini aç” olur.
6. Oda kısayolları ve sonraki açılma hedefi, ana eylemden sonra kaydırılabilir ikincil içerik olarak yer alır.

320–389 px genişlikte oda kartları tek sütuna, 390 px ve üzerinde iki sütuna geçer. Kısa telefonlarda kahraman görseli küçülür; sipariş özeti ile ana eylem ilk ekran yüksekliğinde kalır. Oynanış ekranlarında geri düğmesi ana ekrana döner, “Sipariş” sekmesi aynı iş akışına kaldığı yerden devam eder. Ekran geçişlerinde içerik kısa bir solma animasyonu kullanır; ilerleme ya da sayaçlar sıfırlanmaz.

## Üretilen assetler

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

1. Ürün seçimi için ayrı küçük şişe/kutu ikonları
2. Katlama yönleri için kumaş kıvrım animasyonları
3. Siparişler arası Çamaşır Odası geliştirme görselleri
