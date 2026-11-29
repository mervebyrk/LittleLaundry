# Bölüm hedeflerine göre sipariş üretimi — #3

`generate_for_chapter` gerçek GameState sipariş başlangıcında kullanılır. #2 motoru
hangi hedefin eksik olduğunu söyler; üretici bu hedefi karşılayan erişilebilir tarifi
öncelikli seçer. Sipariş sayısı yeni bölüm içeriği açmaz. Aynı bölüm/hedef, seed, bakım
geçmişi ve katalog aynı sepeti verir.

`eligible_content` giysi, tarif ve ürünlerin ortak erişim sorgusudur. Katalogda gereken
ürün veya giysi bu bölümde yoksa tarif uygun sayılmaz. Mevcut stok/bakiye geçici
olduğundan hedefi havuzdan silmez; sıfır kaynak kurtarma yolu #5/#8'de ele alınır.
Katalog önkoşulları #2 doğrulamasında denetlenir. Mevcut katalogda zorunlu ekipman yoktur.

## İçerik ve zorluk

- Eksik hedefin uygun işi her yeni ana siparişte garanti edilir; reset/reload şansa
  bağlı hedef atlama yolu değildir. Tamamlanan bütün hedefler sonrası serbest tekrar
  havuzu az temizlenen lekelere ağırlık verir.
- Sepet üst hedefleri bölümlere göre 1/2/3/3/4/5 parçadır. Yeni tarif içeren işte
  yalnız bir yeni tarif vardır; ileri bölümlerde ek lekeler yalnız önceden temizlenen
  tariflerden seçilir (en fazla 2/3 leke). Yeni kumaş dolgu yoluyla sızdırılmaz.
- Üç kumaş hedefinde gerekli farklı kumaşlar açık katalogdan güvenli biçimde eklenir.
- Mevcut tarif filmi, ücretsiz defter ve kumaş tanıma akışı korunur. Öğrenme yıkamaları
  tamamlanan ilk üç siparişte 15/45/90 gerçek saniyedir; içerik kilidi değildir.
  Assist iki düşük kaliteli sonuçtan sonra yardımı açar; hedef uygunluğunu değiştirmez.
- Ürün seçenekleri açık ürünlerle sınırlanır; ileri hata seçenekleri artık üretim
  siparişlerinde bölüm indeksine bağlıdır. Elle kurulmuş test/legacy sepetleri ayrı kalır.

## Aktif sipariş ve kayıt

Üretici yalnız yeni sipariş başlarken çağrılır. Bölüm açılması masadaki sepeti değiştirmez.
`order_chapter_id` ve `order_objective_id` sepet/seed/job_id ile kayıt edilir; yüklemede
sepet yeniden üretilmez. Yeni kayıt devamı test edildi; eski haklar ve dayanıklı disk
geçişi #6'nın kapsamıdır. Dört yeni yan iş #8/#14'te kalır; ana hedeflere rastgele sayılmaz.

## Geliştirici araçları

Eski “aşamaya atla” yeni üreticiyle yanlış çalışacağından gerçek bölüm kataloğuna
bağlandı. Bölüme atlama açık işi açıkça yeniler; tek hedef tamamlama aktif sipariş
kimliğini ve altını değiştirmez. Yeni ilerleme mutasyonları debug build kontrolüyle
korunur; üretim tamamlanma olaylarının yerine kullanılmaz.

## Testler ve açık bağımlılıklar

- `test_chapter_orders.gd`: 200 seed, bütün hedef zincirleri, erişim, deterministik
  sepet, iptal/reset, aktif sepet değişmezliği, JSON devam ve geliştirici işlemleri.
- `test_chapter_delivery.gd`: gerçek bakım/teslim işlemleriyle altı bölüm.
- `test_chapter_ui_playthrough.gd`: görünür macOS Godot penceresinde ilk sipariş,
  yeni bölüm, ardından garantili yağ hedefi; otomatik gerçek fare girdileri.
- `run_tests.gd`: 37 regresyon grubu. Eski sayıya göre ikinci/üçüncü sipariş
  beklentileri, bölümün yalnız gerçek hedeflerle açılmasını doğrulayacak şekilde güncellendi.

#5/#8 sıfır kaynakta reklamsız kazanma/ürün alma yolu; #6 eski kayıt göçü; #14 yeni
küçük iş altyapısı ayrıca açık. Bu bağımlılıklar tamamlanmadan “bütün oyuncular sıfır
kaynakla tüm sistemi tamamlayabilir” kabulü geçti sayılmaz. Aynı kapsam için yeni
issue açılmadı. Detaylı bölüm haritası #16 ve kapsamlı sonuç sunumu #19'da kalır.
