# Little Laundry ekonomi, bekleme ve gelir sistemi

Bu belge, rahatlatıcı ana döngüyü korurken ilerleme ve gelir sistemlerinin oyuncuya karşı dürüst kalması için uygulanmış kuralları ve üretim sınırlarını tanımlar.

## Tasarım ilkeleri

- Oyun sıradan yanlış dokunuşu canla cezalandırmaz; yanlış hareket, sepet ve katlama yalnız ilgili parçanın yüzdesini ve ücretini düşürür. Can kıyafeti bozan hatalarda (lekeye yanlış ürün, yanlış yerde kurutmak, ipek/yünde alkol ya da limon, hassas yükü Normal programda yıkamak, sıcak suyla lekeyi sabitlemek), Hisset'te yanlış kumaş seçiminde ve %20'nin altındaki teslimde gider. Bir siparişte en fazla 2 can gider, böylece tek bir kötü sipariş canları bitirmez.
- Can kuralı sürpriz olmaz: yanlış ürün ve yanlış kurutma kuralları oyuncuya ilk karşılaştığı adımda bir kartla anlatılır ve o sipariş yalnız uyarır. Aynı yanlış yıkama seçimine tekrar dokunmak ikinci kez ceza kesmez.
- Can kaybı oranı artırıldığı için can tükenmesi ve can satın alma oranı birlikte izlenir; zorluk yükselirse önce kural kartları ve ipuçları iyileştirilir, can fiyatı ya da yenilenme süresi baskı aracı olarak kullanılmaz.
- Bekleme süresi tek başına baskı aracı değildir. Makine çalışırken yan leke işleri, dolap ve Leke Kitabı kullanılabilir.
- Ödül, fiyat ve süre işlemden önce görünür. Sahte indirim, geri sayımlı baskı, zorunlu reklam ve yanlışlıkla satın alma alanı yoktur.
- Satın alınan sanal para zaman aşımına uğramaz. Gerçek para karşılığı yalnızca platform mağazasının yerelleştirilmiş fiyatı gösterilir.
- Reklam ödülü yalnızca reklam sağlayıcısının tamamlanma callback'i sonrasında verilir; UI doğrudan ödül veremez.
- Can tükenmesi kalıcı kilit değildir: her 30 dakikada bir ücretsiz can yenilenir.

## Karar bekleyen fikir: su damlası

Ana tasarım referansındaki altın sayacının yanındaki su damlası, ileride diğer oyunlardaki elmas benzeri ikinci bir para birimi için değerlendirilecek. Bu turda yalnız fikir olarak kaydedilmiştir; oyuna, kayda, mağazaya veya dengeye eklenmemiştir.

Konuşulmadan kararlaştırılmayacak noktalar: para biriminin adı, satın alınıp alınmayacağı, ücretsiz kazanma yolları, hangi hızlandırmalarda kullanılacağı, fiyatlar, çocuk kategorisi/ebeveyn kapısı etkisi ve altının rolünü zayıflatmama sınırı. Su, temel bakım işlemini veya beklemeyi zorunlu ödeme duvarına çevirmemelidir.

## Uygulanan oyun döngüsü

