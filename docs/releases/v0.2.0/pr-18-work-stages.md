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

Bu paket #18'in tamamı değildir. Bütün işlem düğmelerine
eski olay koruması, serbest jest/dokunma/reduced-motion ve uygulama kesintileri
matrisi, #14 ortak dört iş modeli ve birleşik release/kullanıcı kabulü açık kalır.
Issue bu kapsam bitmeden kapatılmaz. #13 gerçek ödeme/reklam SDK'sı eklenmedi.


## Devam dilimi: odaklı çalışma alanı

- Aktif hedef ayrı kısa satırda; bölüm adı ve sayacı üst bölüm düğmesinde kalır.
  Hedef sayımı ve sipariş/ödül sözleşmesi değişmez.
- Sürekli tarif şeridi ve yüzde kaldırıldı. Görsel leke solması devam eder;
  ilk karşılaşma demosu, tekrar oynatma ve ücretsiz tam Kitap korunur.
- Ürün seçimi ve hareket yönergeleri kısaltıldı. Ürün/hareket gerekçeleri ücretsiz
  “?” içine taşındı. Temsili yumuşatma/bekletme işlemi gerçek bekleme istemediğini
  belirtir; gerçek makine sayacı ve arka plandaki yıkama değişmedi.
- Kısa ekranlarda giysi alanı112px; kumaş test hedefi en az44px. Hisset ekranındaki
  tekrar eden başlık ve uzun başlangıç cümlesi azaltıldı.
- Gerçek testte bulunan erişim hatası düzeltildi: jest yüzeyi Kitap/demo
  düğmelerini engelliyordu. Düğmeler çizim ve girdi sırasında yüzeyin üstündedir.
- Yardım kapatma düğmesi aktif dilde açıkça oluşturulur ve kararlı UI kimliği
  taşır; gerçek tıklama testi çevirilmiş gösterim ile ham metni karıştırmaz.
- Yeni otomatik test, dört boyut/TR/EN, ilk ürün uyarısını gerçek tıklamayla
  onaylama, yardımı/Kitabı/demoyu açma, bilinen tarif, görünür hedef/giysi/eylem
  ve tek doz uygulamasını kapsar. Açık fixture adımları kazanılmış ilerleme diye
  raporlanmaz. Önceki hatalı fixture koşuları başarı sayılmaz.
- Kalan: tüm mikro adım kesinti/çift olay matrisi, jest/dokunma/reduced-motion,
  ileri çok lekeli siparişlerde kullanıcı gözlemi ve birleşik release kabulü.

Devam dilimi test kanıtı: `docs/testing/focused-work/`. Dört boyut × TR/EN
gerçek InputEvent UI388 kontrol/0 hata.17 model grubu geçti; eski çeviriler
temizlendikten ve jest katmanı düzeltildikten sonra genel37 grup tekrar geçti.
`models.json` genel grubun bu tekrarını birleştirir; ayrı log saklanır. İlk
yardım/Kitap erişimi başarısızlıkları final sonuç olarak kullanılmadı.

Son ilk-sipariş gerçek InputEvent oynanışı86 kontrol/0 hata; aynı koşuda kayıt-yükleme ve korunan kayıt uyarısı da doğrulandı.

Odaklı çalışma kod/test commit: `2c54669` (önceki paket `44993b3` üzerine).

## Devam dilimi: eski olay ve hızlı tekrar koruması

- Ana işin Hisset, ürün seçimi/uygulama, bakım hareketi, hazırlık, sepet,
  makine, kurutma ve katlama kontrolleri oluşturuldukları sahne/sipariş/mikro
  adım bağlamına bağlıdır. İşlenen olay, model değişimi ve render önceki
  kontrolleri geçersiz kılar. Bağlam geçicidir; kayıt sözleşmesine eklenmez.
- Yardım, Kitap/demo veya başka modal açıkken arkadaki ana iş eylemi işlenmez.
  Normal iç araç çağrıları için bağlamsız eski imzalar korunur; oyun kontrolleri
  bu yolu kullanmaz.
- Aynı mikro adımda kalan yanlış ürün de tek kaynak olayından iki kez doz/kalite
  kaybettiremez. Zararsız yanlış üründe can kaybetmeme kararı korunur.
- Yeni çizilen düğmenin ikinci fiziksel tıklamayı almasını önlemek için100ms
  tekrar aralığı uygulanır. Program başlatmanın ikinci tıklaması aynı konumda
  beliren Çamaşırhaneye dön düğmesini tetikleyemez.
- Sepet ve program kaynakları weakref ile çözülür; kaldırılmış kontrolün geç
  olayı serbest bırakılmış nesne hatası üretmez. Sürükleme yükü sipariş ve o
  anki görünümle eşleşir; başka/eski parça yeni sepet alanına bırakılamaz.
- Render edilmiş otomatik test, gerçek hızlı InputEvent tıklamalarının yanında
  kaldırılmış düğmelerin Callable'larını özellikle geciktirerek enjekte eder.
  Bu enjeksiyon manuel oynanış olarak sunulmaz. Hazırlık kaydı yeni sahneye
  yüklenir; önceki sahnenin bağlamı reddedilir. Makine süresi testte kısaltılır,
  bitişi gerçek runtime tick üzerinden gerçekleşir.
- İlk koşular serbest bırakılmış kontrol referansı ve ikinci fiziksel tıklamanın
  yeni düğmeye düşmesini yakaladı; bunlar düzeltildi. Unit UI akışı artık demo
  ve öğreticiyi onaylar; sentetik adımlar gerçek tekrar aralığına uyar. Başarısız
  ilk koşular final başarı sayılmaz.

Kalanlar: her mikro adımda uygulama kesintisi/işletim sistemi öldürmesi matrisi,
her jestin eşdeğer dokunma yolu, ileri/çok lekeli işlerin geniş görsel kabulü,
#14 ve birleşik release/kullanıcı onayı. Bu dilim #18'in tamamını kapatmaz.

Olay koruması testi: TR/EN × normal/azaltılmış hareket,172 gerçek InputEvent
ve gecikmiş olay kontrolü/0 hata.17 model grubu geçti; son100ms koruması ve
öğretici/demo onayına uyarlanan genel37 grup ayrıca hatasız tekrarlandı.
`docs/testing/work-action-guards/models.json` genel grubun bu tekrarını birleştirir;
ayrı log saklanır. Fiziksel mobil cihaz/işletim sistemi öldürmesi testi yapılmadı.

Sürükleme kimliği negatifleri `_can_drop_data` üzerinden kontrol edilir; bu koşu
fiziksel sürükle-bırak başarısı olarak raporlanmaz. Pozitif sepet ilerlemesi
gerçek düğme tıklamasıyla doğrulanır. Testte bazı fazlara fixture ile girilir;
bunlar hedefi tamamlayan teslimler değildir. Uçtan uca sipariş ayrı koşudur.

Son uçtan uca ilk sipariş: gerçek InputEvent86 kontrol/0 hata; kayıt-yükleme ve korunan kayıt uyarısı dahil.

```sh
python3 tools/run_ui_regressions.py --tests test_work_action_guards_ui.gd test_chapter_ui_playthrough.gd --output /tmp/ll-work-guards-final --timeout 420
```

Olay güvenliği kod/test commit: `c09154f`, taban `7d52212`; aynı açık PR #40.
