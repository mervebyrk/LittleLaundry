# v0.3.0 — Görsel kimlik ve ilk sipariş deneyimi

30 Kasım 2026 kullanıcı onayıyla açıldı. Taban main:
`436a992f3c3a72ed846cade0747bd84144d0cad5` (v0.2.0, PR #50 ile main'e alındı).
Yeni branch'lerde upstream yok. Henüz v0.3.0 geliştirme PR'ı release'e alınmadı.

| Sıra | Issue | Bağımsız teslim | Durum |
|---|---|---|---|
| 1 | #67 | Ortak stil/bileşen/hareket sözlüğü | Geliştiriliyor; kullanıcı görseli esas referans, kamera akışı ve tarif bazlı hareket sözlüğü hazırlanıyor |
| 2 | #68 | Giysi ve ana eylemi büyüten çalışma düzeni | Ayrı issue branch’inde uygulandı; testleri geçti; açık PR incelemesi bekliyor, #67 / PR #113 bağımlı; entegre değil |
| 3 | #89 | Ortak bileşenlerle ilk sipariş pilotu | Ayrı branch’te ayırma, makine, kurutma, katlama ve sonuç görsel devamı uygulandı. 27 pilot, 123 akış ve 64 büyük yazı görünümü doğrulandı. #67/#68 bağımlı, görsel inceleme ve entegrasyon bekliyor. [PR paketi](pr-89-storybook-first-order.md) |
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
