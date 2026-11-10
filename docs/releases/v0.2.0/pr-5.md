# PR paketi — #5 malzeme erişimi ve makine beklerken çorap işi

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
  sunulmaz. Bu ekonomi gereksinimi #5'te ayrıca açık kalır.
- Bu tek iş #14'ün dört rastgele müşteri türü/teklif akışının veya #8 ortak yan iş
  altyapısının bütünü değildir. #13 altın reklam/IAP dönüşümü, başlangıç stok seti,
  kabul öncesi tam malzeme planı, net gelir ve uzun dönem denge henüz tamamlanmadı.

## Son gerçek doğrulama

- `tools/test_recovery_job.gd`: **60 kontrol geçti**. Makine/phase/zaman koşulu,
  yabancı sipariş makinesi, doğru/yanlış/çift olay, v1 JSON devamı, makine bitişi,
  sonraki yıkamada aynı işe devam, tek ödeme, sekiz tür/üç seçenek konumu ve
  renk dışı görsel kimlik doğrulandı.
- `tools/test_recovery_ui.gd`: gerçek macOS penceresinde **70 pointer kontrolü
  geçti**. TR/EN, önceden ayrılmış sepet fixture'ı üzerinden gerçek program
  düğmeleriyle makineyi başlatma; ana ekranda giriş olmaması; farklı çoraplar,
  diskten devam, ödeme ve gerçek runtime tick ile biten makinede durma/kurutmaya
  dönüş. Timer sınırında yalnız bitiş saati kısaltılan fixture kullanılır.
- `tools/test_recovery_layout_ui.gd`: **112 kontrol geçti**. TR/EN 320×568,
  390×844, 844×390, 768×1024 mantıksal viewport; gizli ana giriş, bekleme teklifine
  pointer ile girme, görsel eşleştirme, kapatıp devam ve ekran görüntüleri.
- `tools/run_tests.gd`: **37 regresyon grubu geçti**.

Loglar `/tmp/ll-sock-wait-*.log`, görseller `/tmp/ll-sock-wait-ui/` ve
`/tmp/ll-sock-wait-layout/`. Kişisel kayıt kullanılmadı. Fiziksel telefon veya insan
oyuncu hız testi yapılmadı. Eski sürekli açık kurtarma testleri son davranışa
uyarlandı; eski 10 işten sıfır kaynak çıkışı bu sürüm için başarı iddiası değildir.
