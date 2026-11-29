# 29 Kasım 2026 — Son teknik release birleşimi

Issue: https://github.com/mervebyrk/LittleLaundry/issues/109
Kullanıcı mevcut release ve atanmış #7/#14/#15 teknik kapsamından sonra hazır
release PR'larının birleşimini onayladı; insan verisi olmadığını belirterek form
ve teknik hazırlık istedi. Main/yayın bu adımda yetkilendirilmedi.

## Gerçek entegrasyon

| PR | Alınan head | Release merge commit |
|---|---|---|
| #65 | `64ee707a7018c86a20df8ac622b4fa3f151ab8d6` | `113e6a713ccfc7a4684d0300f15bb8fc9470a2bb` |
| #66 | `7e81f54b8196903264866f23a247e9bd1c1e14aa` | `cd12797941a6babaff4918740ef10f003351e665` |
| #110 | `cf91766c8ce75d3e9802d00e4e741b5dd0a055cb` | `c8c485cc91c78567e3890248fd771cbda3731f35` |
| #111 | `0eab1cf4bcf111abbf04bd074238ce437bfe76e2` | `715489c8d0bf10012f2864190f32715c596f3c03` |

Gerçek sıra #65 → #110 → #111 → #66. #66 ilk denemede yalnız release README
bölümüyle çakıştı; iki bölüm korundu, güncel release issue branch'ine merge edildi,
head7e81f54 test edilmiş oyun kaynağını korudu. Force push veya kaynak seçip atma yok.
#110 önce #111 alındı; #14 bu iki teknik paketten bağımsızdır.

## Birleşmiş kaynakta regresyon

Birleşmiş release `cd12797941a6babaff4918740ef10f003351e665`; native test kaydı eklenen test kaynağı `9b1944d44189b9ae7eed4359df0d58b69d44a2c3`.
Godot4.6.3/macOS/OpenGL Compatibility. Model25/25, analiz23/23 sentetik test PASS.
Her iki boş gerçek CSV no_human_data/exit2 verdi; insan sonucu veya fiyat kararı yok.

- `run_tests.gd`: PASS: 37 Little Laundry gameplay, economy, timer, teaching, recipe film, life rules, layout, home, motion, reference-design and station checks
- `test_baseline_study_ui.gd`: Baseline study UI: 74 checks, 0 failures, 3 arms; automated fixture validation, no human measurements
- `test_four_customer_jobs_ui.gd`: Four customer jobs UI: 996 checks, 0 failures, 12 cases

UI testleri native tek pencereyle sıralı çalıştı; gerçek pointer InputEvent
kullanılan müşteri işi/kit akışları ile genel37 grupluk koşu ayrı raporlandı.
Komutlar:

~~~sh
python3 tools/run_model_regressions.py --output <combined-models> --timeout 240
python3 tools/run_ui_regressions.py --output <combined-ui> --timeout 1200 --tests run_tests.gd test_baseline_study_ui.gd test_four_customer_jobs_ui.gd
python3 tools/test_analyze_baseline_study.py
~~~

Bu son üç native kontrolün log/özetleri ve model logları
[kanıt dizininde](../../testing/release-final-20261129/source-manifest.json).
Tüm UI kayıt defteri bu tur çalıştırıldı iddiası yoktur. Paket öncesi ayrıca
storyboard321/0, diğer hareket268/0, geometri753/0, teklifler392/0,
bakım305/0 ve **altı bölüm1453/0,10 sipariş,16 yeni sahne/disk dönüşü** geçti.
[Ön birleşim tam kanıtı](../../testing/four-customer-jobs/final-release-candidate-20261129/README.md).
`git diff c085240 9b1944d -- scripts scenes assets project.godot tools/test_final_chapter_chain_ui.gd`
boştur: uzun bölüm koşusunun üretim ve test kaynağı birleşmiş sürümle aynıdır.
Uzun koşu ikinci kez çalıştırılmış gibi gösterilmedi. Son rapor commit'i yalnız
belge/kanıttır; test edilmiş tools/scripts/scenes/assets/project ağaçları korunur.

## Tamamlanan ve açık kalan

- #14 kod/regresyon kapsamı release'e alındı;5-altın sürümlü tek ödeme,
  uygun4 tür, kayıt/askı ve gerçek etkileşim doğrulandı. İnsan görsel kabulü #86,
  zorunlu yan hedef/garanti #70 ayrı ve açık; tamamlandı varsayılmadı.
- #63 rehber düzeltmesi entegre. #7 protokol/form/izole oturum, #15 analiz aracı
  entegre;5–8 gönüllü gözlem/sonuç/denge kararı yok, #7 ve #15 açık kalır.
- Yeni art direction/animasyon ortak dili #67 ve sonraki tasarım işlerinde;
  yeni kozmetik, gerçek reklam/IAP ve çoklu sipariş bu dar teslimde geliştirilmedi.
- Fiziksel Android/iOS, ekran okuyucu/güvenli alan ve yeni mobil build yapılmadı.
  Eski189fc01 QA APK güncel source'u içermez. Masaüstü otomasyonu insan/cihaz kabulü değildir.
- Main11f8ef8 ve origin/main takibi korundu; kullanıcının dirty workflow belgesi
  ve araştırma dosyaları issue commitlerine alınmadı. Yeni branch'lerde upstream yok.
  Main PR #50 taslak, main ile çakışmalı; main merge/tag/yayın yapılmadı.

## İnsan ölçümüne başlama

[Protokol ve boş formlar](../../research/baseline-study-v1/README.md),
[analiz kullanımı](../../research/baseline-study-v1/analysis.md).
Temiz, commit edilmiş tek SHA'yı5–8 kişinin tamamında sabitleyin; önce M,
sonra A/B alıştırmaları ve dengelenmiş A/B ölçümleri. Gerçek ham kayıtlar Git dışı.
Başlatıcı source SHA'yı kaydeder ve eski oturumu üzerine yazmaz.
