# #3 — İlk release için ortak sipariş/defter/ürün erişimi ve bölüm zinciri

Issue: https://github.com/mervebyrk/LittleLaundry/issues/3
PR: https://github.com/mervebyrk/LittleLaundry/pull/35
Uygulama commit: `1cc6456`.
Branch: `issue/3-release-order-access`; upstream yok.
Hedef: `release/v0.2.0`; çalışma tabanı `874fc8b` / açık PR #34.
Önceki üretici PR #22 korunur; bu paket bağımlı devamıdır. Sıra: önceki açık
PR zinciri → #33 → #34 → bu PR. Release/main'e otomatik merge yok.

## Davranış

Uygun içerik sorgusu bölüm motoruna taşındı. Sipariş üreticisi, tarif defteri,
giysi kartları, ürün seçenekleri ve satın alma kapıları aynı kaynaktan okur.
Kalıcı tarif hakkı, gereken giysi/ürün erişimi olmadan üreticiye veya deftere
sızmaz. Geçici stok/altın eksikliği içeriği kilitlemez veya zorunlu hedefi silmez.

Mevcut hedef garantisi, aynı seed/sepet, aktif iş snapshot'ı ve sıralı teslim
mantığı korunur. Ücretler, bölüm adetleri, yeni yan işler veya para birimi eklenmez.

## Model doğrulaması

- `test_shared_order_access.gd`:199 kontrol /0 hata. Altı bölüm, üretici/satın alma
  eşliği, sıfır stok/bakiye, kısmi ve tam kalıcı haklar, dışarıdan listeyi değiştirmenin
  gerçek erişimi değiştirmemesi.
- Bütün16 model grubu geçti:63 katalog sözleşme kontrolü,200 seed/2048 sipariş,
  gerçek bakım/teslim ile altı bölüm,308 kayıt kontrolü, başlangıç ekonomisi,
  stok kurtarması, maliyet/ödül ve tekrar simülasyonları dahil.
- Bu model kanıtı render edilmiş arayüz testi olarak sunulmaz.

## Native oynanış testi

`test_release_chain_ui.gd` yeni oyuncunun bütün bölüm zincirini390×844 native
macOS penceresinde gerçek pointer olaylarıyla oynar. Malzemeler yalnız işlerden
kazanılan altınla gerçek malzeme ekranından alınır. Reklam/IAP, stok/altın ekleme,
faz atlama veya debug hedef tamamlama kullanılmaz. Yalnız animasyon süresi ve
makine test süresi kısaltılır (`duration_scale=0.1`, `dev_wash_seconds=1`).
Gerçek15 saniyelik ilk yıkama ve kayıt devamı ayrı98 kontrollü önceki native testte
çalıştırıldı; bu hızlı zincir gerçek180 saniyelik yük bekleme ölçümü değildir.

İlk test denemelerinde başlangıç yerleşimi ve tarif tanıtımı modalı nedeniyle
otomasyon yarışı bulundu; test gerçek tanıtımı kapatıp ekranın yerleşmesini bekler.
Başarısız koşular başarılı sayılmaz. Her başarılı teslimde ayrı test kaydı ve ekran
görüntüsü alınır. Kullanıcının kişisel kayıt dosyası preview modunda korunur.

## Kapsam sınırı

İlk release zorunlu hedefleri ana siparişlerle sınırlıdır. Paketleme/düğme/ütü,
dört tür ortak müşteri teklifi ve bunlara ait kabul/red/garantili yan iş hedefleri
#8/#14 ile sonraki sürüme bırakıldı. Yeni ana sipariş teklif/kabul arayüzü eklenmedi;
mevcut işe ara verme/ana ekrana dönüş ve kayıt devamı korunur. #5/#15/#19 ortak
ekonomi/ödül ve birleşmiş release kabulü ayrıca açık; geniş #3 issue'su otomatik
kapatılmaz. Fiziksel telefon ve manuel oyuncu testi yapılmış sayılmaz.

Yeniden üretim:

```sh
python3 tools/run_model_regressions.py --output /tmp/ll-shared-access-models
python3 tools/run_ui_regressions.py --tests test_release_chain_ui.gd test_notebook_ui.gd test_gold_materials_ui.gd --output /tmp/ll-release-acceptance-ui --timeout 1200
```

## Son native sonuç

- Altı bölüm,10 sipariş: **903 kontrol /0 hata**. Altın/ürün yalnız gerçek iş
  geliri ve gerçek malzeme düğmeleriyle; her teslimde can5, borç yok, reklam/IAP yok.
- Tarif defteri: **87 UI/katalog/kayıt kontrolü**, hatasız.
- Malzeme alımı ve gerçek doz kullanımı: **66 kontrol /0 hata**.
- Kanıt/JSON sonuçlar: `docs/testing/order-release/`. Görsel incelemede sonuç
  altını, bölüm durumu ve devam eylemi ayrı, okunaklı alanlarda göründü.
