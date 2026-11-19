# PR paketi — #5 malzeme erişimi ve makine beklerken çorap işi

## Gelecek bölüm malzeme tahmini (bu dilim)

Mevcut işin kalan gerçek tarif dozları önce rezerve edilir; ihtiyaç duyulan tam
paketlerin elde kalan dozları gelecek bölümün temel tarif bütçesinde kullanılır.
Tahmin salt-okunurdur: bölüm ücreti veya erken satın alma yoktur, ekstra lekeler
dahil değildir. Aynı tarif hedefleri en yüksek `count` ile birleştirilir; geçersiz
varyantlar yok sayılır. Bölüm açıldıktan sonra önizleme yeni açık bölümü hedefler.
Kilitli ürünlerde satın alma düğmesi gösterilmez. TR/EN sekmeleri gerçek düğme
girdileriyle eklendi.

Issue: https://github.com/mervebyrk/LittleLaundry/issues/5
PR: https://github.com/mervebyrk/LittleLaundry/pull/27
Branch: `issue/5-gold-stock-economy` → `release/v0.2.0`; upstream yok.
Taban: #25 / `issue/16-chapter-map` / `54dc784`.
Birleşim sırası: #21 → #22 → #23 → #24 → #25 → bu paket.
PR taslak/açık kalır; release/main otomatik birleştirilmez.

## Oyuncunun gördüğü son davranış

Satın alma oyun katmanında da bölüm erişimini denetler. Kilitli/bilinmeyen ürün,
yetersiz altın veya dolu raf işlemi altın/stoğu değiştirmez. Eski kayıtların
korunmuş ürün hakları bölüm motorundan okunur. Kalan gerçek tarif adımlarından
ürün ihtiyacı çıkarılır; boş ve kullanılmış ürün adımları yeniden sayılmaz.
Stok bittiğinde eksik dozlar ve tam paket altın bedeli TR/EN gösterilir;
kesirli doz değeri kasada ödenecek tutardan ayrı tutulur.

Kullanıcının son düzeltmesiyle **Çorap eşle** ana ekrandan ve boş stok desteğinden
kaldırıldı. Yalnız mevcut siparişin çalışan makinesini beklerken isteğe bağlı iş
olarak sunulur. Makineyi başlatmadan veya bitmiş yükte UI dışı çağrıyla da yeni
iş başlatılamaz/eş ilerletilemez. Kapatılan işi aynı bekleyişte yeniden açmak
adımı sıfırlamaz. Makine bitince seçenekler durur ve kısa bir kayıt bilgisiyle
İşe dön düğmesi sunulur; ana kurutmaya dönülür. Yarım iş sonraki aktif yıkamada
aynı kimlik ve adımdan sürdürülebilir.

Çorap kataloğu **8 tür, 8 desen, 5 renk ve 3 boy** içerir. Her kimliğin desen/boy
birleşimi farklıdır; eşleşme sadece renkle tanımlanmaz. Hedef ve seçenekler aynı
kataloğu kullanır. Üç benzersiz seçenekten yalnız biri tam eştir; doğru seçeneğin
yeri de kayıtlı iş kimliği ve adıma göre değişir. Çizgi, benek, zikzak, puantiye,
kare, dalga, yıldız ve kesik çizgi desenleri kodla çizilir; glyph/font gerektirmez.

## Başlangıç seti ve işe başlamadan malzeme planı

Yeni kurulumda yalnız **4 doz gliserin ve 6 doz sıvı sabun** vardır; diğer sekiz
ürün sıfır dozla başlar. On ürün anahtarı v9 şemasında korunur. Geçerli mevcut
kayıt veya eski v7 stokları, kapasiteyi aşan korunmuş stoklar ve kaydedilmiş sıfır
dozlar değiştirilmez; başlangıç seti her yüklemede tekrar dağıtılmaz.

Ana ekranda kalan bakım malzemesi olan sepette isteğe bağlı **Malzemeler** girişi
vardır. Gereken/raftaki/eksik doz, tam paket sayısı ve gerçek toplam altın görülür.
Yetersiz bakiye ve gereken ek altın açıklanır. Açmak/kapatmak stok/para/iş kimliğini
değiştirmez; satın alma yalnız açık Al eylemiyle, mevcut bölüm/bakiye/kapasite
kurallarıyla yapılır. Alımdan sonra kalan tutar güncellenir. Devam et açık işi
kaldığı aşamadan açar; başka sepet üretmez. Bu görünüm yeni bir kabul/red sistemi
değildir. Çorap işi ana ekrana veya stok yardımına geri getirilmedi.

## Ödül, kayıt ve sınırlar

- Üç eşleşme tamamlanınca aynı cüzdana bir kez **5 altın** verilir. Bu geçici
  prototip değeridir; nihai süre/ödül dengesi #15'te açıktır.
- Kimlik ve beklenen adımla bağlı düğme olayları çift/eskimiş olayı reddeder.
  Ödül ve tamamlandı durumu v9 atomik snapshot'ta birlikte saklanır.
