# Ödül maliyet tablosu — v1

Kaynak: game_state.PRODUCTS, stain_catalog.STAINS, economy_rules (taban 42874ac).
Bu çıktı fiyat önerisi değildir; mevcut sabitleri karşılaştırır.
Tek doğru bakım / tek lekeli parça, başlangıç stok=0. Süre ölçülmedi; altın/dakika hesaplanmaz.
Paket alım bedeli nakit gereksinimidir; doz maliyeti ve netten ikinci kez düşülmez.

| Tarif | Dozlar | Sarf C | İlk paketler | Ana brüt | Ana net | 12 brüt leke kıyası net |
|---|---|---:|---:|---:|---:|---:|
| coffee:dried | liquid_soap×1, glycerin×1 | 10.8333 | 50 | 30 | 19.1667 | 1.1667 |
| coffee:fresh | liquid_soap×1 | 3.3333 | 20 | 30 | 26.6667 | 8.6667 |
| wine:fresh | salt×1, oxygen_bleach×1 | 8.6667 | 45 | 30 | 21.3333 | 3.3333 |
| wine:set | glycerin×1, oxygen_bleach×1 | 14.5000 | 65 | 30 | 15.5000 | -2.5000 |
| grass:denim | alcohol×1, gall_soap×1 | 10.9167 | 53 | 30 | 19.0833 | 1.0833 |
| oil:cotton | talc×1, liquid_soap×1 | 6.9333 | 38 | 30 | 23.0667 | 5.0667 |
| oil:wool | talc×1, liquid_soap×1 | 6.9333 | 38 | 30 | 23.0667 | 5.0667 |
| ink:cotton | liquid_soap×1, alcohol×1 | 9.5833 | 45 | 30 | 20.4167 | 2.4167 |
| ink:silk | liquid_soap×1, glycerin×1 | 10.8333 | 50 | 30 | 19.1667 | 1.1667 |
| mud:denim | baking_soda×1, gall_soap×1 | 7.6667 | 43 | 30 | 22.3333 | 4.3333 |
| sweat:cotton | vinegar×1, baking_soda×1 | 6.0000 | 30 | 30 | 24.0000 | 6.0000 |
| rust:cotton | lemon×1, salt×1 | 5.6667 | 18 | 30 | 24.3333 | 6.3333 |

Çorap / raf: sarf 0, mevcut brüt=net 5 / 5 altın. Geçici değerlerdir.
Paketleme/düğme/ütü yürütümü ve süre ölçümü henüz yok; ödül uydurulmadı.
Kalite kesintileri mevcut parça ödeme hesabında korunur; çok hatada sarf artabilir ve net negatif olabilir.
Reklam/IAP fiyatları, kira ve kapasite amortismanı, tüm seed/kalite simülasyonu bu çıktı kapsamında değildir.
