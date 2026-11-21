# Ücretli bakım ücretleri — cost-plus-five v1

Kullanıcı kararı: doğru tarifin kesirli doz maliyeti + en az 5 altın net; brüt yukarı yuvarlanır.
Kaynak: scripts/paid_care_rules.gd / COSTS, quote(); katalog sürümü1. Üretici: tools/export_paid_care_fees.gd.

| Tarif | Dozlar | Doz maliyeti | Brüt altın | Tahmini net |
|---|---|---:|---:|---:|
| coffee:dried | glycerin×1, liquid_soap×1 | 10.8333 | 16 | 5.1667 |
| coffee:fresh | liquid_soap×1 | 3.3333 | 9 | 5.6667 |
| wine:fresh | salt×1, oxygen_bleach×1 | 8.6667 | 14 | 5.3333 |
| wine:set | glycerin×1, oxygen_bleach×1 | 14.5000 | 20 | 5.5000 |
| grass:denim | alcohol×1, gall_soap×1 | 10.9167 | 16 | 5.0833 |
| oil:cotton | talc×1, liquid_soap×1 | 6.9333 | 12 | 5.0667 |
| oil:wool | talc×1, liquid_soap×1 | 6.9333 | 12 | 5.0667 |
| ink:cotton | alcohol×1, liquid_soap×1 | 9.5833 | 15 | 5.4167 |
| ink:silk | glycerin×1, liquid_soap×1 | 10.8333 | 16 | 5.1667 |
| mud:denim | gall_soap×1, baking_soda×1 | 7.6667 | 13 | 5.3333 |
| sweat:cotton | baking_soda×1, vinegar×1 | 6.0000 | 11 | 5.0000 |
| rust:cotton | lemon×1, salt×1 | 5.6667 | 11 | 5.3333 |

C = Σ(doz × paket fiyatı / paket dozu); G = ceil(C+5); N = G−C. Kabulde v1 ücret sabitlenir.
Malzeme değeri ikinci kez cüzdandan kesilmez. Tüm paketlerin ilk alım nakdi farklıdır; elde kalan dozların değeri korunur.
Bu tablo yalnız yeni ücretli bakım içindir. Eski kabul edilmiş leke işi12, ana sipariş ve çorap/raf sözleşmeleri yeniden fiyatlanmaz.
İptalde harcanan dozlar iade edilmez, ücret ödenmez. Net tabanı tamamlanan doğru tarif içindir.
Gerçek insan süresi/net dakika, reklam-IAP/kira/kapasite ve uzun dönem denge henüz ölçülmüş sayılmaz; #15 açık kalır.
