# Pastel ürün ailesi — 3B görsel onay sırası

Kullanıcı modelleri görerek sırayla onaylar. Bir modelin onayı sonraki ürünün aynı görsel dilde hazırlanmasına izin verir; oyun entegrasyonu ayrı değerlendirilir.

| Ürün | Durum | Dosya |
|---|---|---|
| Sıvı sabun | v02 kullanıcı onaylı | soap-v02/soap-review-v02.blend |
| Tuz | v02 kullanıcı onaylı | salt-v02/salt-review-v02.blend |
| Sirke | v02 kullanıcı onaylı | vinegar-v02/vinegar-review-v02.blend |
| Karbonat | v01 kullanıcı onaylı | baking-soda-v01/baking-soda-review-v01.blend |
| Talk pudrası | v01 kullanıcı onaylı (`devam`) | talc-v01/talc-review-v01.blend |
| Tıbbi alkol | v02 kullanıcı onaylı (`evet devam`) | alcohol-v02/alcohol-review-v02.blend |
| Safra sabunu | v01 kullanıcı onaylı (`devam`) | gall-soap-v01/gall-soap-review-v01.blend |
| Gliserin | v01 kullanıcı onaylı | glycerin-v01/glycerin-review-v01.blend |
| Oksijenli ağartıcı | v01 kullanıcı onaylı (`devam`) | oxygen-bleach-v01/oxygen-bleach-review-v01.blend |
| Limon | v02 kullanıcı onaylı (`tamamdır`) | lemon-v02/lemon-review-v02.blend |

Referans: onaylanan `docs/design-v03/direction-c-pastel-product-family.png` ve gerçek 3B sabun v02.

Talk pudrası onayı 2026-10-26 tarihinde kullanıcı tarafından `devam` ile kaydedildi. Tıbbi alkol yalnızca izole görsel inceleme varlığıdır; oyun entegrasyonu yapılmadı.

Safra sabunu onayı 2026-10-26 tarihinde kullanıcı tarafından `devam` ile kaydedildi. Oksijenli ağartıcı v01 onayı 2026-10-26 tarihinde kullanıcı tarafından `devam` ile kaydedildi. Limon v02 onayı 2026-10-26 tarihinde kullanıcı tarafından `tamamdır` ile kaydedildi. Tüm ürünler izole görsel inceleme varlığıdır; oyun entegrasyonu yapılmadı.

## Mekân tasarımı

Çamaşır odası ve bakım/katlama/kurutma alanları: `room-v01/room-review-v01.blend`. Ana oda ve bakım kamerası renderları **reddedilmiş/yürürlükten kalkmış** yöndür; kullanıcı mobil uygulama oyun akışını istedi. Dosyalar korunur, runtime oda görünümüne uygulanmayacaktır.
