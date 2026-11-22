# #8 — Ücretli varyant bakımında teklif, gerçek doz ve tek ödeme

Issue: https://github.com/mervebyrk/LittleLaundry/issues/8

- Branch `issue/8-paid-variant-care`, upstream yok.
- Bağımlılık/taban: açık PR #52 / `ad43b7d`. Kullanıcı yönlendirmeli görünümü anlaşılır buldu.
- Hedef `release/v0.2.0` (`31e3a3d`); önce #52 incelenip kullanıcı onayıyla alınmalıdır.
- Uygulama/test `5f69137`, ortak erişim ve ücret üreticisi `2cb4ec7`; kanıtlar belge commitinde.
- Release'e entegre edilmedi. Bu yeni ücretli akış için kullanıcı testi beklenir.

## Davranış ve kapsam

Bakım işi alanına girince uygun ücretli iş doğrudan açılır. Ayrı İşi al/Reddet
adımı, malzeme değeri ve tahmini net yazısı yoktur. Oyuncu yalnız kazanacağı altını,
kıyafeti ve sıradaki uygulamayı görür. Aç/kapat aynı müşteriyi/adımı sürdürür;
tamamlanınca Yeni iş sonraki uygun işe tek dokunuşla geçer.

Kullanıcıca onaylanan ücret hesabı backendde G=ceil(C+5) olarak korunur;
C doğru tarifin kesirli doz maliyetidir. Ücret işe girişte sabitlenir. Girişte
doz veya altın kesilmez; ilk gerçek Uygula dozu tüketir. Kaynak, makine, kota ve
diğer aktif yan iş kontrolleri korunur. Eski siparişten kalmış hiç başlanmamış aday
blokaj oluşturmadan güncellenir; başlanmış işin ücreti/adımı/kaynak kotası değişmez.

Yönlendirmeli kıyafet/talimat/tek eylem gerçek doz ve hareketi ilerletir. Kayıttan
ve sonraki yıkamadan aynı müşteri sürer. Makine sonu ana kurutmayı engellemez.
İptal onaylıdır, doz iadesi ve ödeme yoktur. Son adım yalnız bir ödeme üretir;
tüketim, adım, cüzdan ve kaynak sipariş kotası tek snapshotta kaydolur. Ana teslim
hedefi/kalite/can korunur. Doğru tamamlanan bakım ustalık kaydı bırakır.

## Gerçek doğrulama

Kanıt: `docs/testing/paid-variant-care/`.

- `python3 tools/run_model_regressions.py`:20/20 grup; son ortak erişim kaynağında ücretli bakım443/0 kontrol.
- Native Godot gerçek InputEvent ücretli UI matrisi304/0,7 senaryo:320×568 ve844×390
  TR/EN; ek taze kahve, ipek mürekkebi ve yün yağı390×844.
- Son kaynakta ek uçtan uca ücretli akış63/0,1 senaryo.
- Ortak ücretsiz pratik197/0,7 senaryo; yerleşim48/0; çorap70/0 yeniden geçti.
- Gerçek teklif/kabul/doz/film/diskten yeni sahne/makine bitişi/sonraki test yıkaması/
  tek ödeme/iptal oynandı. Tamamlanan16-altın ödeme ve iki gerçek doz doğrulandı.
- Model:12 varyant, tek ürünlü tarif, eksik malzeme, ana doz rezervi, başka sipariş
  makinesini reddetme, yeni siparişe devam, kota/çift olay, bilinmeyen sürüm ve bozuk
  tamamlanma kanıtı. Tarihî maliyet kataloğunun gerçek paketlerle eşitliği kontrol edilir.

Bunlar otomatik masaüstü testidir. Bilinen tarif/erişim, stok ve önceden ayrılmış sepet
fikstürdür; sonraki test siparişinin kurulması kazanılmış teslim/bölüm gibi sunulmaz.
Fiziksel telefon ve yeni ücretli ekran için insan kabulü yapılmış sayılmaz. Önizleme
ayrı `/tmp/little-laundry-paid-care-review/progress.json` kullanır. F8/F9 yalnız QA
makine bitişi ve yeni test sepetidir; ürün akışında bu kısayollar yoktur.

## Kalan kapsam ve birleşme

#8 tamamen bitmedi: #14'ün diğer üç türü ve ortak rastgele talep entegrasyonu, serbest
hatalı ürünlü bakım, eski `side_task_recipe_id` varyant göçünün tamamı ve gerçek çoklu
ana sipariş kuyruğunun toplu rezervi ayrıca sürer. Bu paket mevcut tek aktif ana sipariş
ve tek devam eden ücretli işi kapsar. #15 gerçek insan süresi/net dakika, uzun dönem ve
reklam/IAP/kira/kapasite dengesi açık kalır. Altın dışında para/XP eklenmedi.

Issue kapanmaz. Kullanıcıyla bu yeni akış test edilir; açık PR kullanıcı onayı olmadan
release'e birleştirilmez. #52 alındıktan sonra güncel release ile uyum ve toplu regresyon
yapılır; bu paket release manifestine entegre edilmiş gibi yazılmaz.

Son uyumluluk kontrolü: `2cb4ec7` üzerinde20/20 model,443/0 ücretli bakım;
63/0 ücretli UI ve70/0 çorap UI. Kanıt `docs/testing/paid-variant-care/compatibility/`.
Ortak çorap erişim kontrolü aktif ücretli işi reddeder; ücretli işin kendi makine
kontrolü bağımsızdır. Böylece PR #51'in alternatif kabul yolu ortak kontrolü kullanır.
PR #51 gerçekten birleştirilip test edilmiş gibi sunulmaz; release birleşimi sonrasında
ortak regresyon hâlâ gereklidir. Önceki304/197/48 matrisleri ana uygulama dilimine aittir.

## 22 Kasım — doğrudan giriş testi

Kullanıcı hesap ayrıntılarını ve ayrı İşi al düğmesini istemedi. Güncel test
sonuçları `docs/testing/paid-variant-care/direct-entry/` altında tutulur;
önceki klasörler kabul sayfalı tarihsel akışa aittir. Eski siparişin başlanmamış
adayından doğrudan güncel işe geçiş ve kabul düğmesinin/analitik yazıların yokluğu
native girdilerle ayrıca kontrol edilir. Yeni kullanıcı incelemesi beklenir.

Doğrudan giriş kodu `55f9d0d`:20/20 model grubu; ücretli bakım450/0,
305/0 native UI kontrolü,7 senaryo. Eski başlanmamış teklifin güncellenmesi,
başlamış işin korunması ve analitik/kabul bileşenlerinin bulunmaması dahil.

## 23 Kasım — release birleşimi onayı ve ortak kontrol

Kullanıcı önceki işleri release'e birleştirmeyi açıkça istedi. #51 release merge
`d990428`, #52 release merge `b16e3ea`. #53 bu gerçek ataları içerir; çeviri/test
kayıtları ve iki yan işin kabul yolları birlikte korundu. Çorap/ücretli iş geçişi
native UI'da70/0; müşteri392/0, pratik197/0, ücretli305/0, eski iş80/0 geçti.
Birleşik model21/21 ve ücretli457/0. Kanıt `docs/testing/optional-work-integration/`.
Kaynak hazırlığı `87895bf`, ek geçiş regresyonu `ac6bc3b`; yeni belge commitinde
üretim kodu değişmez. Release'e alma sonrası gerçek release regresyonu ayrıca yapılır.