- `extensions.recovery_sock_job_v1` korunur. Eski yarım işin kimliği/adımı ve
  kazanılmış altın kaybolmaz; görseller aynı kimlikten deterministik üretilir.
  Yeni kayıt sürümü veya ikinci para eklenmez.
- Ana sipariş, kalite, stok ve bölüm hedefleri küçük işten etkilenmez. Reklam,
  malzeme ve can harcanmaz. Korunan bozuk/gelecek kayıtta yeni ilerleme başlatılmaz.
- Önceki sürekli açık kurtarma işi kararı son kullanıcı geri bildirimiyle
  kaldırıldı. Çorap işi artık makine yokken sıfır kaynak çıkmazını çözüyor diye
  sunulmaz. Bu çıkış artık ayrı raf düzenleme işiyle sağlanır (aşağıdaki dilim).
- Bu tek iş #14'ün dört rastgele müşteri türü/teklif akışının veya #8 ortak yan iş
  altyapısının bütünü değildir. #13 altın reklam/IAP dönüşümü, yan işin ana rezervi tüketmemesi sözleşmesi,
  net gelir ve kapsamlı uzun dönem denge henüz tamamlanmadı. Gelecek bölüm temel
  tarif önizlemesi ve mevcut işe öncelik veren salt okunur rezerv hesabı bu dilimde eklendi.

## Son malzeme planı diliminin gerçek doğrulaması

- `tools/test_gold_materials.gd`: **165 kontrol geçti**. Başlangıç seti, mevcut/v7
  stokların ve kaydedilmiş sıfırın korunması, bağımsız yeni oyun stokları, on ürünün
  altı bölüm erişimi, tüm tariflerin doz/paket maliyeti ve JSON sonrası hesap.
- Güncel `tools/test_gold_materials.gd`: **178 kontrol geçti**. Tekrarlı/bozuk hedef,
  mevcut işin paket artıkları, salt okunur tahmin, açık boş rezerv, sınır indeksler,
  teslimde yeni açılan bölümün hedeflenmesi ve son bölüm sonrası boş tahmin doğrulandı.
- Güncel `tools/test_gold_materials_ui.gd`: **66 gerçek InputEvent kontrolü geçti**.
  TR/EN sekmeler, 63 altın temel bütçe, harcamasız önizleme, mevcut işe dönüş,
  paket satın alma ve gerçek bakımda dozu kullanma doğrulandı. Ana ekran logosunun
  sekmeleri örtmesi ekran görüntüsünde görüldü ve modal katman sırası düzeltildi.
- Güncel `tools/test_material_plan_layout_ui.gd`: **120 kontrol geçti**;
  TR/EN 320×568, 390×844, 844×390, 768×1024 pencerelerde iki plan açılıp kapandı.
  Mevcut iş için alınacak paket artığı nedeniyle sabun ikinci kez ücretlenmez.
- Güncel `tools/run_tests.gd`: **37 regresyon grubu geçti**, hata kaydı yok.
- İlk sandbox/native denemeleri başarısızdı. Geçici worktree dosyaları kaybolduğu
  için bu ara sonuçlar geçersiz sayıldı; değişiklikler kalıcı bir kopyaya korunarak
  kaynaklar yeniden içe aktarıldı ve yukarıdaki doğrulamalar tekrar çalıştırıldı.
  Loglar `/tmp/ll-forecast-*-final.log`; gerçek pencere otomasyonu kullanıldı,
  insan oyuncu veya fiziksel telefon testi yapılmadı.
- `tools/test_starter_economy.gd`: gerçek GameState bakım/yıkama/teslim işlemleriyle
  **altı bölüm 10 teslimde** tamamlandı. Paketlere **184 altın** harcandı, son bakiye
  **498**; reklam, IAP, yan iş ve sonsuz stok kullanılmadı. Bu bir doğru bakım
  senaryosudur, tüm seed/kalite koşullarının nihai ekonomi dengesi değildir.
- `tools/test_gold_materials_ui.gd`: gerçek macOS penceresinde **48 kontrol geçti**.
  TR/EN, planı açıp para harcamadan kapatma, iki eksik paketin 50 altın toplamı,
  pointer ile 30+20 altın satın alma, güncellenen toplam, tarif videosundan devam
  ve alınan dozu bakımda kullanma; yenileme sonrası eski alım olayı gereksiz paket
  satın almaz. Scroll sonrası hover bir karede yerleşir;
  test pointer hareketi ile basmayı ayrı karelerde gönderir.
- `tools/test_material_plan_layout_ui.gd`: **88 kontrol geçti**. TR/EN 320×568,
  390×844, 844×390, 768×1024 mantıksal viewport; ana girişler ve çakışmama, yetersiz
  bakiye, gerçek pointer aç/kapat, para/sepetin korunması ve çorap kısayolunun olmaması.
- `tools/test_chapter_ui_playthrough.gd`: **77 gerçek pointer kontrolü geçti**;
  yeni setle ilk bakım/yıkama/kurutma/teslim, 30 altın ve bölüm açma, diskten devam.
