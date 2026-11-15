# #5 — Bütün ürün alımlarında sepet kimliği ve korumalı kayıt sınırı

Issue: https://github.com/mervebyrk/LittleLaundry/issues/5
PR: https://github.com/mervebyrk/LittleLaundry/pull/36
Uygulama commit: `78b9e46`.
Branch: `issue/5-safe-material-purchases`; upstream yok.
Hedef: `release/v0.2.0`; çalışma tabanı `e7bdc38` / PR #35.
Önceki #5 PR #27 korunur. Bu devam paketi #35 ve önceki açık PR zincirine bağımlıdır;
release/main'e otomatik merge yapılmaz.

## Sorun ve davranış

Malzeme planı eski sepetten kalmış alım olayını engelliyordu; bakım stok ekranı,
dolap ve defter ürün detayındaki alım düğmeleri yalnız ürün kimliğine bağlıydı.
Geç kalan olay yeni sepetin altınını harcayabiliyordu. Korumalı/gelecek sürümlü
kayıt için satın alma katmanında ayrıca salt-okunur koruması yoktu.

- `buy_product` UI kaynaklı alımlarda beklenen sepet kimliğini doğrular; eski kimlik
  ve korumalı kayıt herhangi bir para/stok/ilerleme değişimi veya render sinyali
  oluşturmadan reddedilir. Eski bir argümanlı model/araç çağrıları uyumludur;
  korumalı kayıt kontrolü bütün çağrılarda zorunludur.
- Bakım, dolap, defter ve malzeme planı aynı satın alma sınırını kullanır.
- UI alımı kaynak düğmeye zayıf referansla bağlıdır: kapanmış panel, kaldırılmış
  düğme veya işlenmiş/pasif düğme aynı sepette de geç kalan alımı çalıştıramaz.
  Başlatılan düğme anında pasifleştirilir; yeni gösterilen paket teklifi ayrı alımdır.
- Korumalı kayıtta ilgili alım düğmeleri de pasiftir. Pasif düğmenin sıradaki
  olayı oyun katmanını aşamaz; eski defter alımı yeni sepette pencere açamaz.
- Tam paket kapasiteye sığmalı ve bütün fiyat karşılanmalıdır. Kısmi paket,
  borç, başarısız işlem kesintisi veya iptalde kullanılmış doz iadesi eklenmedi.
- Fiyatlar, ödüller, paket miktarları ve kişisel kayıt şeması değişmedi.

## Ana malzeme rezervi — ilk release sınırı

İlk release tek ana sepet içerir. Ana bakım sürerken malzemeli yan iş oyun
katmanında çalışmaz; çorap ve raf işleri malzeme tüketmez. Malzemeli eski yan iş
sadece ana bakım tamamlanıp yıkamaya geçilince açılır; o sırada ana bakım rezervi
bitmiştir. Bu sınır feel/formula/prepare durumlarında zorlanarak test edildi.
Gelecekteki çoklu sipariş rezerv defteri veya dört tür ortak yan iş sistemi
uygulanmış gibi gösterilmez; #8/#9/#14 kapsamındadır.

## Doğrulama

- `test_material_purchase_contract.gd`:74 kontrol /0 hata. On ürün için tam
  kapasite/tam bakiye, bir doz taşma, bir altın eksikliği, eski sepet ve korumalı
  kayıt; paket kaydı, gerçek doz, iptal sonrası stok ve bakiye; gerçek gelecek
  sürüm dosyasının yüklenmesi ve byte-for-byte korunması.
- Bütün17 model grubu geçti; başlangıç ekonomisi ve altı bölümün gerçek model
  teslimleri, sıfır kaynak kurtarması,308 kayıt ve37 genel regresyon dahil.
- Native/InputEvent testleri odaklı ürün detay fixture'larıyla yapılır. Bakım ve
  dolap yolları gerçek gezinme/tıklama kullanır; defter ürün detayının açılması
  fixture'dır, alım gerçek pointer'dır. Eski callback ayrıca doğrudan enjekte edilir.
  Kapanmış görünüm ve yeni sepet durumları ayrıca fixture olarak hazırlanır;
  malzeme planı iptali gerçek kapat düğmesiyle de denenir.
  Bu, bütün yeni mağaza gezinmesinin veya manuel oyuncu testinin tamamlandığı iddiası değildir.
- İlk native denemede hazırlık verisinin tipli dizi ataması yanlıştı; sonra dolabın
  son detayı korumasına uymayan test beklentisi bulundu. Testler düzeltildi;
  başarısız koşular başarılı sayılmaz. Fiziksel telefon testi yapılmadı.

## Kalanlar

#13 reklam/IAP karşılığının yalnız altın olması, #15/#19 nihai ödül/sözleşme,
#8/#9/#14 çoklu iş rezervi ve kullanıcı onaylı birleşmiş release kabulü açık.
Geniş #5 issue'su kapatılmaz. Birleştirme sırası önceki zincir → #35 → bu paket.

```sh
python3 tools/run_model_regressions.py --output /tmp/ll-safe-purchase-models
python3 tools/run_ui_regressions.py --tests test_purchase_routes_ui.gd test_stale_material_purchase_ui.gd test_gold_materials_ui.gd test_notebook_ui.gd --output /tmp/ll-safe-purchase-ui-final
```

## Son native sonuçlar

- Üç alım yolu TR/EN:74 kontrol /0 hata.
- Malzeme planı eski sepet ve aynı sepette kapatma/iptal:28 kontrol /0 hata.
- Malzeme planından alım ve gerçek doz:66 kontrol /0 hata.
- Sıfır kaynak raf işi→altın→paket→ana bakım:214 kontrol /0 hata.
- Defter:87 UI/katalog/kayıt kontrolü, hatasız.
- Kaynak düğme koruması sonrasında37 genel regresyon grubu ayrıca tekrar geçti.
- JSON sonuçlar ve örnek ekranlar: `docs/testing/material-purchases/`.

```sh
python3 tools/run_ui_regressions.py --tests test_purchase_routes_ui.gd test_stale_material_purchase_ui.gd test_gold_materials_ui.gd test_supply_sort_ui.gd test_notebook_ui.gd --output /tmp/ll-safe-purchase-complete-ui
```
