# #68 — Gerçek Godot kanıtları

30 Kasım 2026. Godot 4.6.3, native OpenGL3 / gl_compatibility.
Bu ekranlar üretken görsel konseptleri değildir; Godot'un render çıktılarıdır.
Otomatik InputEvent testleri manuel/insan veya fiziksel telefon testi değildir.

| Koşu | Sonuç | Kanıt |
|---|---|---|
| Genel native Godot regresyonu | 37 grup, PASS | [log](general.log) |
| İlk iki sipariş + aktif bakımda diskten devam | 121 kontrol, 0 hata, 2 teslim | [log](flow.log), [ekranlar](flow/) |
| Son dar ekran TR/EN; tarif, yardım, demo, ürün, tek doz | 98 kontrol, 0 hata | [log](focused-compact.log) |
| Son büyük yazı; TR/EN, 4 sanal yerleşim, 8 aşama | 1976 kontrol, 0 hata, 64 görünüm | [log](large-final.log) |
| Aynı durumun önce/sonra görsel fixture'ları | Her biri 8 kontrol, 0 hata | [önce](before.log), [sonra](after.log) |

İlk tüm-boyut focused koşusu 388 kontrolde 8 taşma hatası buldu; bunlar 320px
ürün seçimindeydi. Düzeltme sonrası aynı 320px TR/EN altkümesi yeniden çalıştı.
Diğer boyutlardaki ilk başarılı sonuçlar yeni bir tüm-boyut koşusu gibi sunulmaz.
Son büyük yazı koşusu bütün 64 görünümde düzeltmeden sonra tekrarlandı.

## Aynı durumun önce/sonra karşılaştırması

Önce: `59b7f06` (#67 tasarım branch'i, oyun kodu release/main ile aynı).
Sonra: #68 bakım düzeni. Her çiftte aynı açıkça enjekte edilmiş layout fixture'ı
kullanılır; bu dört fixture kazanılmış oyun ilerlemesi sayılmaz. Gerçek iki
sipariş kanıtı `flow/` dizinindedir.

| Durum | Önce | Sonra |
|---|---|---|
| 320px ürün seçimi | [PNG](before/320-step-0.png) | [PNG](after/320-step-0.png) |
| 320px bakım eylemi | [PNG](before/320-step-1.png) | [PNG](after/320-step-1.png) |
| 390px ürün seçimi | [PNG](before/390-step-0.png) | [PNG](after/390-step-0.png) |
| 390px bakım eylemi | [PNG](before/390-step-1.png) | [PNG](after/390-step-1.png) |

Sanal test ölçüleri 320×568, 390×844, 844×390 ve 768×1024'tür. macOS pencere
sınırı sanal düzen ile raster çıktısını farklılaştırabilir. İki sipariş ve
390px karşılaştırmada 390×760 istendi, gerçek raster 390×755 oldu. 320px
karşılaştırma gerçek 320×568. [Tüm raster boyutları](raster-sizes.json).
Bu durum fiziksel cihaz kabulü olarak değerlendirilmez.

## Yeniden çalıştırma

Proje kökünde aşağıdaki komutları sırayla çalıştır. Native testler pencere odağı
kullandığından paralel çalıştırılmaz.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility --script res://tools/test_care_workspace_ui.gd
/Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility --script res://tools/test_focused_work_ui.gd -- --compact
/Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility --script res://tools/test_work_large_text_ui.gd
/Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility --script res://tools/capture_care_workspace_ui.gd -- /tmp/ll-care-comparison
```

Önceyi yeniden üretmek için aynı capture script'ini mutlak dosya yoluyla,
`--path` olarak yukarıdaki başlangıç commitinin ayrı worktree'siyle çalıştır.

Sınır: seçilen referansın bütün çizimleri bu teslimde bitmedi. Ortak görsel
bileşenler/atölye illüstrasyonu #89, kullanıcı etki karşılaştırması #100,
telefon kabulü #90 kapsamında kalır.
