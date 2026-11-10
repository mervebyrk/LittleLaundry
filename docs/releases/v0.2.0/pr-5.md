# PR paketi — #5 malzeme erişimi ve sipariş maliyeti

Issue: https://github.com/mervebyrk/LittleLaundry/issues/5
Branch: `issue/5-gold-stock-economy` → `release/v0.2.0`; upstream yok.
Taban: #25 / `issue/16-chapter-map` / `54dc784`.
Birleşim sırası: #21 → #22 → #23 → #24 → #25 → bu paket.
PR taslak kalır; release/main otomatik birleştirilmez.

## Kapsam

Satın almanın oyun kuralı bölüm erişimini de denetler. Kilitli veya bilinmeyen
ürün, yetersiz altın ve dolu raf işlemleri altın/stoğu değiştirmez. Eski kayıtların
korunmuş ürün hakları bölüm motorundan okunur.

Siparişin kalan gerçek tarif adımlarından ürün ihtiyacı çıkarılır. Boş ürün adımı
sayılmaz; kullanılmış doz yeniden istenmez. Eksik dozlar tam ürün paketlerine
yuvarlanır. Kasada ödenecek altın ile kullanılan dozların kesirli değeri ayrı tutulur.
Stok bittiğinde mevcut bakım ekranında eksik dozlar ve tam paket altını kısa bir
özet olarak gösterilir. Türkçe ve İngilizce metin aynı veriyi kullanır.
Hesap mevcut işi değiştirmez ve yeni kayıt alanı gerektirmez.

## Açık kapsam

Bu paket #5'in tamamı değildir; issue açık kalır. Sıfır altın/stok/can ve çevrimdışı
koşullarda sınırsız erişilebilir malzemesiz işten altın kazanma döngüsü, yeni oyuncu
başlangıç seti, bölüm bazlı gelir/gider simülasyonu ve net yan iş getirisi henüz
bu pakette tamamlanmadı. Reklam/IAP sağlayıcılarının yalnız altın ödülüne taşınması
#13 ile, dört ek iş #14 ve nihai ödül dengesi #15 ile birlikte doğrulanmalıdır.
Mevcut doğrudan doz/can ödülleri yeni altın sistemi tamamlandı diye sunulmaz.

## Doğrulama

- `tools/test_gold_materials.gd`: 151 kontrol geçti; altı bölüm/on ürün erişimi,
  kilitli/bilinmeyen/yetersiz/dolu raf satın alımı, eski haklar, tüm tariflerin doz
  ve paket maliyeti, tek adımlı tarif, kullanılmış doz, çoklu paket ve kayıt sonrası hesap.
- `tools/run_tests.gd`: 37 regresyon grubu geçti. Mevcut raf testleri açıkça eski
  ürün hakkı olan oyuncu fixture'ıyla çalışır; yeni erişim kuralları ayrı test edilir.
- `tools/test_chapter_ui_playthrough.gd`: gerçek macOS penceresinde 77 pointer
  kontrolü geçti; ilk sipariş bakım/yıkama/kurutma/katlama, 30 altın ödeme,
  yeni bölüm, diskten devam ve eski kayıt uyarıları.

Testlerde kişisel kayıt kullanılmaz. Fiziksel telefon testi yapılmadı.
İlk sandbox denemesi log dizinine yazamadığı için çöktü; headless kontroller `/tmp`
loguyla, kayıt ve render kontrolleri yetkili native çalıştırmayla tekrar doğrulandı.


- `tools/test_gold_materials_ui.gd`: gerçek macOS penceresinde 18 kontrol geçti;
  TR/EN açık boş stok fixture'ı, iki eksik paketin 50 altın özeti ve pointer ile
  30 altın karşılığı dört doz satın alımı. Tüketim bu fixture testinde denenmez;
  tam ilk sipariş oynanışı ayrı testtir. Ekranlar `/tmp/ll-gold-materials-ui/`.
