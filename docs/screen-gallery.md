# Güncel ekran galerisi

HTML/PDF'nin sade vektör dili; mor mürekkep, krem kartlar, ahşap zemin ve yeşil ana eylem. Aşağıdakiler statik taslak değil, çalışan Godot ekranlarının 390×844 görüntüleridir.

| Alan | Önizleme |
| --- | --- |
| Kumaşı dokunsal testlerle tanıma | [Hisset](previews/design-feel.png) |
| Leke ve ürün seçimi | [Leke formülü](previews/design-formula.png) |
| Renge göre ayırma | [Sepetler](previews/design-sort.png) |
| Yıkama programı | [Makine](previews/design-program.png) |
| Kurutma | [Kurut](previews/design-dry.png) |
| Katlama | [Katla](previews/design-fold.png) |
| Ödeme | [Teslim fişi](previews/design-receipt.png) |
| Temizlik ürünleri | [Dolap](previews/design-closet.png) · [Ürün detayı](previews/design-product-detail.png) |
| Formüller | [Leke listesi](previews/design-atlas.png) · [Leke detayı](previews/design-stain-detail.png) |
| Kumaş kuralları | [Bakım Defteri](previews/design-cards.png) · [Kart detayı](previews/design-care-detail.png) |
| Çamaşırhane | [İstasyonlar](previews/design-room.png) · [Ekipman](previews/design-equipment.png) |
| Satın almalar | [Mağaza](previews/design-store.png) |

Ürün, leke ve bakım kartı detayları bu revizyonda ayrıldı. Hisset/Bakım Defteri'nin önceden eklenmiş kuralları korundu. Mağaza, reklam ve bildirimler test sağlayıcılarını kullanmaya devam eder; bu çalışma gerçek ödeme entegrasyonu eklemez.

Referanstaki “Tekrar yıka” ekranı güncel teslimat kurallarıyla çeliştiğinden eklenmedi. Hava olayı, köpük mini oyunu ve henüz oyunda bulunmayan kıyafet türleri, yalnız ekran çizimi değil yeni oynanış gerektirir; bu revizyonun tamamlanmış ekranları olarak sunulmaz.

Vektörleri yeniden üretme: `python3 tools/export_reference_art.py`. `drying.svg` ve `folding.svg` elle düzenlenen tamamlayıcı vektörlerdir, dışa aktarım tarafından değiştirilmez. Orijinal HTML/PDF ve eski bitmap seti korunur.

## Oyun içi istasyonlar

Aşağıdaki yeni görüntüler ekipmanlar satın alınmış, istasyon kapasiteleri yükseltilmiş durumları gösterir. Yukarıdaki genel galeri bu istasyon revizyonundan önce alınmıştır.

| Alan | Yeni önizleme |
| --- | --- |
| Lamba, çekmece ve minderli bakım masası | [Bakım alanı](previews/stations-station-care.png) |
| Sabit makine ve kalan süreleri görünen iki kiralık makine; ikisi çalışıyor, biri boş | [Yıkama alanı](previews/stations-station-wash.png) |
| Altı askı yeri ve tamamlanan parçalar | [Kurutma alanı](previews/stations-station-dry.png) |
| Dört raf gözü ve katlama masası | [Katlama alanı](previews/stations-station-fold.png) |

Bu görünümler `tools/capture_ui.gd` içindeki `station-care,station-wash,station-dry,station-fold` seçenekleriyle, oyuncu kaydına dokunmayan önizleme durumlarından üretilir.