1. Oyuncu lekeyi çıkarır, giysileri ayırır ve kalite puanını korur.
2. Her yük gerçek zaman damgasıyla üç dakika yıkanır. Uygulama kapanıp açılsa da kalan süre kayıtlı bitiş zamanından hesaplanır. İlk üç öğrenme siparişinde makine hızlandırılmış çalışır (bkz. Kademeli öğretim).
3. Çamaşırhanede 3 makine vardır: Makine 1 oyuncunundur, Makine 2 ve 3 her biri ayrı ayrı 40 altına 30 dakikalığına kiralanır. Üç yük tek makinede yaklaşık 9, iki makinede yaklaşık 6, üç makinede yaklaşık 3 dakikada biter. Her kiralama süre bitince yeniden alınır, sürerken +30 dakika uzatılır (makine başına kalan süre en fazla 60 dakika). Süre biterken makinedeki yük yine tamamlanır.
4. Makine çalışırken başlangıçta iki hızlı leke işi alınabilir. Her ek askı veya katlama rafı, sipariş sırasında bekletilebilen yan işi bir artırır. Her iş iki ürün dozu tüketir ve tamamlanınca 12 altın verir.
5. Teslimat her zaman kabul edilir. Lekeli parça 30, temiz parça 10 altındır; her parça yüzdesi kadar öder, tam temizlenen parça tam ücret alır. Siparişin ortalama temizliği %20'nin altındaysa ödeme yapılmaz. 5 parçalık, 1 lekeli kusursuz sipariş 70; 6 parçalık, 2 lekeli kusursuz sipariş 100 altın getirir.
6. Altınla ürün paketi, kalıcı askı/raf kapasitesi ve süreli kiralık makineler alınır. Gerekli ürün bittiğinde günde 3 kez reklamla 1 doz alınabilir; reklam sağlayıcısı yoksa aynı hak ücretsiz yardım olarak verilir. Haklar ertesi gün yenilendiği için stok bitmesi kalıcı kilit oluşturmaz.

## Başlangıç dengesi

| Sistem | Başlangıç | Üst sınır | Bedel / sonuç |
|---|---:|---:|---|
| Can | 5 | 5 | Kıyafet hasarında (yanlış ürün ve yanlış kurutma dahil, bildirildikten sonra), yanlış kumaş seçiminde ya da %20 altı teslimde -1 (siparişte en fazla 2), 30 dakikada +1 |
| Makine | 1 sabit | 3 (2 kiralık) | Her kiralık makine 30 dk için 40 altın; ayrı ayrı tekrar kiralanır, en fazla 60 dk kalana kadar uzatılır |
| Askı alanı | 2 | 6 | 120 / 220 / 360 / 520 altın |
| Katlama rafı | 1 | 4 | 180 / 360 / 700 altın |
| Hızlı bakım | Sipariş başına 2 | Sipariş başına 9 | Her askı/raf +1 kapasite; iş başına +12 altın, 2 doz tüketir |
| Sipariş ödemesi | parça yüzdesine bağlı | lekeli parça 30, temiz parça 10 | Ortalama %20 altında 0 |

Kiralık makineler gerçek süre avantajı sağlar ve süreli oldukları için altının tekrar tekrar harcandığı ana noktadır. İkinci makine 30 dakikada yaklaşık bir sipariş fazladan bitirir, yani kira kendini öder ama zorunlu değildir; üçüncü makine kazancı daha azdır ve acele eden oyuncu içindir. Askı ve katlama yükseltmeleri yan müşteri işi kapasitesini hemen büyütür. Tam eşzamanlı sipariş yönetimi için sonraki teknik adım, siparişleri ayrı kimliklerle `leke → yıkama → kurutma → katlama` istasyonları arasında taşıyan kuyruktur.

## Gerçek para ürünleri (Mağaza)

Kod yalnızca ürün kimliği ve verilecek içeriği tanır; üretimde fiyat Apple/Google mağazasından gelmelidir. Hepsi tüketilebilir (consumable) üründür.

- `gold_250`: 250 altın
- `gold_700`: 700 altın
- `lives_full`: canları beşe tamamlar (canlar doluyken satılmaz)
- `starter_bundle`: 300 altın ve beş can
- `shelf_<ürün>`: o temizlik ürününün rafını doldurur; on ürünün her biri ayrı mağaza ürünüdür (`shelf_lemon`, `shelf_salt`, `shelf_vinegar`, `shelf_baking_soda`, `shelf_talc`, `shelf_liquid_soap`, `shelf_alcohol`, `shelf_gall_soap`, `shelf_glycerin`, `shelf_oxygen_bleach`). Raf doluyken satılmaz.

Mağaza üç siparişten sonra ana ekranda açılır. Oyuncu günlük reklam haklarını erken bitirirse "Mağazaya git" düğmesi mağazayı o andan itibaren kalıcı olarak açar ve eksik ürünü en üstte gösterir.

