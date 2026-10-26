# Direction C · ayrıntılı görsel inceleme seti

**Durum: Pastel Direction C onaylandı. Bu doküman ve prototip ayrı görsel inceleme onayı bekler; Godot runtime entegrasyonu yapılmadı.**

## İnceleme artefaktları

- [Responsive HTML prototipi](visual-review.html)
- [Ana / devam et](visual-review-home.png)
- [Hisset + kahve bakım akışı](visual-review-care.png)
- [Temizlik ürünleri dolabı + ürün detayı](visual-review-closet.png)
- [Yıkama / kurut / katla istasyonları](visual-review-room.png)
- [Leke Kitabı / fiş yönü](visual-review-atlas.png)

PNG dosyaları HTML prototipinden gerçek Chrome ekran görüntüsü olarak alındı: ana ekran 390×1400, bakım ve dolap 1366×1050, istasyonlar 1366×1000, kitap 1366×900. Görsel olarak incelendi. HTML’de 850px ve 500px yerleşim kırılımları vardır. Ürün çizimleri onaylı pastel ürün panosundan CSS ile gösterilir; giysi illüstrasyonu mevcut oyun arşivinden geçici örnektir. Bu prototipte yalnız sayfa navigasyonu çalışır; bakım ve satın alma düğmeleri görsel örnektir.

## Doğruluk kontrolü

- **Dolap**, kıyafet gardırobu değil, 10 ürünlük temizlik ürünleri dolabıdır.
- Kurumuş kahve tarifi doğru sırada **gliserin → beklet → sıvı sabun → bastır-kaldır** olarak gösterilir.
- Yıkama gerçek makine yükü ve 3 dakikalık sayaç diliyle; el yıkama önerilmez.
- Kurutma yalnız güneşte/gölgede asma veya yün için düz serme diliyle; katlama ayrı istasyondur.
- Gerçek akış metinleri, ürün fiyat/dozları, stok ve ceza mantığı `docs/game-rules.md` ile uyumludur; yeni mekanik eklenmemiştir.

## Kapsamlı sayfa planı

| Faz | Sayfalar / durumlar | Bu setteki kanıt |
|---|---|---|
| Kabuk | Ana, devam eden sipariş, stok/can/makine durumu | home |
| Bakım | Hisset, kumaş seçimi, ürün + hareket, tarif şeridi, risk/yardım | care |
| Operasyon | Hazırla, ayır, açık→koyu yıka, bekleme, kurut, katla | room |
| Katalog | 10 ürün, ürün detayı, raf doldur, bitmiş stok yönlendirmesi | closet |
| Bilgi/sonuç | Leke Kitabı, Bakım Defteri, Tuzaklar, teslim fişi | atlas |
| Sonraki detay | Mağaza, ekipman, ayarlar, reklam/boş/başarısız durumları | sonraki görsel tur |

## Sonraki inceleme

Pastel renk ve çizim yönü onaylıdır. Bu set sayfa yerleşimlerinin incelemesi içindir. Ana ekran, bakım ve dolap yerleşimleri değerlendirildikten sonra kalan sayfalar aynı sistemde ayrıntılandırılır. Godot entegrasyonu ayrı uygulama onayından sonra yapılır.
