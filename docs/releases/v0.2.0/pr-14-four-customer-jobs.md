# #14 — Dört kayıtlı küçük müşteri işi

Issue: https://github.com/mervebyrk/LittleLaundry/issues/14
Branch: `issue/14-four-customer-jobs`; upstream yok.
Hedef inceleme: `release/v0.2.0`, taban `055aa9105330c27ec394a99b1d99a6b91b1f541e`.
Kod: `e322104`, ücret/dikiş düzeltmesi `0c90ff6`, yatay yerleşim `76aa065`.
Bu yeni kapsam henüz release'e alınmış değildir; önceki ilk-release sınırı
kendiliğinden genişletilmiş sayılmaz. Main/tag/yayın yoktur.

## Son davranış

Yıkama sırasında tek küçük müşteri işi girişi vardır. Çorap başlangıçtan,
paketleme bölüm 2’den, düğme bölüm 3’ten ve ütü bölüm 4’ten itibaren uygundur.
Açılmış bölüm geri kilitlenmez. Yeni ekipman/ürün satın alma şartı veya ayrı para yok.
Çorap üç eş, paketleme üç görsel etiket eşlemesi, düğme doğru düğme ve üç dikiş
noktası, ütü üç geniş kırışıklık bölgesiyle tamamlanır. Renk dışında şekil/desen,
kısa adlar ve büyük dokunma düğmeleri kullanılır; süre baskısı yoktur.

Kayıtlı seed/sayaç/karıştırılmış torba uygun her türü turda bir kez seçer ve tur
sınırında aynı türü tekrarlamaz. Tek uygun tür çıkmaz yaratmaz. Reddetme ücretsiz;
yeni teklif yalnız açık eylemle üretilir. Aç/kapat/kayıt yükleme teklifi değiştirmez.

Kullanıcı kararı: her malzemesiz tür tamamlanınca **5 altın**. Yeni üç tür v2 ücret
kataloğunda; v1 ücretleri ve kabul edilmiş işler korunur. Quote iş kimliğine ve
sürüme sabittir. Son adım ile altın aynı atomik kayıt snapshot’ına girer. Eski/çift
olay ikinci ödeme veya sonraki adıma geçiş üretemez. Yanlış seçenek ana kalite,
can, stok veya bölüm hedefi değiştirmez. Bu tutarlar nihai insan süre dengesi değildir.

Makine bitince iş ve yerleşimler saklanır; tek İşe dön ile ana kurutmaya dönülür.
Sonraki yıkamada aynı müşteri/adım devam eder; ana sipariş kimliği değişse de iş
silinmez. Ana ekranda çorap/küçük iş düğmesi yoktur. Makinesiz sıfır kaynak çıkışı
mevcut raf işi→altın→paket yoludur; bu yol sınırsız çorap girişiyle değiştirilmedi.

## Kayıt ve sınırlar

Mevcut save extensions kullanılır: `customer_small_job_v1`; çorap v1 kaydı ve
`customer_offers_v1` korunur. Bilinmeyen/bozuk iş geleceğe ait veri diye silinip
yeniden yazılmaz. Eski kataloğun tanımadığı yeni tür negatif sentinel ödülle
geçerli sayılamaz. Kayıt şeması/sürümü ve ana teslim sözleşmesi değişmedi.

Mevcut bütün bölüm hedefleri ana teslimdir. Bu iş yeni zorunlu yan iş hedefi
eklemez ve ana hedefin yan işle atlanmasına izin vermez. Desteklenmeyen zorunlu
job_type, katalog doğrulamasında hata olmaya devam eder; gelecekte böyle hedef
eklenirse garantili teklif yolu o katalog değişikliğiyle beraber uygulanmalıdır.

## Doğrulama

Son otomatik sonuçlar `docs/testing/four-customer-jobs/README.md` içinde kaydedilecek.
İlk kodda 26 model grubu; yeni model 19332/0. Son doğrulama düzeltmesiyle hedef
model 19333/0. Native ilk koşu silinmiş test sahnesi callback’inde durdu; sonraki
koşu yatayda İşe dön taşmasını yakaladı. Başarısız koşular final başarı değildir.
Test sürücüleri düzeltildi, yatay görsel/seçimler yan yana alındı; güncel tüm
matrisin sonucu tamamlandıktan sonra eklenecek. Otomatik masaüstü InputEvent
kontrolü insan/fiziksel telefon testi değildir.

## Kullanıcı incelemesi

`tools/preview_four_customer_jobs.gd` ayrı `/tmp/little-laundry-four-jobs-review/progress.json`
QA kaydı kullanır; normal oyuncu kaydı ve ayarlar korunur. Test fikstüründe ilk üç
bölüm erişimi açıkça verilmiştir; bunlar gerçek oynanarak kazanılmış hedefler değildir.
F8 makineyi bitirir, F9 sonraki test yıkamasını başlatır. Reddet→Yeni teklif ile
diğer türler denenir. Bu tuşlar üretim oyununa eklenmez.

## Kapanış ve bağımlılık

#8/#6/#2 mevcut tabanda; ayrı açık PR bağımlılığı yok. #15’ten bu test ücretleri
kullanıcı tarafından seçildi; nihai net/dakika araştırması #7/#15’te kalır.
Kullanıcı görünüm/etkileşim incelemesi bitene kadar issue/PR açık tutulur.
Diğer atanmış işlerin gerçek dış kabul eksikleri: [denetim tablosu](assigned-acceptance-audit.md).
