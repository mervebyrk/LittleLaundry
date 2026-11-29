# Kayıt v9 ve eski hakların göçü — #6

## Tek işlem ve dosya sınırı

Son katlama, ödeme, sayılan sipariş kimliği ve bölüm hedefini aynı GameState işleminde
hazırlar; sinyaller bundan sonra yayınlanır. `save_to_disk` bunları tek snapshot olarak
saklar. Diskte yarım ödeme/tam hedef gibi iki ayrı kayıt yoktur. Ödenmiş kimlik yeniden
katlama callback'iyle bile ikinci kez ödeme yapamaz. Reklam/IAP işlem kimlikleri ayrı
kalır; para işlemi bölüm hedefini tetiklemez.

Dosya biçimi `format: 1`, ham JSON payload ve SHA-256 içerir. Sağlama toplamı daha
sonraki dosya bozulmasını denetler. Payload'ın sürümü 9'dur; bölüm kataloğu sürümü
`chapters.version` içindedir. Açık/tamamlanmış bölüm ID'leri kayıtlı hedef kanıtlarından
türetilir; çelişebilen ikinci bir ilerleme sayacı yazılmaz.

Yazım sırası: aynı dizinde `.tmp` yaz → flush/okuma doğrulaması → önceki geçerli
snapshot'ı ayrı `.bak.tmp` üzerinden `.bak` yap → ana dosyayı atomik rename ile değiştir.
Bozuk ana dosya sağlam yedeği ezmez. Tam sıfırlamada yedek de yeni başlangıç snapshot'ı
olur; eski haklar sonradan geri gelemez. Başarısız yazım mevcut dosyaları korur ve UI
uyarısı gösterir; yeni bellek ilerlemesi ancak başarılı yazımda kalıcıdır.

Yükleme önce ana dosyayı, bozuksa yedeği doğrular. Gelecek kayıt/katalog/envelope sürümü
varsa eski yedeğe sessiz dönülmez ve otomatik kayıt engellenir. İki dosya da okunamıyorsa
başlangıç verisi bunların üzerine yazılmaz. Kullanıcı dosyaları korunur; açık geliştirici
sıfırlaması bunun bilinçli istisnasıdır. Fiziksel güç kesintisi/donanım arızası testi
iddia edilmez; test edilen sınır uygulama/dosya işlemi kesintileridir.

## v1–v8 göçü

Eski düz JSON desteklenir. v7 ve eski üreticiyi kullanan v8 kayıtlarının erişimleri
`permanent_unlocks` içinde, hedef kanıtlarından ayrı tutulur. Önceki sipariş basamağı,
görülen/temizlenen tarifler, aktif sepet ve bakım kartları bilinen tarihsel erişimi
korur. Üç teslim sonrası açılan on ürün ve ikinci teslim sonrası açık kıyafet havuzu
yeniden kilitlenmez. Altın, tüketilmiş/edinilmiş stok, ekipman, işlem geçmişi, kiraların
bitiş anları ve aktif sepet korunur. Dolu raf sınırını aşan mevcut stok atılmaz; yeni
alım mevcut kapasite kurallarına uyar.

Eski `cleaned_variants` teslimi veya hassas program gibi özel adımları ispatlamaz;
bunlardan yeni bölüm başarısı uydurulmaz. Kayıtlı teslim ekranı ve eşleşen sepet varsa
yalnız kanıtlanan içerik teslimi sayılır; program/kurutma/ayırma başarısı çıkarılmaz.
v8'in gerçek hedef snapshot'ı varsa korunur.
Eski oyuncu varsayılan olarak mevcut haklarıyla serbest iş yapabilir; isterse bölüm
hedeflerini takip eder. Tercih yalnız sonraki siparişleri etkiler. Yeni oyuncu bu
istisnayı kullanamaz. Göç istisnası ve seçim ana ekranda TR/EN görünür.

Tarihsel, gerçekten uygulanmış bir altınla level satın alma alanı mevcut şemalarda
yoktur. Bilinmeyen taslak/ek alanlar `extensions` altında kayıpsız tutulur; tahmini
altın harcaması veya iadesi üretilmez. Gelecekte gerçek bir eski şema bulunursa adı ve
anlamı doğrulanarak ayrıca dönüştürülür.

## Kimlik ve bozuk veri politikası

Aktif ana siparişin UUID'si, hedef/bölüm kimliği, seed, sepet ve bakım kanıtları korunur.
UUID içermeyen eski sipariş için içerik/seed/sipariş sayısından deterministik kimlik
üretilir. Eski teslim ekranı kimliği ödenmiş sayılır. Yan işin tarif kimliği yeni kayıtta
katalog sırasından bağımsızdır; eski makine kaydında olmayan slot ilk makineye eşlenir.

Önce şema doğrulanır; başarısız veri canlı GameState'i kısmen değiştirmez. v9'da stok,
ödül geçmişi, sepet, kuyruk ve hedef alt şemalarının eksikliği varsayılanla doldurulmaz.
Aktif içerik ID'si artık yoksa dosya reddedilir/korunur; sepet sessizce değiştirilmez.
Kaldırılmış pasif stok/ekipman/erişim/hedef kayıtları `extensions` arşivinde tutulur;
bilinmeyen içerik oyuna yeni hak veya ödül vermez.

Yerel ödül/teslim kimlikleri keyfî bir sayıda kesilmez: replay koruması ödül geçmişiyle
birlikte kalıcıdır. Liste yüklemede doğrulanıp tekilleştirilir; 10.000 kimliklik fixture
kayıpsız test edildi. Sunucu mutabakatı olmadan eski satın alma ID'sini atmak güvenli
sayılmaz; gerçek ödeme adaptörü ve mutabakat #13'ün kapsamıdır.

## Doğrulama

- `tools/test_save_migration.gd`: atomik yazım, checksum, kesik/bozuk kayıt, yedek,
  başarısız yazım, future version, tam sıfırlama, v7 aşamaları/v8 yeni oyuncu, eski
  haklar, arşiv, yan iş, uzun kimlik geçmişi, bütün bakım mikro adımları ve teslim sınırı.
- `tools/test_chapter_ui_playthrough.gd`: görünür macOS Godot penceresinde gerçek fare
  girdileri; yıkama ve teslim sırasında yeni sahneye diskten devam, eski haklar ve
  hedef/serbest iş tercihi, korunan dosya uyarısı. Preview modu kullanıcı kaydını kullanmaz.
- Mevcut 37 regresyon grubu ve bölüm/üretim/teslim testleri.
