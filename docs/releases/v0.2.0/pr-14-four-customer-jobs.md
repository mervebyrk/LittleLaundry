# #14 — Dört küçük müşteri işi ve animasyonlu gerçek paketleme

Issue: https://github.com/mervebyrk/LittleLaundry/issues/14
PR: https://github.com/mervebyrk/LittleLaundry/pull/66
Branch: `issue/14-four-customer-jobs`; upstream yok.
Taban/hedef: `release/v0.2.0@055aa91`. Son kod/test kaynağı `084d9e6`.

Yıkamada tek isteğe bağlı müşteri işi: çorap bölüm1, paketleme bölüm2, düğme bölüm3,
ütü bölüm4 ile uygun olur. Kayıtlı seed/sayaç/torba türleri tekrar önleyerek sunar;
kabul/red, askıya alma ve altın ödemesi ortak yaşam döngüsündedir. Ana ekrana
dört yeni giriş eklenmez. Makinesiz sıfır kaynak kurtarması raf işi olarak kalır.

Paketlemede istenen tişört/pantolon/havlu büyük görünür; seçenekler içeriği açık
gerçek giysi paketleridir. Soyut sembol eşleşmesi yoktur. Doğru seçimde giysi
pakete hareket eder, kraft kılıf kapanır ve onay belirir. Azaltılmış harekette
konum hareketi/sekme olmadan kısa kapalı paket geçişi kullanılır.

Kullanıcı onaylı test ücreti bütün dört tür için5 altın; yeni türler v2 katalogda,
v1 eski ücretler değişmedi. Ana sipariş kalitesi, canı, stoğu ve hedefleri
değişmez. Model adımı/ödülü animasyondan önce bir kez kaydeder; eski/çift olay,
makine bitişi veya arka plan dönüşü yeniden ödeme üretmez. İş kimliği/adım/ücret
kayıttan korunur; başka ana siparişin yıkamasında sürdürülebilir.

Kod commitleri: `e322104`, `0c90ff6`, `76aa065`, `5c7db32`, `ea315a6`, `b113213`, `ab0686b`;
ara sanat/test ve belge commitleri branch geçmişindedir. #8/#6/#2 mevcut tabanda;
açık başka PR kod bağımlılığı yok. `customer_small_job_v1` extension kullanılır,
ana kayıt şeması değişmez. Yeni zorunlu yan iş bölüm hedefi eklenmez; katalogda
şu anda yalnız ana teslim hedefleri vardır. Desteklenmeyen zorunlu job_type
hata olarak kalır; gelecekte tanımlanacak yan hedef/garanti desteği #70 kapsamında ayrıca doğrulanmalıdır. Temiz havlu nesnesi ana bakım kataloğuna yeni
tarif/bölüm eklemez.

Gerçek testler: 26/26 başlangıç modeli; son dört iş19334/0; animasyon sonrası
PASS37 genel grup; mevcut teklif392/0; kesinti güvenliği122/0/5 durum; son
animasyonlu paketleme306/0/4 durum; kullanıcı uçuş geri bildirimi sonrası gerçek
çizim alanlarıyla hizalama761/0/4 durum/12 aktarım ve son kesinti126/0/5 durum. Kaynak sınırları ve
başarısız koşuların ayrımı [kanıt raporunda](../../testing/four-customer-jobs/README.md).
Yeni kaynakta portre504/0 ve yatay500/0 (12 durum), üç tür animasyon256/0
(9 durum) ve çorap yerleşimi112/0 geçti. Paketleme hizalama regresyonu768/0/12 aktarım. [Yeni görsel etkileşimler/kanıt](../../testing/four-customer-jobs/other-jobs/README.md). Bunlar otomatik masaüstü kontrolleridir; fiziksel telefon,
manuel kabul veya gönüllü süre araştırması değildir.

