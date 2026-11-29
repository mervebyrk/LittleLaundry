# 29 Kasım son kaynak teknik kabulü — #14

Üretim ve test GDScript kaynağı `c0852404eb5b3ef590950ac71c33b64f78d2a663`.
Bu koşularda üretim/test GDScript değişmedi. Python sürücü kayıt düzeltmesi:
`run_tests.gd` UI kurduğu için headless model listesinden native UI listesine taşındı.
Model25/25 geçti; ayrı native genel koşu PASS37, exit0. Godot4.6.3/macOS/OpenGL.

Render edilmiş otomatik UI oynanış testleri, gerçek pointer InputEvent:

- `test_sewing_storyboard_ui.gd`: Sewing storyboard UI: 321 checks, 0 failures, 3 cases
- `test_other_job_motion_ui.gd`: Other job motion UI: 268 checks, 0 failures, 9 cases
- `test_packing_geometry_ui.gd`: Packing geometry UI: 753 checks, 0 failures, 4 cases, 12 transfers
- `test_four_customer_jobs_ui.gd`: Four customer jobs UI: 1006 checks, 0 failures, 12 cases
- `test_customer_offers_ui.gd`: Customer offers UI: 392 checks, 0 failures, 8 cases
- `test_paid_care_ui.gd`: Paid care UI: 305 checks, 0 failures, 7 cases
- `test_final_chapter_chain_ui.gd`: Final chapter chain UI: 1453 checks, 0 failures, 10 orders, 16 restarts

Ham loglar ve JSON özetler bu dizindedir. Native testler tek tek çalıştırıldı.
Komut: `Godot --path <issue14-worktree> --script res://tools/<test>`;
genel koşuda ayrıca `--rendering-driver opengl3 --rendering-method gl_compatibility`.
Model sürücüsü: `python3 tools/run_model_regressions.py --output <models>`.
Zamanı kısaltan fixture'lar insan bekleme süresi ölçümü değildir. Görsellerde
320-portre/844-yatay TR/EN ile normal/azaltılmış hareket kapsamı vardır.
Ekteki üç kare ayrıca görsel olarak incelendi; insan beğenisi varsayılmadı.

#14'ün güncel kod/regresyon kabulü tamamdır. Bağımsız görsel insan kabulü #86,
koşullu zorunlu yan hedef/garanti desteği #70 içindedir. Bunlar yapılmış sayılmaz.
Gerçek telefon/ekran okuyucu, gönüllü süre veya mağaza/yayın kabulü yapılmadı.