- `tools/test_save_migration.gd`: **308 kayıt/göç kontrolü geçti**.
- `tools/run_tests.gd`: **37 regresyon grubu geçti**. Başlangıç dışı bakım testleri,
  ihtiyacı olan ürünlerle açık stok fixture'ı kullanır; yeni başlangıç ve ücretli
  ilerleme testleri ayrı olup ücretsiz stok enjeksiyonu kullanmaz.

Loglar `/tmp/ll-material-plan-*.log`, `/tmp/ll-starter-economy.log`; görseller
`/tmp/ll-material-plan-ui/` ve `/tmp/ll-material-plan-layout/`. Kişisel kayıt
kullanılmadı; fiziksel telefon/insan oyuncu hızı testi yapılmadı.
Önceki çorap diliminde 60 model, 70 gerçek pointer ve 112 dört boyut kontrolü
geçmişti. Bunlar yeni malzeme planı testlerinin yerine sayılmaz.


## Sıfır kaynak çıkışı — raf düzenleme

- Kalan ana bakım malzemelerinin tam paket bütçesi bakiyeyi aşıyorsa ve çalışan
  makine yoksa `Malzemeler` planında ve stok bekleyen bakım ekranında **Raf düzenle**
  sunulur. Başlangıç stoğu yeterliyken bu kurtarma işi sunulmaz; çorap ana ekrana dönmez.
- Üç temiz parçayı (üst, havlu, pantolon) şekline göre doğru rafa yerleştirince
  **5 altın** ödenir. Yanlış raf ilerletmez, can/altın/doz harcamaz. Bu geçici ödülün
  süre/net gelir dengesi #15'te kalır; tüketim sıfır olduğu için bu işte net=brüt.
- Her işin rastgele kimliği ve beklenen adımı vardır; eski/çift düğme olayı ilerleme
  veya ikinci ödül vermez. `extensions.supply_sort_job_v1` ile yarım iş, görsel sıra,
  tamamlanma ve altın aynı mevcut v9 snapshot'ında saklanır. Yeni kayıt sürümü yok.
- Mevcut sepet, bakım kalitesi, stok, canlar ve bölüm hedefleri değişmez. Korunan
  kayıtta işlem yapılamaz; makine çalışırken veya bakım dışındayken iş ilerletilemez.
  Kabul edilmiş yarım iş, başka kaynaktan altın gelse bile bitirilebilir.
- Sıfır stok ve altınla 10 iş / 30 doğru yerleştirme 50 altın getirir; gliserin
  (30) ve sabun (20) paketleri alınır. Tam bütçe karşılanınca yeni kurtarma işi
  sunulmaz. Bu bir genel sınırsız yan iş mağazası veya #14 rastgele müşteri sistemi değildir.
- Sağlayıcı yokken verilen `Ücretsiz yardım · 1 doz` arayüz alternatifi kaldırıldı;
  karşılıksız doz yerine gerçek iş sunulur. Eski helper API/testleri korunur;
  #13'ün reklam/IAP'yi yalnız altına dönüştürme entegrasyonu bu dilimde tamamlanmadı.

### Bu dilimin doğrulaması

- `tools/test_supply_sort.gd`: **165 kontrol geçti**. Sıfır kaynak, 10 işte pakete
  ulaşma, her adımda JSON yeniden yükleme, yanlış raf/çift olay/eski iş kimliği,
  ana siparişin korunması, sonlu kurtarma kapısı, bozuk adım ve korunan kayıt.
- `tools/test_supply_sort_ui.gd`: **214 gerçek InputEvent kontrolü geçti**. TR/EN,
  sağlayıcılar kapalı, 0 can/altın/stok ve günlük reklam hakkı bitmiş fixture'da
  yanlış/doğru raf, diskten aynı işe dönüş, 10 iş, iki paket satın alma ve gerçek
  bakımda gliserin dozunu kullanma oynandı. Başlangıç fixture'ı bakım aşamasıdır;
  yeni müşteri teslimi veya uçak modu/fiziksel telefon testi iddia edilmez.
- `tools/test_supply_sort_layout_ui.gd`: **128 kontrol geçti**; TR/EN dört boyutta
  320×568, 390×844, 844×390, 768×1024; görsel raflar, pointer, kapat/devam ve
  stok bekleyen gerçek bakım ekranındaki giriş doğrulandı.
- `tools/test_recovery_job.gd`: **60 kontrol geçti**; çorap işi hâlâ yalnız makinede.
- `tools/test_gold_materials.gd`: **178 kontrol geçti**.
- `tools/run_tests.gd`: **37 regresyon grubu geçti**, hata kaydı yok.
- Görseller `/tmp/ll-supply-sort-ui/`, `/tmp/ll-supply-sort-layout/`; loglar
  `/tmp/ll-supply-sort-*.log`. Native ekran görüntüleri incelendi; insan testi değildir.

#5 açık/taslak kalır: genel yan iş rezerv/tüketim sözleşmesi, reklam/IAP altın
entegrasyonu (#13), tüm kalite/seed/süre koşullarında net gelir ve uzun dönem
fiyat dengesi (#15), dolap/refund kapsamının kalan kabulleri tamamlanmadı.