İstemci, imzasız veya yinelenen işlem kimliğine içerik vermez. Üretimde sunucu tarafı makbuz doğrulaması, ülkeye göre vergi/fiyat ve iade geri alma süreci eklenmelidir.

## Reklam yerleşimleri

- **Ürün bitince `+1 doz`:** Gerekli ürünün stoğu sıfırken reklam izleyen oyuncu o üründen 1 doz alır. Bu hak yerel takvim gününde 3 kez kullanılabilir (`PRODUCT_AD_DAILY_LIMIT`) ve gece yarısı yenilenir. Haklar bitince oyuncu mağazaya yönlendirilir; altınla Dolap'tan paket alma seçeneği her zaman görünür kalır, bu yüzden kalıcı kilit oluşmaz.
- **Eksik can varken `+1 can`:** Sipariş başına bir kez; reklamlar arasında on dakikalık bekleme korunur. Ürün reklamlarıyla ayrı sayılır.

Kalan hak sayısı oyuncuya gösterilmez; hak bitince reklam düğmesinin yerini "Mağazaya git" alır. Reklam sağlayıcısı yoksa ürün reklamının yerine "Ücretsiz yardım · 1 doz" gösterilir; aynı günlük 3 hakkı kullanır. Reklam yüklenmez veya yarıda kapanırsa ödül verilmez. Geçiş reklamı ve zorunlu reklam ana döngüye eklenmemelidir.

## Bildirimler

Oyuncu oyundan çıkarken (uygulama arka plana geçtiğinde veya pencere kapandığında) iki yerel hatırlatma planlanır, oyuna dönünce iptal edilir:

- Yıkama: tüm yükler başladıysa son makine bitince "Çamaşırlar hazır", başlamayan yük varsa yük alabilecek ilk makine boşalınca "Makine boşaldı" (süresi biten kiralık makine sayılmaz)
- Canlar: eksik can varsa beş can dolduğunda "Canların doldu"

Oyuncu Ayarlar'da yalnız bildirim almak isteyip istemediğini seçer.

## Test (mock) modu ve gerçek eklentiler

Mağaza, ödüllü reklam ve bildirimler şimdilik test modunda çalışır; editörde uçtan uca denenebilir:

- **Mağaza:** Ürüne dokununca "Test satın alma" penceresi açılır; onaylanınca doğrulanmış satın alma yolu (`fulfill_verified_purchase`) sahte bir işlem kimliğiyle çağrılır. Fiyatlar `monetization_service.gd` içindeki örnek fiyatlardır.
- **Reklam:** 3 saniyelik "Test reklamı" oynar. Sonuna kadar beklenirse ödül verilir, erken kapatılırsa verilmez. Dev alanındaki "Reklamları atla" bu beklemeyi kaldırır.
- **Bildirim:** Planlanan hatırlatmalar `user://mock_notifications.json` dosyasında tutulur. Oyuncuya gösterilmez; oyuna dönüldüğünde zamanı gelenler dev alanındaki "Bildirimler (test)" listesine düşer. Konsola `[Mock notification]` satırı yazılır.

Gerçek sağlayıcılar bağlanırken yalnız `complete_mock_*` çağrılarının yerine platform geri çağrıları gelir; oyun kuralları değişmez. API'ler eklenti kaynaklarından doğrulanmıştır:

| Sistem | Eklenti | Kullanılacak çağrılar |
|---|---|---|
| Android satın alma | `godot-sdk-integrations/godot-google-play-billing` (Godot 4.2+, Gradle build gerekir), singleton `GodotGooglePlayBilling` | `startConnection`, `queryProductDetails(ids, "inapp")`, `purchase(id)`, `consumePurchase(token)`; fiyat `one_time_purchase_offer_details_list[0].formatted_price` |
| iOS satın alma | `godotengine/godot-ios-plugins` InAppStore, singleton `InAppStore` | `request_product_info({"product_ids": ...})`, `purchase({"product_id": ...})`, `pop_pending_event()`, `finish_transaction(id)`; fiyat `localized_prices` |
| Ödüllü reklam | `godot-sdk-integrations/godot-admob` (`Admob` düğümü) | `load_rewarded_ad()`, `show_rewarded_ad()`, ödül `rewarded_ad_user_earned_reward` sinyalinden sonra |
| Yerel bildirim | `godot-sdk-integrations/godot-notification-scheduler`, singleton `NotificationSchedulerPlugin` | Android'de önce kanal oluştur, sonra `schedule({notification_id, channel_id, title, content, delay})`, dönüşte `cancel(id)`; Android 13+ için `request_post_notifications_permission()` |

