# #60 — Araştırma ve görsel can düzeni

Son uygulama/araştırma kaynağı: `f8f642d`. Branch issue/60-life-regeneration,
release/v0.2.0@dafd0df tabanı, upstream yok. Yeni kaynak henüz entegre değildir.

## Son kaynakta gerçek sonuçlar

```sh
python3 tools/run_model_regressions.py --output /tmp/ll-life-visual-models --timeout 300
python3 tools/run_ui_regressions.py --output /tmp/ll-life-visual-native --tests test_life_regeneration_ui.gd test_home_layout_ui.gd test_mobile_header_ui.gd --timeout 600
```

-23/23 model grubu; can sınırları24/0.
- Yeni görsel can168/0,4 senaryo:TR/EN320×568 ve844×390, dar İngilizcede%35 büyütülmüş yazı.
- Ana ekran352/0,5 boyut×TR/EN.
- Mobil başlık1928/0,56 görünüm. Toplam2448/0 native kontrol.

Kalbin içindeki sayı, saat simgesi/yalın geri sayım, yenilenme çubuğu ve dolu
durumunda saat/çubuk olmadan Dolu kontrol edilir. Kalp gerçek pointer ile
açılır; beş yuva, seçili dil ve büyük süre görülür. Panel açıkken gerçek runtime
tiki0→1 yapar, ilk kalp dolar, oynanabilirlik yazısı değişir. Bilgi paneli
cüzdan değiştirmez. Yeni canla doğrudan devam, geç/kapalı olay, aktif sepet
ve diskten yeni sahne kontrolü korunur.

İlk can sınırı testte2 saniyeye çekilir; can doğrudan verilmez. Normal üretim
aralığı1800 saniyedir. Başlangıç teslim/erişim verisi fikstürdür. Otomatik
macOS Godot/InputEvent testidir; insan/telefon kabulü değildir.

## Önceki koşular

`initial-models-summary.json` araştırmanın ilk Canlar başlığında eksik İngilizceyi
yakalayan koşudur; başarı değildir. Düzeltmeden sonra model bütünü geçti.
Ara yazılı görünüm144/0 idi; kullanıcı görsel düzen isteyince değişti. O sonuç
son2448’e eklenmez. Tamamlanmadan bırakılan ara koşu başarı diye sayılmaz.
Önceki050a9e3/989 sonuçları da farklı kaynak olarak kendi klasöründe korunur.

Araştırma: docs/research/mobile-lives-patterns.md. Resmi belgeler5/30 kuralını
doğrular; özel grafik düzen bizim tasarımımızdır. Ayrı etkileşimli kayıt
/tmp/little-laundry-life-pattern-review/progress.json, başlatma:
`tools/preview_life_regeneration.gd -- --pattern-review`. Eski inceleme kaydı
korunur. F8 yalnız QA'da bir canın zaman sınırını geçirir.
