# Düğme görünümü — oran ve anlaşılabilirlik

25 Kasım2026 · #14 / PR #66. İlk düzenleme `47b7362`, yatay sınır düzeltmesi `084d9e6`.
Önceki iğne/iplik hareketi korunur. Üç numaralı kutu kaldırıldı; yalnız sıradaki
fiziksel delik çifti ince halkalar/noktalı bağlantıyla işaretlenir. Sabitleme
halkası düğmenin altındadır. Delik aralığı ve iğne uzunluğu düğme yarıçapına
bağlıdır; kumaş dokusu hafifledi, yakın planın dikey boşluğu dengelendi.
Talimat “İşaretli deliklere dokun.” / “Halkaya dokun.”; aşama1/3–3/3.
48×48 görünmez hedefler ve erişilebilir adlar korunur. Altın/kayıt/model değişmedi.

İlk native koşu **320 kontrol,3 hata** verdi. Yatayda alttaki48px dokunma alanı
kumaş sınırını az aşıyordu; ayrıca görüntüde dönüş düğmesi kısmen kırpılıyordu.
Başarısız koşu initial-* dosyalarında saklandı. `084d9e6` düğme merkezini alt
hedefe ayrılan payla sınırlar ve kompakt yüzeyi128px yapar. Dönüş düğmesinin
bütün clip_contents ebeveynlerinin içinde kaldığı testi eklendi.

Final test `test_sewing_storyboard_ui.gd`:320×568 TR,844×390 TR ve390×844 EN.
Gerçek InputEvent ile teklif/kabul/düğme seçimi ve üç dikiş aşaması yürütülür.
Her aşamada hedeflerin yüzey sınırları, çakışmaması, erişilebilir adı, fiziksel
deliklerin düğme içinde kalması, halkanın düğmenin altında olması, geri düğmesinin
tam görünürlüğü ve bir kez5-altın ödeme kontrol edilir. Sunum tween'leri geçici
duraklatılarak0/.22/.48/.72/1 kareleri örneklenir; gerçek zamanlı video değildir.

Sonuç: **Sewing storyboard UI: 325 checks, 0 failures, 3 cases**, çıkış0; kaynak `084d9e6`. Final-summary.json ve ham loglar bu klasördedir. Otomatik macOS Godot4.6.3
render/InputEvent testi; manuel, fiziksel telefon veya insan akıcılık kabulü değildir.
Önceki animasyon/kesinti testleri kendi kaynaklarında kalır; bu sunum düzenlemesinde
bütün model/genel paket tekrar koşulmadı. Son kullanıcı görsel kabulü beklenir.
#14 açık, PR #66 taslak; release/main/tag değiştirilmedi.