Birlikte QA penceresi `tools/preview_four_customer_jobs.gd`; F8 bitiş/F9 test
yıkaması; gerçek kayıt yerine ayrı/tmp dosyası. Bağımsız görsel kullanıcı kabulü #86 içinde açıktır. #14 güncel kapsamı kod ve regresyondur; bu kabul PR hazırlığını engellemez. Bu yeni kapsam henüz
release'e alınmadı; main/tag/yayın yoktur. Önceki sürüm sınırı kendiliğinden
genişlemez. [Diğer atamaların gerçek eksikleri](assigned-acceptance-audit.md).

Çorap eş yuvasına hareket eder; düğme hedefleri doğrudan düğmededir, iğne/iplik
çizgiyi oluşturur. Ütü giysinin işaretli kırışıklığını giderir. Paylaşılan
hareket kilidi ve modal yaşam döngüsü eski/çift olayları engeller. Kod `5faae07`.

## Kullanıcının animasyon geri bildirimi — 25 Kasım

Önceki `5faae07` görünümü kullanıcı tarafından uygun bulunmadı; teknik test
başarısı görsel kabul değildir. `c02fb52` ile düğme yakın plan kumaşta yeniden
çizildi. İğne delikten çıkar, gevşek iplikle geçer, diğer deliğe girer ve iplik
iki paralel dikiş halinde gerilir; son kısa halka sabitlemeyi temsil eder.
Ütüde kırışıklık tabanın geçtiği yönde silinir. Ödül/ana kayıt/model değişmez.
[Araştırma ve tasarım kararları](../../research/customer-job-animation-revision.md).
Önceki2140 kontrol önceki kaynakta kalır; son revizyon testleri ayrıca raporlanır.

Son revizyon: ilk kaynakta storyboard140/0 ve normal/kesinti260/0/9 durum;
son iplik süreklilik düzeltmesi `e7d6623` üzerinde storyboard156/0/2 durum.
[Ham sonuçlar ve son kareler](../../testing/four-customer-jobs/sewing-revision/README.md).
Bu tur genel37 tamamlanma sonucu alınamadı; başarılı sayılmadı.

Son oran revizyonu `47b7362`: numaralı kutular kaldırıldı; gerçek delik çifti
işaretlenir. Delik/iğne düğmeyle ölçeklenir, sabitleme halkası düğmenin altına
alınır, kumaş dokusu hafifler. Kısa dokunma talimatı ve1/3–3/3 aşama sayacı vardır.

Oran revizyonu son testi: Sewing storyboard UI: 325 checks, 0 failures, 3 cases; kaynak `084d9e6`.
[İlk başarısız koşu, düzeltme, son sonuç/kareler](../../testing/four-customer-jobs/sewing-proportions/README.md).

## 29 Kasım güncel teknik kabul

Güncel kapsam #14 kod/regresyon; insan görsel kabulü #86, zorunlu yan hedef #70.
Model25/25 ve native genel37 geçti. Son kaynak `c0852404eb5b3ef590950ac71c33b64f78d2a663`;
üretim/test GDScript bu koşularda değişmedi.

- `test_sewing_storyboard_ui.gd`: Sewing storyboard UI: 321 checks, 0 failures, 3 cases
- `test_other_job_motion_ui.gd`: Other job motion UI: 268 checks, 0 failures, 9 cases
- `test_packing_geometry_ui.gd`: Packing geometry UI: 753 checks, 0 failures, 4 cases, 12 transfers
- `test_four_customer_jobs_ui.gd`: Four customer jobs UI: 1006 checks, 0 failures, 12 cases
- `test_customer_offers_ui.gd`: Customer offers UI: 392 checks, 0 failures, 8 cases
- `test_paid_care_ui.gd`: Paid care UI: 305 checks, 0 failures, 7 cases
- `test_final_chapter_chain_ui.gd`: Final chapter chain UI: 1453 checks, 0 failures, 10 orders, 16 restarts

[Ham sonuçlar ve kareler](../../testing/four-customer-jobs/final-release-candidate-20261129/README.md).
Kullanıcı mevcut release ve #7/#14/#15 teknik işlerinden sonra hazır release PR'larının
birleşimini açıkça onayladı. Bu paket teknik olarak hazırdır; release'e alınma
gerçek merge sonrasında manifestte yazılır. Main/tag/yayın yapılmadı.
