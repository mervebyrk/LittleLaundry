# #60 can sistemi — onaylı release birleşimi

23 Kasım 2026. Kullanıcı son sayı hizalamasından sonra “bu geliştirmeleri release
ile birleştir” diyerek açık onay verdi. PR #61 release/v0.2.0'a alındı.

## Gerçek kaynak

- Önceki release: `dafd0dfe9721ccd447f3cc43a5993f097910f426`.
- Onaylı issue başı: `40b3f20061accf47d3843c71000472f47ce8c817`.
- Gerçek merge: `b00b913bea887ee8452c02fc230472ac0d08a351`.
- İki commit'in aynı dosya ağacı: `19efbe614c93eced81ebc7373e1110bcaee05b6a`.

Son test edilen yerleşim (kalp sayısı+4px dahil) aynen entegredir.30 dakikada
1 can,5 üst sınır, yeni boş döngüde150 dakika dolum; geçerli/çevrimdışı zaman
ve eski uzun deadline normalleştirmesi vardır. Kalpte sayı, yanında saat/süre ve
ince dolum çizgisi; tam dolumda Dolu. Dokunarak açılan beş kalpli bilgi paneli
can gelince canlı güncellenir.0 canla bekleme sonrası ilk canla devam açılır;
görülmüş eski fiş yerine sıradaki sepete dönülür. Aktif iş ve gerekli bölüm
duyurusu korunur. Bilgi paneli altın/stok değiştirmez.

Araştırma ve tasarım ayrımı: `docs/research/mobile-lives-patterns.md`.

## Birleşmiş kaynakta çalıştırılanlar

```sh
python3 tools/run_model_regressions.py --output /tmp/ll-life-release-models --timeout 300
python3 tools/run_ui_regressions.py --output /tmp/ll-life-release-native --tests test_life_regeneration_ui.gd test_home_layout_ui.gd test_mobile_header_ui.gd --timeout 600
```

23/23 model grubu geçti; can sınırları24/0. Yeni can native168/0 (4 senaryo),
ana ekran352/0, mobil başlık1928/0 (56 görünüm). Toplam2448/0 native kontrol;
her test0 çıkışıyla tamamlandı. Kanıt dizini `docs/testing/life-release-integration/`.
Önceki f8f642d kaynağının2448/0 sonucu bu koşunun yerine kullanılmaz.

## Sınırlar ve kalanlar

Bunlar gerçek render/InputEvent kullanan otomatik macOS Godot4.6.3 testleridir;
manuel insan veya fiziksel telefon testi değildir. Model30/60/90/120/150-dakika
sınırlarını doğrular. Native testte ilk deadline yalnız2 saniyeye çekilir ve
gerçek runtime tiki beklenir;30 dakika insan bekledi iddiası yoktur. Doğrudan
can verilmeden0→1, ikinci canın kendi30-dakika sayacı, diskten yeni sahne, aynı
ödeme/ana hedef ve geç düğme olayları kontrol edilir. Büyük metin testi test
fontlarına%35 artırımdır; telefonun OS yazı ölçeği testi değildir.

Önceki3da3437 kaynağının altı bölüm1458/0 ve b5c3a02 arka plan591/0 sonuçları
kendi tarihsel raporlarında kalır; yeni kaynakta tekrar yapılmış sayılmaz.
#55 tarihî varyant düzeltmesi ve #58 model araştırması bu birleşime dahil değildir.
Geniş #8/#5/#15 ve gerçek cihaz #46 kabulü ayrıca sürer. Eski189fc01 APK yeni
can kaynaklarını içermez.

Main11f8ef8 ve kullanıcının release-workflow dosyasındaki değişiklik korunur.
Yeni issue/release branch'lerinde upstream yok. Main merge/tag/yayın yapılmadı.
