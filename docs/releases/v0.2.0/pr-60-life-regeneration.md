# #60 — Otuz dakikada tek can ve ana ekrandan devam

Issue: https://github.com/mervebyrk/LittleLaundry/issues/60
Branch `issue/60-life-regeneration`, upstream yok.
Uygulama/test kaynağı `050a9e3`.
Taban/hedef: `release/v0.2.0@dafd0df`. Ayrı açık PR ve kullanıcı testi bekler;
release'e alınmadı. Main/tag/yayın yoktur.

## Davranış

Mevcut can motoru her1800 saniyede1 can yeniliyordu.30-dakika aralığı ve5 üst
sınırı korundu;0→5 toplam9000 saniye/150 dakika. Geçerli zaman damgası her açışta
sıfırlanmaz. Geçmişteki süreler toplu hesaplanır. Eski/test veya saat geri kayması
nedeniyle bir sonraki canı30 dakikadan ileriye atan tarih en fazla bir aralığa
normalleştirilir; geçmiş süreyi bekleyen kayıt yeniden30 dakika bekletilmez.

Üst kalp göstergesinde can sayısı ve küçük `+1 · 29:59` bulunur; sayaç gerçek
saat tikinde güncellenir,5 canda gizlenir. Erişilebilir adı sıradaki canı söyler.
Sonuç altındaki uzun “Ücretsiz can: …” satırı yerine kısa yenilenme durumu vardır.

Tamamlanmış siparişten0 canla ana ekrana dönüldüğünde “Canın yenileniyor” ve
“Can bekleniyor” görülür. Bir can geldiği anda düğme açılır; beş canı beklemez.
“Kaldığın yerden devam et”, can bekleme nedeniyle bırakılmış ve duyurusu görülmüş
sonuç fişini tekrar açmadan yeni sepete gider. Geç eski olay yeni sepeti atlayamaz,
ödeme veya can tüketimini tekrarlayamaz. Henüz görülmemiş bölüm duyurusu korunur.
Normal sonuç incelemesi ve aktif sepetten aynı adıma dönüş korunur; ana ekranda
“Fişi aç” etiketi yoktur.

Bekleme nedenini kayıtta tutmak için mevcut extensions alanında
`life_wait_delivery_v1` aynı tamamlanmış iş kimliğini taşır. Yeni sepetle kimlik
uyuşmazsa bu bayrak kullanılamaz. Kayıt ana sürümü değişmedi. Can harcama/kalite
kuralları değişmedi:0 can yeni siparişi bekletir; mevcut yarım sepet ve ücretsiz
kurtarma/defter erişimi silinmez. Altın/reklam/IAP zorunluluğu eklenmez.

## Doğrulama

Kanıt: `docs/testing/life-regeneration/`. Modelde30/60/90/120/150 dakika−1 ve
tam sınırlar, tekrar tik, çevrimdışı150 dakika, uzun eski zaman damgası, kayıt ve
tek canla reset kontrol edilir. Native testte gerçek runtime tikini beklemek için
yalnız ilk deadline test fikstüründe2 saniyeye çekilir; doğrudan can verilmez.
İkinci canın kendi30-dakika süresi doğrulanır. Bu30 dakika gerçek insan bekledi
iddiası değildir. Dar/yatay TR/EN, JSON/diskten yeni sahne, tek canla devam, geç
olay ve aktif sepet kontrol edilir. Yeni bölüm/sonuç ve ana ekran regresyonu ayrı.

İlk derlemede etiket yardımcı fonksiyonunun eksik bool parametresi ve artık
kullanılmayan iki çeviri girdisi yakalandı; düzeltildi. Başarısız koşular ayrı kanıtta.
Final:23/23 model grubu, can sınırları24/0. Yeni native112/0,4 senaryo;
ana ekran352/0; sonuç525/0. Toplam989/0 native kontrol. Son koruma ve büyük
metin eklenince yeni akış final kaynakla tekrar oynandı. F8 QA önizlemesi de
ayrı gerçek pencerede başlatılıp hazır mesajı doğrulandı. Otomatik masaüstü testidir; fiziksel
telefon veya kullanıcı görünüm kabulü değildir.

İnteraktif önizleme `tools/preview_life_regeneration.gd`, ayrı kayıt
`/tmp/little-laundry-life-review/progress.json`. İlk gerçek sayaç30 dakikadır.
F8 yalnız QA'da bir sonraki canın zaman sınırını geçirir; normal oyunda bu kısayol
yoktur. Önce `tools/build_result_ui_fixtures.gd` sonuç fikstürü üretilmiş olmalıdır.
Kullanıcı testi sonrası ayrıca release birleşim onayı beklenir.
