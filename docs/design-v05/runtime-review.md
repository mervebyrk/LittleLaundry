# Mobil bakım akışı v05

Ana ekran canlı sipariş numarasını, kıyafetin mevcut kirli/temiz durumunu ve sistemin sekiz aşamasını gösterir: hisset, leke bakımı, hazırlık, ayırma, yıkama, kurutma, katlama, teslim. İlk sipariş ile devam eden siparişin başlıkları ayrıdır.

Kıyafetlerde mevcut beş hazır PNG renderı kullanılır. Sekiz leke, özgün ve bağımsız saydam SVG katmanlarıdır; çim/çamur diz bölgesinde, ter kol altı bölgesindedir. Gerçek temizlik ilerlemesine göre solarlar. Harici bir görsel indirilmedi; [araştırma ve kaynak kaydı](asset-provenance.md).

Bakım adımları her ziyarette gerçek tariften üretilir. Defter aynı tarifin kumaş ve leke çeşidini, tamamlanan/aktif adımlarını, tekrar sayısını, nedenlerini ve uyarısını gösterir. Deftere bakmak stok, can veya ilerleme değiştirmez. Tarif animasyonu tekrar izlenebilir.

Düğmelerin normal, üzerine gelme, basılı ve devre dışı durumlarında arka plana göre yazı kontrastı hesaplanır; ana düğmelerde odak çerçevesi vardır. Orta açıklıktaki renklerde de en az 4.5:1 kontrast doğrulanır.

## Gerçek oyun görüntüleri

- [Ana ekran](../previews/v05-runtime-home.png)
- [Kıyafet, leke ve bakım sırası](../previews/v05-runtime-products.png)
- [Bakım defteri](../previews/v05-runtime-book-new.png)
- [Küçük telefon](../previews/v05-small-products.png)
- [İngilizce yatay bakım](../previews/v05-wide-en-products.png)

Godot 4.6.3/OpenGL ile oyuncu kaydını değiştirmeyen preview_mode kullanılarak yakalandı. Mobil cihaz performans ölçümü yapılmadı.

## Kontroller

`tools/run_tests.gd` mevcut 37 oyun kontrolünü çalıştırır. `tools/test_mobile_ui.gd`, TR/EN ve 320×568, 390×844, 844×390 boyutlarında ürün paneli ile canlı defteri, doz/ilerleme korunmasını ve düğme kontrastını doğrular.
