# Onaylı 3B ürünlerin oyun entegrasyonu

İlk entegrasyon, ürün kataloğunu, oyun varlıklarını ve sunum katmanını ayırır. Onaylanan on ürün Dolap detayında gerçek 3B model olarak açılır; fare veya dokunmayla döndürülebilir. Dolap, mağaza, tarif adımları ve ürün seçimleri aynı modellerden alınan saydam ikonları kullanır.

## Yapı

| Dosya | Sorumluluk |
|---|---|
| `scripts/product_catalog.gd` | Sabit ürün kimliği, ad, fiyat, doz ve renk verileri |
| `scripts/game_state.gd` | Oynanış, stok ve ilerleme; mevcut `PRODUCTS` API'si kataloğa yönlenir |
| `scripts/product_visual_registry.gd` | Ürün kimliğinden oyun GLB'si ve ikonuna erişim |
| `scripts/product_viewer.gd` | İzole SubViewport, model sınırlarından kadraj, ışık ve fare/dokunma dönüşü |
| `scripts/main.gd` | Ürün ekranlarını mevcut gezinme ve satın alma akışına bağlar |
| `scripts/responsive_layout.gd` | İçerik genişliğine göre 2/3/4 sütunlu ürün rafı |

Kaynaklar `assets/3d/reviews/` altında korunur ve `.gdignore` ile Godot'un doğrudan Blender sahnelerini içe aktarması engellenir. Çalışma zamanı yalnızca `assets/3d/products/*.glb` ve `assets/art/products_3d/*.png` kullanır. Stüdyo, ışık, kamera, zemin ve kaideler dışa aktarılmaz. Yazılar ve eğriler gerçek meshe dönüşür; yüksek yoğunluklu parçalar dışa aktarımda sadeleştirilir. Limonun prosedürel kabuk ve meyve malzemeleri GLB içine gömülü renk/normal dokularına pişirilir.

Ürün kimlikleri, fiyatlar, dozlar, stok ve kayıt formatı korunur. Ekranda görünmeyen ürün kartları 3B sahne oluşturmaz. Detay görüntüleyicisi yalnızca görünürken çizilir ve ekrandan çıkıldığında sahneyle birlikte kaldırılır.

## Yeniden üretim ve doğrulama

```sh
/Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python tools/export_approved_products.py
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --editor --import --log-file /tmp/laundry-import.log
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tools/run_tests.gd --log-file /tmp/laundry-tests.log
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tools/test_product_integration.gd --log-file /tmp/laundry-products.log
```

İkonları yeniden üretmeden tek GLB için dışa aktarıcıya `-- --skip-thumbnails --only=lemon` verilebilir. Dışa aktarıcı inceleme `.blend` dosyalarını kaydetmez. Ürün başına üçgen sayısı ve dosya boyutu `assets/3d/products/export-report.json` içindedir.

Godot 4.6.3 ile mevcut 37 kontrol ve yeni 10 ürün entegrasyon kontrolleri geçti. Yeni kontroller katalog kapsamını, GLB/ikon varlığını, model ölçülerini, stüdyo nesnesi sızıntısını, izole 3B dünyayı, kadrajı, dönüş sınırlarını ve gerçek Dolap bağlantısını doğrular. Gerçek OpenGL renderer ile 320×568, 390×844 ve 844×390 ekran görüntüleri incelendi.

- [Dolap](previews/products-integrated-closet.png)
- [3B ürün detayı](previews/products-integrated-product-detail.png)
- [Dar telefon](previews/products-small-product-detail.png)
- [Yatay raf](previews/products-wide-closet.png)

## Kapsam sınırı ve devam eden yapı çalışması

Bu aşama ürün katmanının entegrasyonudur; oda, giysi, istasyonlar ve tüm ekranlar tamamen 3B'ye dönüştürülmüş değildir. Ana ekran/istasyon görsel değişiklikleri ayrı görsel inceleme gerektirir. Blender/Cycles ile gerçek zamanlı Godot/OpenGL ışık ve cam malzemeleri birebir aynı görünmez; oyun içi son malzeme ayarı ve fiziksel mobil cihaz performansı ayrıca değerlendirilecektir. 3B ürünler yalnızca detayda yüklenerek ilk aşamadaki çizim maliyeti sınırlanır.
