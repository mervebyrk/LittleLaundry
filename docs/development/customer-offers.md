# Müşteri teklifi — #8 ilk oynanabilir dilim

Branch: `issue/8-customer-offers`. Bu çalışma release'e entegre edilmedi.

Makine çalışırken tek çorap işi teklifi gösterilir. Müşteri ve 5 altın ücret
kabulden önce görünür. İşi al / Reddet seçenekleri vardır. Ekranı kapatmak,
uygulamayı yeniden açmak veya ana sipariş değiştirmek mevcut teklifi yenilemez.
Reddedilen veya bitirilen teklif ancak Yeni teklif düğmesiyle değiştirilir.

`customer_offers_v1` kayıt uzantısı teklif kimliğini, müşteriyi, dondurulmuş
ücreti/denge sürümünü, deterministik teklif sırasını ve kabul edilen iş kimliğini
saklar. Kabul ile gerçek çorap işi tek save_requested sinyalinde kaydedilir.
Askıda / tamamlandı durumu ayrıca tutulmaz; gerçek iş ve makineden türetilir.
Makine biterse yarım iş sonraki yıkamada devam eder. Bitmiş işe ikinci ödeme yoktur.
Eski aktif çorap işi adımları ve ücreti değiştirilmeden teklif yapısına bağlanır.
Bilinmeyen sürüm veya gelecekteki iş türü sessizce sıfırlanmaz.

Teklif sıralayıcı dört türü destekleyen bir temel içerir; oyunda yalnız çorap
etkindir. Dört türün model testinden geçmesi paketleme/düğme/ütünün yapıldığı
anlamına gelmez. Ana sipariş hedefi, can, stok ve kalite bu işten etkilenmez.
Ücretli bakım, ana sipariş stok rezervi/çoklu iş kotası ve ödülsüz pratik bu
dilimde yoktur; #8 açık kalır. Diğer türler #14 ve denge incelemesi #15'e bağlıdır.

## Birlikte oynama

`tools/preview_customer_offers.gd` ayrı `/tmp/little-laundry-customer-offers-review`
kaydını kullanır; oyuncunun kaydına dokunmaz. Başlangıç sepeti önceden ayrılmış
bir test fikstürüdür; kazanılmış ana sipariş ilerlemesi değildir. Beyazlar ve
Normal ile makineyi başlat; çorap teklifinde reddet, kapat/aç, yeni teklif al,
kabul et ve eşleştir. F8 (gerekirse fn+F8) test makinesini gerçek runtime tick
üzerinden bitirir. Yarım işin askıya alındığını kontrol et. `--next-wash` ile
önizlemeyi yeniden açmak aynı yan işi koruyarak yeni test sepeti hazırlar.

Testler otomatik gerçek InputEvent akışlarıdır; manuel veya fiziksel cihaz testi
olarak sunulmaz. Kullanıcı incelemesi beklenir; onay olmadan release'e merge yoktur.
