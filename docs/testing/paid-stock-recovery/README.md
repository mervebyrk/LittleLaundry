# Ücretli bakım stok kurtarması — 23 Kasım 2026

Üretim/test kaynağı: `39f792baf9d1b8a6eb0734edbfc22e2c1be50673`.
Taban: `7336330`; PR hedefi `release/v0.2.0`. Henüz entegre değildir.

## Model

```sh
python3 tools/run_model_regressions.py --output /tmp/ll-paid-stock-models --timeout 240
```

22/22 grup geçti. Yeni stok kurtarma modeli483/0; eski raf modeli165/0.
`models/summary.json` tüm grupların çıkışını/hata listesini içerir; seçilmiş ham
çıktılar aynı dizindedir. Tam yerel loglar `/tmp/ll-paid-stock-models/`.

Yeni model: taze/kurumuş kahve ve sabit şarapta sıfır can/stok/altın; gerçek raf
parçaları ve beş-altın ödeme; bütün paket bütçesinde durma; gerçek satın alma ve
ücretli tarif; JSON kayıt/göç; müşteri/adım/sabit ücret korunması; ana rezerviyle
paketleri paylaşma; makine bitişi; müşteri iptali/ek altın sonrası yalnız başlamış
rafı bitirme; hatalı kimlik ve korumalı kayıt.

## Mevcut akışların native regresyonu

Gerçek Godot/InputEvent ile ana raf akışı214/0; ücretli bakım305/0,7 senaryo.
TR/EN,320×568 ve844×390; ek390×844 varyantlar. Kanıt `native/compatibility-summary.json`
ve iki ham çıktıdır. Native testler aynı anda çalıştırılmadı.

## Yeni kurtarma zincirinin final native koşusu

```sh
python3 tools/run_ui_regressions.py --output /tmp/ll-paid-stock-native-final --tests test_paid_stock_recovery_ui.gd --timeout 420
```

264/0,3 senaryo geçti. TR320×568 kurumuş kahve50-altın paket bütçesi; EN844×390
taze kahve20-altın bütçe; TR390×844 yarım bakımda makine bitişi ve sonraki yıkamaya
dönüş. Sıfır altın/stok/can, devre dışı reklam/mağaza sağlayıcıları; diskten yeni
sahneye dönüş; yanlış raf, geç eski satın alma olayı, bütçede durma, gerçek paket,
gerçek doz ve tek ödeme kontrol edildi. Ana hedef/kalite/can/kimlik korunur.

Yarım işte önce bir gliserin dozu gerçekten kullanılır; kalan sabun QA stok kaybıyla
sıfırlanır. Raf yapılırken gerçek saat tikinde makine biter. Raf kazancıyla20-altın
sabun alınır; makine yokken bakım girdisi açılmaz. Sonraki test sepetinin gerçek
program düğmeleriyle aynı müşteri/adım sürer ve16 altın bir kez ödenir; ilk doz
tekrarlanmaz. `native/summary.json`, ham çıktı ve seçilmiş ekran görüntüleri kanıttır.

Toplam final native kontrol:264+214+305=783; hata0. Testler sıralı çalıştırıldı.

## İlk başarısız koşular

`initial/` içindeki kanıtlar başarı değildir:

- GDScript'te dinamik GameState çağrılarının Dictionary tipleri ve test yolunun
  String tipi açıkça verilmemişti. Native derleme bunu yakaladı. Aynı hata iki
  model grubunda da görüldü; takılı wash testi yalnız kendi PID'siyle durduruldu.
  Düzeltilen kaynak üzerinde bütün22 model yeniden geçti.
- İlk zor tarif denemesinde test erişimi yalnız `chapters` belleğine yazılmıştı;
  gerçek kalıcı erişim kaydına yazılmayınca yeni sahnede ürün kilitli kaldı.
  Test fikstürünün `permanent_unlocks` verisi düzeltildi. Üretim kilidi gevşetilmedi.
- İlk native yarım iş fikstürü eksik ikinci ürünü, sıradaki adım henüz malzeme
  istemeyen hareketken bekletti. Bakım doğru biçimde harekete izin veriyordu;
  kurtarma düğmesini o anda aramak yanlış testti. Test gerçek ikinci ürün adımına
  kadar ilerletilip orada stok kaybı uygular. İlk226/6 sonucu final değildir.

## Test sınırları

Otomatik native Godot / InputEvent testidir; manuel veya fiziksel cihaz testi
değildir. Testler ayrı preview sahneleri/disk dosyaları kullanır. Erişim, ilk stok,
sepet ve uzun ilk makine süresi fikstürdür; sonraki altın/paket/dozlar gerçek oyun
metotları ve native UI girdileriyle oluşur. Sonraki test yıkamasının kurulması
kazanılmış ana teslim veya bölüm ilerlemesi olarak sunulmaz.
