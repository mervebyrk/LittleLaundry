# Little Laundry

Little Laundry, çamaşır bakımını küçük dokunsal bulmacalara dönüştüren, dikey mobil ekran için tasarlanmış bir Godot oyun prototipidir.

## Oynanabilir ilk dilim

Mevcut prototip şu akışı baştan sona oynatır:

1. Sekiz farklı leke için iki ürün ve iki kumaş hareketini doğru sırayla uygulama
2. Kıyafeti yıkamaya hazırlamak için ters çevirme
3. Beş parçayı Beyazlar, Renkliler ve Koyular sepetlerine ayırma
4. Sepetleri açıktan koyuya seçip yükün içeriğine uygun Normal veya Hassas programda yıkama
5. Kumaşa göre ipe asma veya düz serme yöntemiyle kurutma
6. Yönlü sürükleme hareketleriyle kuruyan parçaları katlama
7. Parça bazlı teslim fişi ve ödeme

Yanlış karışımlar doz harcar; yanlış sepet ve yıkama sırası kalp düşürür. Oyun kuralları `little_laundry_oyun_akisi.docx` belgesindeki güncel tasarımdan alınmıştır.

Meta ilerleme de kullanılabilir durumdadır:

- Çözülen lekelerin formüllerini saklayan Leke Atlası
- Teslimden sonra kahve, şarap, çim, yağ, mürekkep, çamur, ter sarısı ve pas arasında ilerleyen sipariş rotasyonu
- On ürünün paket fiyatı, doz miktarı ve iki paketlik raf sınırıyla Temizlik Dolabı
- Altın, ürün stokları ve keşfedilmiş lekeler için yerel JSON kayıt sistemi

## Responsive arayüz

- 320×568 küçük telefonlardan tablet ve yatay masaüstü pencerelerine kadar akışkan içerik genişliği
- Tabletlerde okunabilirliği koruyan 680 px oynanış sütunu sınırı
- Kısa ekranlarda kaydırılabilir içerik ve sıkıştırılmış boşluklar
- Mobil güvenli alan (çentik ve ana ekran göstergesi) payları
- Tam ekranı oran bozmadan dolduran, kırpılabilir arka plan katmanı
- Ayırma ekranında sürükle-bırak ve dokunma ile çalışan hibrit giriş
- Katlamada sürükleme hareketi ve erişilebilir dokunma alternatifi
- Doğru/yanlış hamleler için prosedürel ses, panel animasyonu ve mobil haptik
- Teslim tamamlandığında kod tabanlı konfeti efekti

İlk üretilen oyun görselleri `assets/generated/` klasöründedir. Görsel yön ve üretim notları `docs/visual-direction.md` dosyasında tutulur.

## Çalıştırma

Godot 4.6 ile `project.godot` dosyasını açın veya:

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path .
```

## Test

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tools/run_tests.gd
```

## Sonraki adımlar

- Ürün seçim ikonları, leke katmanları ve teslim assetlerini üretmek
- Kurutma ve katlama animasyonlarını geliştirmek
- Ses ayarları ve sessize alma seçeneği eklemek
- Çamaşır Odası geliştirmeleri
- Mobil export profilleri
