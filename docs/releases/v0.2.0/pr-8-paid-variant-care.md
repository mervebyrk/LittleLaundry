# #8 — Ücretli varyant bakımında teklif, gerçek doz ve tek ödeme

Issue: https://github.com/mervebyrk/LittleLaundry/issues/8

- Branch `issue/8-paid-variant-care`, upstream yok.
- Bağımlılık/taban: açık PR #52 / `ad43b7d`. Kullanıcı yönlendirmeli görünümü anlaşılır buldu.
- Hedef `release/v0.2.0` (`31e3a3d`); önce #52 incelenip kullanıcı onayıyla alınmalıdır.
- Uygulama/test `5f69137`, ortak erişim ve ücret üreticisi `2cb4ec7`; kanıtlar belge commitinde.
- Release'e entegre edilmedi. Bu yeni ücretli akış için kullanıcı testi beklenir.

## Davranış ve kapsam

Makine çalışırken açık ve daha önce temizlenmiş tam varyantlardan kalıcı müşteri
teklifi gösterilir. Kabul öncesi gerçek doz, brüt, kesirli malzeme değeri ve tahmini
net görünür. İşi al / Reddet / Yeni teklif ayrı eylemlerdir; aç/kapat yeniden üretmez.
Kabulde tam tarifin stok yeterliliği kontrol edilir; doz veya altın önceden kesilmez.

Kullanıcı kararı: G=ceil(C+5), C=doğru tarifin kesirli doz maliyeti, N=G−C.
Örnek kahve10,8333 malzeme /16 brüt /5,1667 net. Paket nakdi farklıdır; malzeme
değeri cüzdandan ikinci kez düşülmez. Tarihî v1 maliyet kataloğu ve ücret kabulde
sabitlenir. Eski aktif12-altın işleri veya ana/çorap/raf tarifeleri yeniden fiyatlanmaz.

#52'nin kıyafet/talimat/tek eylem arayüzü gerçek ücretli modele bağlandı. Dozlar ve
hareket tekrarları gerçekten ilerler. Kayıt/sahne dönüşü ve sonraki yıkamada aynı
müşteri/kimlik/varyant/adım korunur. Makine bittiğinde duraklar, ana kurutma engellenmez.
İptal onaylıdır; harcanan dozlar iade edilmez, ödeme yoktur. Son adım brütü bir kez öder;
aynı snapshotta tüketim, adım, cüzdan ve kaynak sipariş kotası kaydolur.

Mevcut aktif ana siparişin kalan dozları önce ayrılır; tüketimde yeniden kontrol edilir.
Kota eski kapasite kuralını ve kaynak sipariş kimliğini kullanır. Yeni ana sipariş
eskisini kaybettirmez veya kotasını taşımaz. Ücretli iş sürerken ikinci ücretli/leke/
çorap kabulü engellenir; raf kurtarması erişimi korunur. Gerçek temizleme ustalığa sayılır,
ama ana teslim hedefi/kalite/can değişmez. Kayıt ana sürümü aynı; yeni uzantı `paid_care_v1`.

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
