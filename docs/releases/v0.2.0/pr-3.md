# PR paketi — #3 garantili sipariş üretimi

Issue: https://github.com/mervebyrk/LittleLaundry/issues/3  
Branch: `issue/3-order-generation` → `release/v0.2.0`  
Bağımlılık: #2 / PR #21 (`issue/2-chapter-progression`) önce alınmalıdır.  
Upstream: yok.

## Kapsam

Sipariş üretimi artık tamamlanan sipariş sayısına göre içerik açmaz. Bölüm reducer'ının
mevcut ilk eksik hedefi seçilir ve o hedefle aynı parçaya bağlanan, açık ürünlerle
çözülebilen bir tarif üretilir. Grup/program/kurutma/çok-kumaş hedeflerinde gereken
kıyafet sepetin içine eklenir. Yalnız açılmış tarif ve kıyafetler kullanılır; altın,
reklam, IAP veya geçici stok zorunlu hedef yerine geçmez.

Debug derlemelerinde bölüm atlama ve tek hedef tamamlama araçları da gerçek reducer
üzerinden çalışır. Aktif siparişi, altını veya sipariş kimliğini değiştirmezler.

## Değişiklikler

- `scripts/order_generator.gd`: uygun içerik sınırı ve deterministik hedef siparişi.
- `scripts/game_state.gd`, `scripts/save_data.gd`: aktif siparişin hedef/bölüm kimliği
  ve açık ürün filtreleri.
- `scripts/chapter_progression.gd`, `scripts/dev_tools.gd`, `scripts/main.gd`: debug
  hedef/bölüm araçları (debug build ile sınırlı).
- `tools/test_chapter_orders.gd`: 200 tohum, 2.048 üretim, gerçek teslim, kayıt ve
  debug araç testi.
- `tools/test_chapter_ui_playthrough.gd`: ilk teslim sonrası üretilen yağ hedefini
  gerçek fare girdileriyle ve ekran görüntüsüyle doğrular.

## Gerçek test sonuçları

- `tools/test_chapter_orders.gd`: **PASS** — `2.048` garantili sipariş, 200 tohum.
- `tools/test_chapter_progression.gd`: önceki #2 temel reducer testi **PASS**.
- `tools/test_chapter_delivery.gd`: önceki #2 gerçek bakım/teslim testi **PASS**.
- `tools/run_tests.gd`: **engel**. Headless süreç UI aşamasında macOS font erişiminden
  sonra sonuç vermeden sonlandı; PASS sayılmadı.
- Görünür Godot/UI akışı: **engel**. `/Applications/Godot.app/... --script`
  görünür pencere açmadan `134` ile sonlandı. Bu nedenle yeni ekran görüntüsü ve
  otomatik UI oynanış sonucu yok; başarılı test olarak raporlanmaz.

## Kalanlar

GitHub CLI kimliği geçersiz, doğrudan GitHub API isteği DNS hatası verdi. Bu yüzden
#3 kapsamı/tekrar issue taraması, branch push, açık PR, issue atama/gövde güncellemesi
ve kapanış yapılamadı. Issue açık kalır. #6 kayıt göçü/kesintide güvenli yazım ayrı
bağımlılıktır; #16 harita ve #19 sonuç ekranı bu pakette yoktur. Otomatik merge yoktur.
