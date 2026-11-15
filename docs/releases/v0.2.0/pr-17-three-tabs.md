# #17 — İşler / Atölye / Kitap ve yalnız altın mağazası

Issue: https://github.com/mervebyrk/LittleLaundry/issues/17
Branch: `issue/17-three-tab-navigation`; upstream yok.
Hedef `release/v0.2.0`; taban `e1ae496` / PR #38. Önceki #17 PR #33 korunur.
Önceki açık zincir → #38 → bu paket. Otomatik merge yok.

## Davranış

- Ana hedefler İşler/Atölye/Kitap; aynı üçlü ana sayfa ve yardımcı ana görünümlerde
  kalır. Çalışma sırasında gizlenir. İşler'den devam eden işe tek dokunuş korunur.
- Atölye Ürünler/Geliştir/Altın Al ayrımını sunar. İlk bölümün açık ürünleri daha
  ilk siparişten görüntülenir; ürün hakları/bedelleri değişmez. Ekipman bölümünün
  mevcut iki teslim kuralı, fiyatlar, kiralama ve kalıcı haklar korunur.
- Ürün→Kitap→Geri ürün detayına, Ayarlar→Geri açan görünüme, altın→Geri Atölye'ye
  veya geldiği işe döner. Açık iş kimliği, bakım adımı ve ücret teklifi değişmez.
- Mağaza yalnız gold_250/gold_700 gösterir; yeni purchase isteği servis katmanında
  da yalnız bu ikisini kabul eder. Yeni ürün rafı/can/karma paket alımı sunulmaz.
  Önceden doğrulanmış eski SKU işlemlerinin fulfillment ve kayıt uyumluluğu korunur.
- Stok/oda UI'sında doğrudan reklamla doz/can teklifi kaldırılır; stok eksiğinde
  altınla paket, malzemesiz raf işi ve ayrı isteğe bağlı altın mağazası kalır.
- Mock mağaza açıkça testtir; listeye sahte TL/dolar fiyatı yazılmaz. Gerçek modda
  yalnız adapter'ın localized_prices verisi okunur; fiyat yokken alım pasiftir.
  Gerçek SDK/altın reklam adaptörü bu pakette uygulanmadı (#13).
- NAV ve Atölye kartları ayrı container tabanlı bileşendedir; mevcut oda sanatı,
  renkler ve yazı tipi kullanılır. Ayrı yeni tema üretilmedi.

## Testler

- Bütün18 model grubu geçti; son yardım metniyle37 genel grup ayrıca tekrar geçti.
- Native macOS/InputEvent yeni gezinme422, ana ekran352, alım/iptal80, ilk ana
  sipariş98 kontrol hatasız.4 boyut ×TR/EN; gerçek sekmeler, ürün/kitap/ayar dönüşü,
  mock iptal/onay, aynı altın cüzdanından ürün alımı, beklenen gerçek fiyat olmadan
  pasiflik ve aktif işin korunması. Gerçek SDK satın alma çağrısı yapılmadı.
- Gerçek para/mağaza sağlayıcısı test edilmedi; mock test gerçek ödeme değildir.
  Otomatik UI testi manuel/fiziksel telefon gözlemi olarak sunulmaz.
- İlk genel koşuda eski iki ana kart ve reklam-doz/gerçek para ürün rafı beklentileri
  ile kullanılmayan çeviriler bulundu. Testler onaylanan yeni ürün kuralına göre
  güncellendi; son koşu hatasız. İlk başarısız koşu başarılı sayılmaz.
- Kanıt: `docs/testing/navigation/`.

## Kalanlar

#18 ortak çalışma ekranı; #14 yeni müşteri işleri; #13 gerçek sağlayıcı/altın
reklamı ve kullanıcı görsel onayı/birleşmiş release kabulü bekler. Genel #17
kapsamı bu bağımlılıklar tamamlanmadan kapatılmaz.

```sh
python3 tools/run_model_regressions.py --output /tmp/ll-navigation-verified-models
python3 tools/run_ui_regressions.py --tests test_mobile_navigation_ui.gd test_home_layout_ui.gd test_purchase_routes_ui.gd test_chapter_ui_playthrough.gd --output /tmp/ll-navigation-native-ui --timeout 600
```
