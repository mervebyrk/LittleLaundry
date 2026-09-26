# Little Laundry ekonomi, bekleme ve gelir sistemi

Bu belge, rahatlatıcı ana döngüyü korurken ilerleme ve gelir sistemlerinin oyuncuya karşı dürüst kalması için uygulanmış kuralları ve üretim sınırlarını tanımlar.

## Tasarım ilkeleri

- Oyun yanlış dokunuşu canla cezalandırmaz. Hatalar sipariş kalitesini düşürür; yalnızca kalite kontrolünden geçmeyen teslimat bir can götürür.
- Bekleme süresi tek başına baskı aracı değildir. Makine çalışırken yan leke işleri, dolap ve atlas kullanılabilir.
- Ödül, fiyat ve süre işlemden önce görünür. Sahte indirim, geri sayımlı baskı, zorunlu reklam ve yanlışlıkla satın alma alanı yoktur.
- Satın alınan sanal para zaman aşımına uğramaz. Gerçek para karşılığı yalnızca platform mağazasının yerelleştirilmiş fiyatı gösterilir.
- Reklam ödülü yalnızca reklam sağlayıcısının tamamlanma callback'i sonrasında verilir; UI doğrudan ödül veremez.
- Can tükenmesi kalıcı kilit değildir: her 30 dakikada bir ücretsiz can yenilenir.

## Uygulanan oyun döngüsü

1. Oyuncu lekeyi çıkarır, giysileri ayırır ve kalite puanını korur.
2. Her yük gerçek zaman damgasıyla beş dakika yıkanır. Uygulama kapanıp açılsa da kalan süre kayıtlı bitiş zamanından hesaplanır. İlk üç öğrenme siparişinde makine hızlandırılmış çalışır (bkz. Kademeli öğretim).
3. Bir makine üç yükü sırayla yaklaşık 15 dakikada, iki makine yaklaşık 10 dakikada, üç makine yaklaşık 5 dakikada tamamlayabilir.
4. Makine çalışırken başlangıçta iki hızlı leke işi alınabilir. Her ek askı veya katlama rafı, sipariş sırasında bekletilebilen yan işi bir artırır. Her iş iki ürün dozu tüketir ve tamamlanınca 12 altın verir.
5. Teslimat kalitesi 60'ın altındaysa sipariş reddedilir, ödeme yapılmaz ve bir can gider. 60 ve üzeri siparişler kaliteyle orantılı ödeme alır; kusursuz sipariş 70 altın verir.
6. Altınla ürün paketi ve kalıcı istasyon kapasitesi alınır. Acil doz, oyuncunun hem gerekli ürünü hem de satın alma gücü kalmadığında sipariş başına bir kez yumuşak kilidi önler.

## Başlangıç dengesi

| Sistem | Başlangıç | Üst sınır | Bedel / sonuç |
|---|---:|---:|---|
| Can | 5 | 5 | Kötü teslimatta -1, 30 dakikada +1 |
| Makine | 1 | 3 | 300, ardından 900 altın |
| Askı alanı | 2 | 6 | 120 / 220 / 360 / 520 altın |
| Katlama rafı | 1 | 4 | 180 / 360 / 700 altın |
| Hızlı bakım | Sipariş başına 2 | Sipariş başına 9 | Her askı/raf +1 kapasite; iş başına +12 altın, 2 doz tüketir |
| Ana sipariş | kaliteye bağlı | 70 altın | 60 altı reddedilir |

Makine yükseltmesi gerçek süre avantajı sağlar. Askı ve katlama yükseltmeleri yan müşteri işi kapasitesini hemen büyütür. Tam eşzamanlı sipariş yönetimi için sonraki teknik adım, siparişleri ayrı kimliklerle `leke → yıkama → kurutma → katlama` istasyonları arasında taşıyan kuyruktur.

## Gerçek para ürünleri

Kod yalnızca ürün kimliği ve verilecek içeriği tanır; fiyatı Apple/Google mağazasından almalıdır.

