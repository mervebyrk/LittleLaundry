# v0.3.0 — Görsel kimlik ve ilk sipariş deneyimi

30 Kasım 2026 kullanıcı onayıyla açıldı. Taban main:
`436a992f3c3a72ed846cade0747bd84144d0cad5` (v0.2.0, PR #50 ile main'e alındı).
Yeni branch'lerde upstream yok. İlk üç tasarım işi `release/v0.3.0` dalına alındı.

| Sıra | Issue | Bağımsız teslim | Durum |
|---|---|---|---|
| 1 | #67 | Ortak stil, bileşenler ve hareket dili | [PR #113](https://github.com/mervebyrk/LittleLaundry/pull/113) ile release'e alındı (`5212e2e`). Kullanıcının seçtiği gömlekli görsel, kamera akışı ve tarif bazlı hareketler esas alındı. |
| 2 | #68 | Giysi ve ana eylemi büyüten çalışma düzeni | [PR #114](https://github.com/mervebyrk/LittleLaundry/pull/114) ile release'e alındı (`56f29ee`). |
| 3 | #89 | Ortak bileşenlerle ilk sipariş pilotu | [PR #115](https://github.com/mervebyrk/LittleLaundry/pull/115) ile release'e alındı (`f7484e2`). Atölye, bakım, yıkama, kurutma, katlama, teslim ve küçük ekran yerleşimi dahil. [PR paketi ve ekran görüntüleri](pr-89-storybook-first-order.md). |
| 4 | #91/#92/#93/#87 | Süre metni, kısa ipucu, hazır makineye dönüş, sonraki sipariş köprüsü | Her biri ayrı teslim/PR |
| 5 | #69 | Üç kalıcı kozmetiği önizle/al/tak/sahnede gör | Başlanmadı; #67 ve mevcut kayıt |
| 6 | #74/#73 | Bir müşterinin kısa hikâyesi ve tarif ustalığı | Her biri ayrı teslim/PR |

#7/#15 mevcut sürümün insan ölçümü/denge raporu olarak açık kalır; tasarımın
etki karşılaştırması #100'de ayrı yapılır. Mevcut build/telefon kabulü #46/#90.
Gerçek para/reklam SDK'ları, yeni kuyruk/kapasite ve bütün ekranların yenilenmesi
bu başlangıç paketine otomatik eklenmez. Tek altın ve içerikle bölüm açma korunur.

#67 taslağı: [malzeme seçenekleri](../../art-direction/v0.3.0/README.md).
Yeni seçimlerde kullanıcı onayı alınır; onay bekleyen seçenek uygulanmış sayılmaz.
Ücretli eklenti, üretim kredisi veya bulut üreticisi kullanılmaz.

## Release regresyonu

Birleşen `f7484e2` commitinin dosya ağacı yerel #89 pilot ucu `8b3dad3`
ile aynı. GitHub PR #115 bu ağacı `0924a0f` commitinde taşıyor.
Yerel issue dalı özgün commit geçmişini tutuyor.

- Godot 4.7.2 macOS/OpenGL otomatik pencere testi 292 kontrolle geçti.
  Açılış, canlı yeniden boyutlandırma ve gerçek girdili kumaş testi doğrulandı.
- 320×568 otomatik oynanış testi 167 kontrolle iki siparişi tamamladı.
  Aktif bakım diskten devam etti ve teslimatlar ödeme üretti.
- Sipariş üretimi, bölüm ilerlemesi ve teslim, yıkama bitişi ve kayıt/göç
  model testleri geçti. [Godot ekran görüntüleri](evidence/issue-89/compact-work/).

Fiziksel cihaz kabulü açık. Main teslimi [PR #116](https://github.com/mervebyrk/LittleLaundry/pull/116) üzerinden izlenir.
