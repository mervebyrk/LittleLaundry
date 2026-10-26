# Onaylı 3B ürünlerin oyun entegrasyonu

İlk entegrasyon, ürün kataloğunu, oyun varlıklarını ve sunum katmanını ayırır. Onaylanan on ürün Dolap detayında önce onaylı renderıyla açılır; isteğe bağlı gerçek 3B incelemede fare veya dokunmayla döndürülebilir. Dolap, mağaza, tarif adımları ve ürün seçimleri aynı modellerden alınan saydam ikonları kullanır.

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

Godot 4.6.3 ile ürün entegrasyon kontrolleri katalog kapsamını, GLB/ikon varlığını, model ölçülerini, stüdyo nesnesi sızıntısını, izole 3B dünyayı, kadrajı, dönüş sınırlarını ve gerçek Dolap bağlantısını doğrular. Katalog ürünü bir GLB yükleme hatasında eski SVG/flat görsele geri dönmez; görünür hata durumu gösterir.

- [Dolap](previews/products-integrated-closet.png)
- [3B ürün detayı](previews/products-integrated-product-detail.png)
- [Dar telefon](previews/products-small-product-detail.png)
- [Yatay raf](previews/products-wide-closet.png)

## Güncel mobil arayüz

Onaylanan v04 mobil oyun tasarımı uygulandı. Ana ekran ve bakım mobil kartlara taşındı; dolap, ürün detayı, mağaza ve seçim paneli aynı onaylı ürün renderlarını kullanır. [Uygulama notları ve gerçek oyun görüntüleri](design-v04/mobile-game-flow.md#gerçek-oyun-ekranları).

Ürün modellerinin onaylı formları korundu. Blender/Cycles ile gerçek zamanlı Godot/OpenGL malzemeleri farklı görünebilir. Fiziksel cihaz performans ölçümü henüz yapılmadı; 3B modeller yalnızca detay incelemesinde yüklenir.

## 27 Ekim — Dolap inceleme görünümü ve oda taslağı

Dolap detayında **Görsel** sekmesi doğrudan `assets/art/products_3d/<id>.png` renderını gösterir; **3B çevir** seçeneği gerçek GLB görüntüleyicisini açar. Bilinen katalog ürünlerinde model yükleme hatası eski SVG'ye sessiz dönüşle gizlenmez. Kamera kadrajı sahneye eklendikten sonra hesaplanır. Bu seçim yeni bir ürün tasarımı üretmez; onaylanan ürünün renderı ve gerçek zamanlı görünümünü ayrı erişilebilir kılar.

Yeni test gerçek detay ekranındaki render kaynağını ve 3B düğmesine basınca model görüntüleyicisinin açılmasını doğrular. 37 mevcut kontrol ve 10 ürünün entegrasyon kontrolleri geçti.

- [Düzeltilmiş ürün görseli](previews/product-detail-fixed-render.png)
- [Gerçek 3B modu](previews/product-detail-fixed-3d.png)

`tools/build_laundry_room_review.py`, gerçek Blender geometrisiyle 3 × 3 m çamaşır odası kurar. Makine, lavabolu bakım tezgâhı, onaylanan sabun modeli, katlama bankı, kurutma askıları, açık örgü sepet, pencere ve bitki aynı sahnededir. Ana oda ve tezgâh için iki kamera bulunur. Kaynak ve renderlar `assets/3d/reviews/room-v01/` altındadır. **Bu oda tasarımı kullanıcı tarafından reddedildi; mevcut oyun odasına uygulanmamıştır ve uygulanmayacaktır.** Yerine onaylanan mobil oyun akışı `docs/design-v04/mobile-game-flow.html` temel alınarak oyuna uygulandı.
