# Little Laundry v0.3.1

Sürüm, `main@5f814cdec31a091c78f8cf6ab2e8b749be00a198` tabanında
Taslak A’nın ana sipariş, Kitap, Atölye ve müşteri işi uygulamalarını
bir araya getiriyor. Ürün tepsisi, bakım araçları ve giysi çizimleri
ortak. Lekeler giysinin göğüs, gövde, koltuk altı, diz ve paça
bölgelerine oturuyor. Kaydedilmiş hızlı bakım aynı leke konumu ve
açıklığıyla devam ediyor.

## Sürüme alınan işler

| Issue | PR | Teslim | Birleştirme |
|---|---|---|---|
| [#91](https://github.com/mervebyrk/LittleLaundry/issues/91) | [#117](https://github.com/mervebyrk/LittleLaundry/pull/117) | Tarif süresi ve makine sayacı | `924c6bf` |
| [#93](https://github.com/mervebyrk/LittleLaundry/issues/93) | [#118](https://github.com/mervebyrk/LittleLaundry/pull/118) | Hazır yüke dönme, kayıtlı yan işi sürdürme | `a7be461` |
| [#87](https://github.com/mervebyrk/LittleLaundry/issues/87) | [#120](https://github.com/mervebyrk/LittleLaundry/pull/120) | Fişten garantili sonraki siparişe geçiş | `f53c0b9` |
| [#108](https://github.com/mervebyrk/LittleLaundry/issues/108) | [#121](https://github.com/mervebyrk/LittleLaundry/pull/121) | Tarif dozu ve paket bedeli | `e1f70f2` |
| [#92](https://github.com/mervebyrk/LittleLaundry/issues/92) | [#119](https://github.com/mervebyrk/LittleLaundry/pull/119) | Atlanabilir ilk kumaş ve ürün ipucu | `2e8a155` |
| [#89](https://github.com/mervebyrk/LittleLaundry/issues/89) | [#122](https://github.com/mervebyrk/LittleLaundry/pull/122) | Ana sipariş, giysi hareketleri ve leke yerleşimi | `e56e974`, `49db853` |
| [#101](https://github.com/mervebyrk/LittleLaundry/issues/101) | [#123](https://github.com/mervebyrk/LittleLaundry/pull/123) | Kitap, tarif ve giysi bakım kartları | `9d153f4` |
| [#102](https://github.com/mervebyrk/LittleLaundry/issues/102) | [#125](https://github.com/mervebyrk/LittleLaundry/pull/125) | Atölye, ürün alımı ve bölüm haritası | `eba17dd` |
| [#104](https://github.com/mervebyrk/LittleLaundry/issues/104) | [#124](https://github.com/mervebyrk/LittleLaundry/pull/124) | Çorap, paket, dikiş ve ütü | `765ea46` |

## Doğrulama

Godot 4.7.2 macOS/OpenGL. 25 model komutu geçti. Sipariş üretimi,
308 kayıt/göç kontrolü, malzeme alımı, ücretli bakım ve iş ödülü
sözleşmeleri dahil. Genel regresyon paketinin 37 grubu geçti.
Eski hazır yük metnine ve varsayılan pencere boyutuna bağlı testler
güncellendi. Leke geometrisi 12 tarif ve üç ölçüde 36/0.
Önceki ve güncel gerçek girdi karşılaştırmaları TR 320×568 ve
EN 844×390 için ayrı ayrı 89/0. Kareler yerel
`/tmp/LittleLaundry-v0.3.1-leke/` dizininde.

Birleşik Godot gerçek girdi koşuları. Katlama 85/0, ilk ipuçları 96/0,
kayıtlı hızlı bakım 114/0, tarif stoku 54/0, sonuç ve sonraki sipariş
626/0, Kitap 32/0, harita 130 kontrol ve Atölye alımı 80/0.
Birleşik test kayıtları yerel `/tmp/LittleLaundry-v0.3.1-tests/`
dizininde.

Android QA, iOS cihaz kabulü ve insan araştırması ayrı GitHub
işlerinde izleniyor.
