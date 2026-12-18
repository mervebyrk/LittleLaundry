# İki ana siparişin bağımsız modeli ve kayıt sözleşmesi

[GitHub #9](https://github.com/mervebyrk/LittleLaundry/issues/9) ·
`issue/9-independent-order-contexts` → `release/v0.3.4`

Taban `95cfdaed30748fa7b45bd658cccfbc22a4a286ab`.
Model ve kayıt commit'i `b279e57422cf08f4c71b936121eb8a1ae2c13f4a`.
Katalogla birlikte dönüş ve son test commit'i `880c3da69e5c1228816a9210a0641bdae5b0c332`.

## Model sözleşmesi

- `LaundryMainOrderContexts.order_ids(game)` seçili ve bekleyen
  sipariş kimliklerini verir. `order_snapshot(game, id)` sepeti,
  kayıtlı iş adımlarını ve siparişe bağlı fişi değiştirmeden okur.
- `add_standby(game, active_id, seed)` açık istekle ikinci sepeti
  oluşturur. `activate(game, active_id, target_id)` mevcut kimliği
  doğrular ve kayıtlı sepete geçer. Geçiş, üreticiyi veya saati
  ilerletmez. Üçüncü sepete yer açmaz. Normal yeni sipariş seçili
  teslimi değiştirir ve diğer bağlamı korur.
- Kumaş testleri, hazırlık, bakım ve katlama adımları, parça kalitesi,
  sipariş başına can kaybı, teklif ve fiş kendi kimliğiyle korunur.
  Bakiye, stok, can bakiyesi ve yenilenme, edinilen ekipman,
  bölüm ilerlemesi, ödenmiş kimlikler ve kira saati ortak kalır.
- Mevcut makine kuyruğu, yükleri bölümdeki teslim sayacından ayrı
  bir anahtarla bulur. Makine süresi ve kira bitişi aynıdır.
  Seçili siparişin tamamlanan yükü temizlenince diğer yük saklanır.
- `fold_for_order(id, piece, step, direction)` eski ya da yanlış
  sipariş eylemini reddeder. Nihai ödeme ve teslim kimliği aynı
  kayıtta kalır. İki sepetten birinin teslimi bölümü açarsa, daha
  önceki bölüme ait diğer sepet yeni bölümün ana hedefini saydırmaz.

## Kayıt ve kapsam

Tek sipariş v9 olarak yazılmaya devam eder. İkinci bağlamla kayıt
v10 olur. v10'da seçili sepet mevcut ana alanlarda, bekleyen sepet
`extensions.main_order_contexts_v1` içinde saklanır. İkisi de aynı
atomik dosya ve ortak ödeme geçmişini kullanır. v9 okuyucusu v10'u
gelecek sürüm olarak korur ve eski yedeğe sessizce dönmez.

#6 kayıt ve göç altyapısı tabanda. Bu teslim model ve kayıt API'sini
kapsar. Sipariş seçme ve aralarında oynama ekranı #105, yeni kuyruk
ve kapasite #95, stok rezervi #71 ve denge ölçümü #107 kapsamındadır.

## Doğrulama

| Koşu | Sonuç |
|---|---|
| `tools/test_main_order_contexts.gd` | Son modelde 71 kontrol, 0 hata |
| `tools/test_order_context_older_reader.gd` | Taban v9 okuyucusu v10 dosyası ve yedeğini korudu |
| `tools/test_save_migration.gd` | 308 kayıt, göç ve kurtarma kontrolü geçti |
| `tools/test_chapter_delivery.gd` | Ana teslim ve bölüm ilerlemesi geçti |
| `tools/test_chapter_orders.gd` | 200 tohumda 2.048 garantili sipariş geçti |
| `tools/test_customer_offers.gd` | 258 teklif kontrolü, 0 hata |
| `tools/test_four_customer_jobs.gd` | 19.334 kontrol, 0 hata |
| `tools/run_tests.gd` | 37 genel regresyon grubu geçti |
| `tools/test_recovery_ui.gd` | Mevcut tek sipariş için TR/EN gerçek fare girdisiyle 72 kontrol, 0 hata |

Modelde iki sepet gerçek bakım, ayırma, yıkama, kurutma ve katlama
eylemleriyle tamamlandı. İkisi yıkanırken ve ikisi ödendikten sonra
dosya yeniden açıldı. Eski yıkama yükü, süre ve kira sahibiyle
taşındı. İlk regresyon koşuları 67 model kontrolü bulunan
uygulamada, son 71 kontrol ve önceki okuyucu testi son modelde
çalıştırıldı. Native arayüz koşusu mevcut tek sipariş içindir.

Önceki okuyucu deneyi, testin yazdığı `both-washing.json` dosyası ve
`95cfdae` kaynaklarıyla çalışır. Eski proje için `--path` seçilir ve
`--script` ile bu PR'daki okuyucu testinin mutlak yolu, `--`
sonrasında v10 fikstürünün mutlak yolu verilir.

## Birleşim önizlemesi

On açık sürüm dalıyla ikili birleşim temiz. Üç bekleyen PR ortak
satırlara dokunuyor. Her çözüm ayrı geçici kopyada denendi.
Her kopyada 71 model kontrolü, #70 kopyasında ek olarak 69 paketleme
kontrolü geçti.

| Açık PR | Geçici kopyada doğrulanan çözüm |
|---|---|
| #153 / #148 | İstasyonun yıkama süresi hesaplaması ve siparişe ait makine anahtarı birlikte kullanılır. |
| #156 / #150 | Sepet sahnesinin çalışan yük filtresi, seçili siparişin makine anahtarıyla çalışır. |
| #162 / #70 | Kayıt okuma hem sağlanan bölüm kataloğunu hem de seçime özgü saat davranışını korur. |

Önizlemeler sürüm ve issue dallarını değiştirmez. Toplu release
regresyonu, onaylı birleştirmelerin ardından yapılır.
