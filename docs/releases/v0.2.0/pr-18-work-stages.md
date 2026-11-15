# #18 — Üç çalışma aşaması ve hazırlık kaydı

Issue: https://github.com/mervebyrk/LittleLaundry/issues/18
PR: https://github.com/mervebyrk/LittleLaundry/pull/40
Branch: `issue/18-three-stage-workflow`; upstream yok. Kod commit: `99d153e`.
Hedef: `release/v0.2.0`; taban `338f92b` / PR #39.
Bağımlılık sırası: önceki açık zincir → #39 → bu paket. Otomatik merge yok.

## Yapılanlar

- Sekiz küçük nokta yerine Bakım / Makine / Teslim etiketleri. Bakım mevcut
  feel/formula/prepare/sort; Makine wash; Teslim dry/fold/delivery durumlarından
  türetilir. Yeni bir ilerleme sayacı, para veya ödül kuralı eklenmez.
- Sonuç kartında tekrar eden aşama satırı gizli kalır.
- Hazırlığın tamamlanan ardışık adımları kayıt uzantısında sipariş kimliği ve
  leke indeksine bağlı saklanır. Yeniden açınca sıradaki adım görünür. Eski kayıtta
  kanıt yoksa hazırlık baştan başlar; başka siparişin ilerlemesi aktarılmaz.
- Kaldırılmış hazırlık düğmesinin aynı adımı tekrar işlemesi reddedilir; son flip
  gerçek GameState geçişini kullanır. Ara adım değişikliği mevcut autosave
  sinyaline bağlanır. Ana kayıt sürümü değişmez.
- Kısa ekranlarda başlık/boşluk/ana düğme sıkıştırılır; dokunma hedefi en az44px.

## Test ve kanıt

- Aşama/gerçek tıklama/kayıt-yükleme: dört boyut × TR/EN,392 kontrol/0 hata.
- İlk siparişin sekiz fazlı gerçek InputEvent oynanışı:98 kontrol/0 hata.
-17 model grubu geçti; yerleşim düzeltmesinden sonra genel37 grup ayrıca geçti.
  `models.json` genel grubun son tekrarını içerir; ayrı log korunur.
- Son genel kontrolde yatay844×390 panel sınırı doğrulandı. Son4px padding
  azaltması genel Control sınırları testinde kontrol edildi; native aşama koşusu
  bir önceki padding ile392 kontrol geçti.

`docs/testing/work-stages/` sonuçları ve render edilmiş ekran görüntülerini içerir.
Gerçek InputEvent kullanılan otomatik UI testi, manuel veya fiziksel telefon
kabulü değildir. Aşama fixture'ları yerleşim testidir; uçtan uca oynanış ayrı raporlanır.

İlk aşama testinde teslim fixture'ının ardından aynı sahnede hazırlığa dönmek
etkileşimi engelledi. Test bağımsız sahnelerle düzeltildi; başarısız koşu başarı
sayılmadı. Kısıtlı ortamda ayar dosyalarına erişim ve native pencere açma
başarısızlıkları da final başarı yerine kullanılmadı.

## Kalan kapsam

Bu paket #18'in tamamı değildir. Tarif/yardım metinlerinin genel sadeleştirilmesi,
çalışma alanında tekrar eden içeriklerin azaltılması, bütün işlem düğmelerine
eski olay koruması, serbest jest/dokunma/reduced-motion ve uygulama kesintileri
matrisi, #14 ortak dört iş modeli ve birleşik release/kullanıcı kabulü açık kalır.
Issue bu kapsam bitmeden kapatılmaz. #13 gerçek ödeme/reklam SDK'sı eklenmedi.
