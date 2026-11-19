# #19 — Teslimin gerçek hedef özeti ve ilk-release yan iş sınırı

PR: https://github.com/mervebyrk/LittleLaundry/pull/42
Kod/test commit: `5d1142c`.
Issue: https://github.com/mervebyrk/LittleLaundry/issues/19
Branch: `issue/19-release-receipt-goals`; upstream yok.
Hedef: `release/v0.2.0`; taban `46a5161` / açık PR #41.
Önceki açık zincir → #41 → bu paket. Otomatik merge yok.

## Davranış

- Sonuç kartı bu siparişin gerçekten ilerlettiği ilk hedefi ve sayacını gösterir;
  birden fazla hedef varsa kısa “+N hedef daha” özeti kullanır. Tam liste fiş
  ayrıntısındadır. Yeni açılan bölümün sonraki hedefi teslim edilmiş gibi yazılmaz.
- Gösterim mevcut matched-job/processed-job kayıtlarından salt okunur türetilir.
  Ana işte gerçek teslim kimliği ve kabul kanıtı gerekir. Yeni sayaç, ödül, XP
  veya save alanı eklenmez; kayıt/ekonomi sürümü değişmez. Eski kayıtta hedef
  kanıtı yoksa tamamlanan hedef icat edilmez.
- İlk-release UI'sı yeni eski-tip malzemeli hızlı leke işi teklif etmez. Mevcut
  çorap/raf işleri devam eder. Kayıtlı eski iş açıkken devam/iptal mümkündür;
  eski12-altın ödeme ve sarf kuralları korunur. Backend eski kayıt uyumluluğu
  için tutulur; yeni paketleme/düğme/ütü veya ortak teklif sistemi eklenmez.
- İş tamamlanınca/iptal edilince boş eski iş ekranı açılmaz; yeni leke işi alma
  düğmesi sunulmaz. Makine bitmişse kabul edilmiş eski işten ana kurutmaya dönülür.

## Çöküş regresyonu

İlk iki tam hedef-fiș matrisi320px İngilizce çok-hedefli fişte Godot4.6.3 içinde
SIGSEGV üretti; tek sahnelik tekrar geçti. Hata başarı sayılmadı. Fişin kaydırma
çubuğu için baştan yer ayrıldı (`SCROLL_MODE_RESERVE`); metin genişliği çubuğun
belirmesiyle değişmediğinden yeniden boyutlanma salınımı önlenir. Aynı tam matris
256 kontrol/0 hata ve sonuç yerleşimi525 kontrol/0 hata ile geçti. Diğer modallar
normal otomatik kaydırmayı kullanmaya devam eder; engine sürümü değiştirilmedi.
İlk çöküş kaydı tanı kanıtı olarak saklanır.

## Test sınırları

Hedef UI fixture'ları #41'in gerçek native zincirinde kazanılan teslim dosyalarını
kullanır. Önce `test_final_chapter_chain_ui.gd` üreticisi çalıştırılmalıdır. Bu
pakette önceki altı-bölüm zinciri tekrar oynanmış sayılmaz; son ilk-sipariş akışı
ayrıca oynatılır. Legacy yan iş fixture'ı eski backend ile önceden kabul edilmiş
bir kaydı temsil eder; güncel UI yeni işi başlatamaz. Tamamlama/iptal girdileri
render edilmiş oyunda gerçek InputEvent'tir. Otomatik test fiziksel telefon veya
manuel oyuncu kabulü değildir.

Kalan ilk-release kapıları: #18 bütün mikro adımlarda kesinti ve eksik jest yerine
dokunma; kullanıcı görsel/oynanış kabulü; onaylı PR birleşimleri ve birleşmiş
release regresyonu. Geniş #19'un ertelenen iş/SDK/araştırma kapsamı açık kalır.

## Son gerçek testler

- Hedef özeti: dört boyut ×TR/EN,256 kontrol/0 hata. Gerçek kazanılmış ilk,
  çok-hedefli ve son teslim; ücretsiz fişte bütün hedefler; okuma para/stok/hedef
  değiştirmez; kanıtsız eski kayıtta hedef satırı icat edilmez.
- Eski kayıtlı yan iş: TR/EN80 kontrol/0 hata; yeni teklif yok, diskten devam,
  tamamlama12 altın, iptalde ödül/doz iadesi yok ve makine bitince devam edip
  ana kurutmaya dönüş. Fixture oluşturmak için backend kullanılır, güncel UI
  yeni legacy iş alamaz.
- Sonuç yerleşimi525, son ilk-sipariş/kayıt86 kontrol hatasız.
-18 model grubu geçti; kaydırma düzenlemesi sonrası genel37 grup ayrıca geçti.
- Kanıt: `docs/testing/release-receipt-goals/`; ilk iki çöküş tanısı başarı
  özetinden ayrı korunur. Geçerli `native-ui.json` yalnız son başarılı koşuları
  içerir. Üretim ücretleri ve kayıt şeması değiştirilmedi.

```sh
# Gerçek kazanılmış teslim dosyaları yoksa önce üretici:
python3 tools/run_ui_regressions.py --tests test_final_chapter_chain_ui.gd --output /tmp/ll-final-chain --timeout 1200
python3 tools/run_ui_regressions.py --tests test_release_receipt_goals_ui.gd test_delivery_results_ui.gd --output /tmp/ll-goals-reserved-scroll --timeout 600
python3 tools/run_ui_regressions.py --tests test_release_legacy_side_ui.gd test_chapter_ui_playthrough.gd --output /tmp/ll-goals-final-flow --timeout 600
```