- `gold_250`: 250 altın
- `gold_700`: 700 altın
- `lives_full`: canları beşe tamamlar
- `starter_bundle`: 300 altın ve beş can

İstemci, imzasız veya yinelenen işlem kimliğine içerik vermez. Üretimde sunucu tarafı makbuz doğrulaması, restore-purchases akışı, ülkeye göre vergi/fiyat ve iade geri alma süreci eklenmelidir.

## Reklam yerleşimleri

Her siparişte aynı destek hakkını paylaşan iki isteğe bağlı ödül seçeneği vardır:

- Gerekli ürünün stoğu sıfırken `+1 doz`
- Eksik can varken `+1 can`

Oyuncu bu iki seçenekten yalnızca birini bir kez kullanabilir. Yeni sipariş destek hakkını yeniler; ayrıca reklamlar arasında on dakikalık bekleme korunur. Uygun olmayan durumda reklam isteği sağlayıcıya gönderilmez. Geliştirmede test reklam birimleri kullanılmalı; reklam yüklenmez veya yarıda kapanırsa ödül verilmemelidir. Geçiş reklamı ve zorunlu reklam ana döngüye eklenmemelidir.

## Kademeli öğretim

- İlk sipariş: tek giysi ve tek beyaz yük; yalnız üç ürün seçeneği, doğru adımı söyleyen bağlamsal rehber ve sade adım göstergesi.
- Bir sipariş sonrası: üç giysi ve beyaz/renkli iki yük; Temizlik Dolabı ve siparişe kadar karşılaşılan ürünler açılır.
- İki sipariş sonrası: tam beş giysi ve üç renk yükü; Çamaşır Odası, kapasite yükseltmeleri ve makine çalışırken hızlı bakım işleri açıklanır.
- Üç sipariş sonrası: isteğe bağlı mağaza/reklam teklifleri ve tam ürün kataloğu gösterilir.
- Öğrenme hızlandırması: yıkama yük başına ilk siparişte 15 sn, ikincide 45 sn, üçüncüde 90 sn sürer ve ekranda “normalde 5 dk” etiketi görünür. Oyuncu gerçek geri sayımı görür ama beklemekten sıkılmaz; dördüncü siparişten itibaren tam beş dakikalık yıkama başlar.
- Atlas erken aşamada yalnız öğrenilmiş formülleri ve tek bir sonraki gizemi gösterir; bütün leke kataloğunu başlangıçta açmaz.

Arayüzde başlık, açıklama ve düğmeler için Türkçe karakter destekli Nunito değişken fontu kullanılır. Oda sekmeleri kısa bir solma geçişiyle değişir; açılmamış odaların sekmeleri gösterilmez.

## Üretim kontrol listesi

- Apple StoreKit ve Google Play Billing adaptörlerini ekle; fiyat metnini mağazadan getir.
- İşlemleri güvenilir sunucuda doğrula ve işlem kimliği idempotency kaydını cihaz dışına taşı.
- Ödüllü reklam SDK'sını test kimlikleriyle bağla; ödülü yalnız tamamlanma callback'inden geçir.
- Çoklu sipariş/istasyon kuyruğunu tamamlayarak askı ve katlama kapasitesine gerçek operasyonel değer ver.
- Ekonomi telemetrisinde yalnız toplu ve gerekli olayları ölç: sipariş kalitesi, kazanılan/harcanan altın, stok tıkanması, yükseltmeye ulaşma süresi ve reklamın isteğe bağlı başlatılması.
- İlk makineye ulaşma, ürün stoksuzluğu ve can tükenmesi oranlarını test et; zorluk ayarını harcama baskısıyla değil anlaşılabilir geri bildirimle düzelt.
- Çocuk kategorisi hedefleniyorsa reklam/IAP alanlarını ebeveyn kapısının arkasına al ve kullanılan SDK'ların yaş uygunluğunu ayrıca doğrula.
