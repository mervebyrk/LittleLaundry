# v07 — başlangıç ekranı ve renderlı istasyonlar

Durum: oyun içinde uygulanmış görsel inceleme sürümü; kullanıcı görsel onayı bekleniyor.

## Oynanışta bulunan ve düzeltilen sorunlar

- Ana sayfadaki dört oda planı kaldırıldı. Tek ana eylem **Oyuna başla** veya **Kaldığın yerden devam et**; dört alanın ayrı düğmeleri ve mevcut alt gezinme var.
- İlk kıyafetin yalnız kumaş testi yapılmışken ana sayfaya dönüldüğünde bile artık “devam et” yazıyor. Kumaş testi ve sipariş adımı korunuyor.
- Hero görseli ile başlık aynı Container içinde birbirini örtmüyor. Metin resmin dışında, okunabilir zemin üzerinde.
- Görev paneli, etiketler genişliklerini almadan ölçüldüğü için gereksiz yüksek kalıyordu. Yerleşimden sonra ölçülüyor; gerçek oyun nesnesine daha çok alan kalıyor.
- Yıkama makinesi, kurutma askısı ve katlama masası için üç yeni, birbiriyle uyumlu Blender renderı üretildi. Önceki çizgi/şema ekipmanlar kaldırıldı.
- Askıdaki kıyafetin yakası askı kancasına hizalı. Tamamlanan parçalar gerçek kapasiteye göre yerleşiyor. Yün için asma görüntüsü yerine düz kurutma yüzeyi kullanılıyor.
- Katlama masasında aktif kıyafet masanın yüzeyine yerleşiyor; tamamlanan parçalar gerçek FoldCloth UV katları ve kıyafet renkleriyle gösteriliyor.
- Makine renderındaki dönüş katmanı yalnız kuyrukta gerçekten çalışan makinede görünür. Yük, kiralama, kalan süre ve program kuralları GameState'ten gelir.

## Gerçek oynanış kontrolü

`tools/playtest_order_ui.gd` gerçek düğme sinyallerini ve dokunma hareketi işleyicilerini kullanarak ilk siparişi otomatik oynattı. Manuel telefon testi olarak sunulmaz. Test preview_mode kullanır ve oyuncu kaydını değiştirmez.

1. Ana sayfa → Oyuna başla.
2. Sık testi: gerçek dokunma/basılı tutma kontrolü; ana sayfaya dönüp aynı sonuçtan devam.
3. Pamuk seçimi; ürün kuralı penceresini onaylama.
4. Panelden gliserin seçip bir doz uygulama → yumuşatma.
5. Panelden sıvı sabun seçip bir doz uygulama → üç tampon.
6. Hazırlık düğmeleri → Beyazlar sepeti → Normal program.
7. Hızlandırılmış ilk siparişin gerçek **15 saniyelik** yıkama süresini bekleme. Kuyruk veya saat doğrudan değiştirilmedi.
8. Kurutma kuralını onaylama → Güneşte as.
9. Gerçek kaydırma kontrolüne dokunma başlangıç/bitiş olaylarıyla sol, sağ, yukarı katlama.
10. Teslim: %100 kalite, 5/5 can, tam ödeme; gliserin ve sıvı sabundan yalnız birer doz eksildi; ödeme bir kez eklendi.

[Dokuz aşamanın gerçek görüntüleri](v07-visual-review.html#playthrough).

## Render kaynakları

Tamamı bu proje için özgün Blender geometrisi; satın alınmış veya üçüncü taraf oyunlardan alınmış görsel yok.

| Varlık | Oyun PNG'si | Düzenlenebilir kaynak |
|---|---|---|
| Makine | `assets/art/stations/washer_render_v07.png` | `assets/3d/reviews/stations-v07/washer_v07.blend` |
| Askı | `assets/art/stations/drying_rack_render_v07.png` | `assets/3d/reviews/stations-v07/drying_rack_v07.blend` |
| Masa | `assets/art/stations/folding_table_render_v07.png` | `assets/3d/reviews/stations-v07/folding_table_v07.blend` |

`tools/build_station_assets.py` ile Blender 3.6.23 / Cycles CPU, 1000×1000 RGBA, saydam arka plan, 32 örnek ve denoise kullanılarak üretildi. Boş çalışma yüzeylerinin üstüne mevcut gerçek kıyafet renderları yerleştirilir; kıyafetler ekipmana pişirilmiş dekor değildir. Kaynak `.blend` dosyaları `.gdignore` altında kalır; oyun yalnız PNG'leri kullanır.

## İnternet araştırması

- [Laundry Rush — resmî Google Play sayfası](https://play.google.com/store/apps/details?hl=en_GB&id=com.yamystudio.dryCleaning): mobil çamaşırhane oyununda yıkama, teslim ve alan akışı referansı; görselleri kopyalanmadı.
- [Nasha's Cozy 3D Laundry — üreticinin varlık sayfası](https://nanasha.itch.io/nashas-cozy-3d-laundry): uyumlu krem/adaçayı/ahşap bir hazır paket bulundu ve kullanım koşulları incelendi. Ücretsiz kişisel/ticari oyun kullanımı ve düzenleme sunuyor; modellerin varlık olarak yeniden dağıtımı kısıtlı. Bu projeye dosyası indirilmedi veya eklenmedi. Nihai üç render özgün geometriden üretildi.
- [Kenney Furniture Kit](https://kenney.nl/assets/furniture-kit): hazır ekipman alternatifi olarak değerlendirildi; v07'ye dosya alınmadı.

## Doğrulama ve kapsam

- `tools/run_tests.gd`: mevcut 37 kontrol geçti.
- `tools/test_mobile_ui.gd`: TR/EN, 320×568, 390×844 ve 844×390; panel/defter, düğme kontrastı, stok ve gezinme kontrolleri geçti.
- `tools/playtest_order_ui.gd`: gerçek arayüz yoluyla teslimata kadar oynanış geçti.
- Godot 4.6.3/OpenGL ile gerçek ekran görüntüleri alınıp incelendi. Yeni tasarım masaüstü motor üzerinde kontrol edildi; fiziksel mobil cihaz performans ölçümü yapılmadı.

PDF'deki ana alan sırası, mevcut doz/ekonomi/tarif/saklama kuralları ve onaylı ürün modelleri korunur. Oda renderı bağımsız bir 3B maket görünümüne dönüştürülmedi.

```sh
/Applications/Blender.app/Contents/MacOS/Blender -b --factory-startup --python tools/build_station_assets.py
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tools/run_tests.gd --log-file /tmp/laundry-tests.log
/Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility --script tools/playtest_order_ui.gd --log-file /tmp/laundry-playtest.log -- --captures=docs/previews/v07-playthrough
```
