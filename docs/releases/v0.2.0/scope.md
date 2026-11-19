# İlk release için onaylanan sınır

15 Kasım 2026: Kullanıcı mevcut oynanışı sağlamlaştırma sırasını onayladı.
İlk release: ana siparişlerle altı bölüm, mevcut çorap/raf işleri, sürdürülebilir
altın/stok, sade ana ekran ve bakım→makine→teslim akışı. Yeni özellik havuzu büyütülmez.

| Sıra | Kabul paketi | Durum |
|---|---|---|
| 1 | #2/#3 — hedefe uygun ana sipariş, gerçek teslim, sonraki bölüm ve güvenli devam | İlk-release katalog/ortak erişim ve6 bölüm native kabulü test edildi; açık bağımlı PRlar, release'e alınmadı |
| 2 | #5 — stok/altın çıkmazı, ana rezerv, satın alma/iptal uçları | Tek sepet rezerv sınırı, sıfır kaynak kurtarması ve bütün alım/iptal yolları test edildi; açık PR incelemesi ve genel ekonomi kabulleri bekliyor |
| 3 | #15/#19 — kabul edilen kazanç, gerçek ödeme ve ilk ücret tablosu | Sürümlü ana/çorap/raf teklifi ve ödeme/net sunumu test edildi; mevcut v1 ücretleri korundu, uzun dönem denge ve genel kapsam açık |
| 4 | #17/#18 — sade ana ekran ve tutarlı çalışma akışı | Ana ekran düzeltildi; ortak çalışma ekranı açık |
| 5 | Birleşmiş release regresyonu ve kullanıcı oynanış/görünüm onayı | Bekliyor; issue PR'ları otomatik birleştirilmeyecek |

Sonraki sürüm: paketleme/düğme/ütü ve ortak dört tür teklif (#8/#14), çoklu sipariş
(#9), ek ustalık (#10), yeni bakım etkileşimleri (#11), ileri içerik paketleri (#12),
gerçek reklam/IAP/bildirim adaptörleri (#13). Bunlar mevcut issue'larda açık kalır.
Gerçek oyuncu araştırması #7 otomatik testlerle tamamlanmış sayılmaz.

Zorunlu bölüm hedefi ana siparişlerden garanti edilir; ertelenen yan işlere, satın
alma/reklama, XP'ye veya ücretli ekipmana bağlanmaz. Tek harcanabilir para altındır.
Düşük bakiye kalıcı erişimi geri almaz. Ürün tüketimi aynı altından tekrar kesilmez.

Geniş issue kapsamı ile bu sürümün kabulü ayrı raporlanır. Açık PR paketleri sıralı
olarak kullanıcı onayıyla release'e alınır; ardından toplu regresyon ve tek release→main
PR'ı hazırlanır. Bu belge hiçbir merge veya yayın yapıldığı anlamına gelmez.
