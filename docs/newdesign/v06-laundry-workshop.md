# v06 — oyuncunun kullandığı çamaşırhane

Durum: oyun içinde çalışır görsel inceleme sürümü. Yeni görsel yön kullanıcı onayına sunulur.

## PDF ve proje eşlemesi

`Little Laundry — Tactile Puzzle.pdf` (23 sayfa) ve açıklayıcı kaynak `little_laundry_oyun_akisi.docx` incelendi. Aşağıdaki sayılar PDF sayfalarıdır.

| PDF sayfası | Alan ve canlı uygulama |
|---|---|
| 1 | Genel akış: bakım → ayırma → yıkama → kurutma → katlama → teslim |
| 2–4 | Bakım masası: kumaşı hisset, lekeyi çıkar, yıkamaya hazırla |
| 5 | Beyazlar, renkliler, koyular sepetlerine ayır |
| 6 | Yıkama odası: açıktan koyuya sıra, program, makine kuyruğu |
| 7 | Kurutma alanı: güneş, gölge veya düz serme |
| 8 | Katlama alanı: kıyafetin kendi yön sırası, kaydırma ve yerleştirme |
| 9–10 | Teslim fişi ve başarısız siparişin geri dönüşü |
| 11 | Makine kiralama ve istasyon kapasitesi/ekipman yükseltmeleri |
| 12, 22–23 | Ürün dolabı, leke atlası ve bakım bilgisi |

Ana ekran `LaundryFloorPlan` adlı tek çizilmiş çamaşırhane sahnesidir. Dört alanın dokunma hedefleri aynı oransal oda sınırlarından hesaplanır. Alanların konumları ekran çözünürlüğüne göre bağımsız kaymaz. Etkin alan koyu yeşil görünür ve gerçek siparişi açar. Diğer alanlar incelenebilir; inceleme aşama atlatmaz ve stok tüketmez. Kitap, dolap ve oda yükseltmelerinin mevcut açılma kuralları korunur.

Yıkama ekranında her makine kendi gerçek işini, yükünü ve zamanını gösterir. Kurutma sahnesinde tamamlanan parçalar gerçek kapasiteye göre yerleşir; kurutma yöntemi seçimi kumaş kuralını uygular. Katlama sahnesi gerçek yön sırasını ve tamamlanan katları kullanır; kaydırmaya ek olarak erişilebilir düğme alternatifi bulunur. Bunlar yalnızca dekor değildir.

Bu çalışma alanların görsel sunumunu ve girişlerini düzenler. PDF'deki köpük patlatma, bulut hava olayı gibi mevcut sistemde bulunmayan ek mekanikler bu görsel çalışmada eklenmedi. Güncel GameState stok, ödeme, ceza, zamanlayıcı ve kayıt kuralları korundu; PDF örnekleriyle farklı ekonomi değerleri sessizce değiştirilmedi.

## Mobil oyun araştırması

- [Laundry Store Simulator — resmî geliştirici sayfası](https://akhirpekan.studio/games-laundry-simulator/): ekipman ve alanlar etrafında çalışan çamaşırhane akışı.
- [Laundry Store Simulator — Google Play](https://play.google.com/store/apps/details?id=com.AkhirPekan.LaundrySimulator): yıkama, kurutma ve müşteri teslimi ilişkisi.
- [Satisfying — Google Play](https://play.google.com/store/apps/details?hl=en&id=com.weegoon.satisfying): küçük dokunma görevleri ve temizleme dönüşümü.

Buradan alınan tasarım kararı: büyük, doğrudan dokunulabilen çalışma alanları; az metin; sıradaki işin belirginleşmesi; işlem yapılan nesnenin sahnede görünmesi. Başka oyunun görseli veya kodu projeye alınmadı. Sıcak pastel palet ve onaylı ürün renderları korundu.

## Gerçek oyun görüntüleri

[Birlikte incele](v06-visual-review.html)

- [Ana çamaşırhane](../previews/v06-final-home.png)
- [Çalışan makineler](../previews/v06-final-station-wash.png)
- [Kurutma alanı](../previews/v06-final-station-dry.png)
- [Katlama alanı](../previews/v06-final-station-fold.png)
- [Küçük telefon](../previews/v06-small-home.png)

Godot 4.6.3/OpenGL ve preview_mode ile gerçek çalışma zamanı görüntüleridir; oyuncu kaydı değişmez.

## Kontroller

37 mevcut oynanış/ekonomi/kayıt/yerleşim kontrolü geçti. Mobil entegrasyon kontrolü, ürün paneli ve defter kontrollerine ek olarak dört odanın 48 px dokunma hedeflerini, etkin odadan oyuna girişi ve diğer odaları incelerken sipariş aşamasının/stokun korunmasını doğrular. TR/EN, küçük/dikey/yatay yerleşimler kontrol edilir. Fiziksel mobil cihaz performans ölçümü yapılmadı.