## Kademeli öğretim

- İlk sipariş: tek giysi ve tek beyaz yük; yalnız üç ürün seçeneği, doğru adımı söyleyen bağlamsal rehber ve sade adım göstergesi. Leke tarifi önce kısa bir canlandırmayla gösterilir; yanlış ürün ve yanlış kurutma kuralları "Canını koru" kartıyla anlatılır ve bu sipariş yalnız uyarır.
- Bir sipariş sonrası: üç giysi ve beyaz/renkli iki yük; Temizlik Dolabı ve siparişe kadar karşılaşılan ürünler açılır.
- İki sipariş sonrası: tam beş giysi ve üç renk yükü; Çamaşır Odası, kapasite yükseltmeleri ve makine çalışırken hızlı bakım işleri açıklanır.
- Üç sipariş sonrası: isteğe bağlı mağaza/reklam teklifleri ve tam ürün kataloğu gösterilir.
- Öğrenme hızlandırması: yıkama yük başına ilk siparişte 15 sn, ikincide 45 sn, üçüncüde 90 sn sürer ve ekranda “normalde 3 dk” etiketi görünür. Oyuncu gerçek geri sayımı görür ama beklemekten sıkılmaz; dördüncü siparişten itibaren tam üç dakikalık yıkama başlar.
- Her yeni leke türü ilk geldiğinde tarifini canlandırır ve temizlenene kadar ekranda ikonlu bir tarif şeridi bırakır; bilinen lekelerde oyuncu hafızasına, kademeli ipuçlarına ve Leke Kitabı'na güvenir. Kitaba bakmak ve tarifi yeniden izlemek ücretsizdir, ücreti düşürmez.
- Leke Kitabı yalnız karşılaşılan lekelerin sayfalarını açar; diğerleri kapalı sayfa olarak durur. Öğretimden sonraki zorluk kademeleri `docs/game-rules.md` belgesindedir.

Arayüzde başlık, açıklama ve düğmeler için Türkçe karakter destekli Nunito değişken fontu kullanılır. Oda sekmeleri kısa bir solma geçişiyle değişir; açılmamış odaların sekmeleri gösterilmez.

## Üretim kontrol listesi

- Apple StoreKit ve Google Play Billing adaptörlerini ekle; fiyat metnini mağazadan getir. App Store Connect ve Play Console'da 14 tüketilebilir ürünü aynı kimliklerle tanımla.
- İşlemleri güvenilir sunucuda doğrula ve işlem kimliği idempotency kaydını cihaz dışına taşı.
- Ödüllü reklam SDK'sını test kimlikleriyle bağla; ödülü yalnız tamamlanma callback'inden geçir.
- Çoklu sipariş/istasyon kuyruğunu tamamlayarak askı ve katlama kapasitesine gerçek operasyonel değer ver.
- Ekonomi telemetrisinde yalnız toplu ve gerekli olayları ölç: sipariş kalitesi, kazanılan/harcanan altın, stok tıkanması, yükseltmeye ulaşma süresi ve reklamın isteğe bağlı başlatılması.
- İlk makine kiralamasına ulaşma ve kiralamayı tekrarlama oranı, ürün stoksuzluğu ve can tükenmesi oranlarını test et; zorluk ayarını harcama baskısıyla değil anlaşılabilir geri bildirimle düzelt.
- Çocuk kategorisi hedefleniyorsa reklam/IAP alanlarını ebeveyn kapısının arkasına al ve kullanılan SDK'ların yaş uygunluğunu ayrıca doğrula.
