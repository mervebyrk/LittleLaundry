# #8 — Eski leke kaydında tam varyant ve adıma devam

Issue https://github.com/mervebyrk/LittleLaundry/issues/8
Branch `issue/8-legacy-variant-resume`, upstream yok.
Base/hedef `release/v0.2.0` / `7336330cc475e44cc02eb00b6fb02a7a9e593b08`.
Yeni düzeltme release'e dahil değildir; açık PR ve kullanıcı incelemesi bekler.

## Sorun ve davranış

Eski `side_task_recipe_id` alanı tam varyant anahtarı taşıyordu; doğrulayıcı yalnız
varsayılanı kabul ediyor, yükleme de yalnız leke indeksini kuruyordu. Taze kahve,
ipek mürekkebi, yün yağı ve sabitlenmiş şarap gibi diğer bilinen varyantlar
kayıttan devam edemiyordu. Aynı regresyon eski kaynakta16 yüklemeyi reddetti.

Artık bilinen, iki parçalı tam anahtar kabul edilir ve varyant kimliği GameState'te
korunur. Mevcut v9 alanı aynen yazılır; yeni kayıt alanı/ana sürüm eklenmez.
Tek ürünlü taze kahvede boş ilk ürün/hareket atlanır. Kaydedilen son hareket
tekrarı korunur. Bitirme/iptal/yeni sipariş varyantı temizler. Eski varyanta bağlı
gecikmiş arayüz olayı ürün tüketemez; variant kimliği geçici UI bağlamına da eklenir.
Bilinmeyen veya ek parçalı bozuk anahtar atomik olarak reddedilmeye devam eder.

Bu tarihî işin12-altın anlaşması değişmez; yeni ücretli bakımın maliyet+5 tarifesi
uygulanmaz. Ana sipariş kimliği/kalite/can ve bölüm hedefleri değişmez; doğru
varyantın yalnız kalan dozları tüketilir ve ustalık doğru varyanta yazılır.
Normal yeni ücretli bakımın onaylanmış doğrudan arayüzü değiştirilmez.

## Gerçek test

Kanıt `docs/testing/legacy-variant-resume/`.

- Aynı model, önceki b16e3ea kaynağında722 kontrol/16 başarısız yükleme;
  düzeltmede1053 kontrol/0 hata. Başarısız yükleme atlandığı için iki koşunun
  kontrol sayısı farklıdır; başarısızlık azaltmak için kabul koşulu gevşetilmez.
-12 varyant×4 kayıt adımı, tek ürün, tekrar, JSON roundtrip, gerçek doz/12-altın
  tamamlama, doğru ustalık ve ana hedefleri koruma. Bilinmeyen/bozuk anahtar reddi sürer.
- Güncel birleşmiş release tabanıyla22/22 model/kayıt/ekonomi grubu geçti.
- Native Godot gerçek InputEvent: üç varyant×TR/EN,6 senaryo,124/0 kontrol.
  Gerçek diskten yeni sahneye dönüş, doğru ürün/hareket, geç eski olay, yün son
  tekrarını makine bittikten sonra tamamlama dahil.
- Önceki varsayılan tarihî iş regresyonu80/0 tekrar geçti.
- İlk tanı betiği başarısız yükleme sonrası boş tariften okumaya çalıştı;
  betiğe güvenli atlama eklenerek aynı eski16 ret ayrı kanıtlandı. Bu ilk betik
  hatası da saklandı; ürün arayüzü hatası diye sunulmaz.

Bunlar otomatik masaüstü testidir. Tarihî kabul edilmiş iş/erişim/stok/sepet
fikstürdür; kazanılmış ana teslim sayılmaz. Fiziksel telefon ve bu yeni düzeltmenin
kullanıcı kabulü henüz yapılmış sayılmaz. Yeni önceki PR birleşimleri bu işi içermez.

## Birlikte test ve kalanlar

Önizleme `tools/preview_legacy_variant_resume.gd`; ayrı
`/tmp/little-laundry-legacy-variant-review/progress.json` kullanır. Taze kahve
sıvı sabun aşamasından devam etmeli, eski boş/gliserin aşamasını istememeli;
tamamlama tarihî12 altın ödemelidir. Bu pencere yalnız eski kayıt fixture'ıdır.

Çekirdek12a5159, güncel release uyumu1e916ea, önizleme3ea3b1f; sonraki7336330
birleşimi yalnız release belgesini ekledi, üretim/test kodunu değiştirmedi.
Geniş #8 hâlâ diğer üç tür/ortak rastgele talep, serbest yanlış ürünlü bakım ve
çoklu ana sipariş rezervi için açık kalır. Bu PR kullanıcı testi sonrası ayrı
kararla release'e alınabilir; otomatik merge yoktur.

## Sonraki kullanıcı onayı ve gerçek birleşim

Kullanıcı diğer açık işleri de release’e birleştirmeyi açıkça istedi. PR #55
be1a0d5 ile release/v0.2.0’a alındı. Önceki açık/inceleme/birleşmedi ifadeleri
geliştirme geçmişidir. Güncel ortak test ve scope: [birleşim raporu](remaining-integration-report.md).
Main/tag/yayın yoktur; geniş üst issue kapsamları otomatik kapatılmaz.
