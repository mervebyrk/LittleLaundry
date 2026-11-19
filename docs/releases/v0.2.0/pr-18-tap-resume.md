# #18 — Dokunma alternatifi ve kesintiden devam

Issue: https://github.com/mervebyrk/LittleLaundry/issues/18
PR: https://github.com/mervebyrk/LittleLaundry/pull/43
Branch: `issue/18-tap-and-resume`; PR hedefi `release/v0.2.0`.
Kod/test commit: `658a044`.
Taban: `0bb369f` (açık PR #42). Önceki PR zincirine bağımlıdır; release'e entegre edilmedi.

## Değişiklik

Kumaş testi seçildiğinde büyük giysi ve tek “Testi uygula” eylemi gösterilir.
Dokunma ve jest aynı test hakkını kullanır; kumaşı oyuncu adına tahmin etmez.
Arka plana geçiş, sürmekte olan jesti ve animasyonu iptal eder; eski ekran,
satın alma, sonuç ve mini iş olayları tekrar etkinleşmez. Geri dönüş güncel
kayıt ve gerçek yıkama süresinden ekranı yeniden oluşturur. Kayıt şeması,
altın ücretleri ve bölüm hedefleri değişmez.

## Gerçek testler

- 18 model grubu geçti.
- Render edilmiş Godot + InputEvent: dokunma/jest eşdeğerliği516/0;
  dört kumaş, dört test, TR/EN, dört ekran boyutu ve azaltılmış hareket.
- Arka plan/devam590/0,83 kayıt kontrol noktası; mikro adımlar,
  aktif/ödenmiş çorap ve raf işi, eski olaylar ve kesilen basılı jest.
- İki ayrı native Godot süreci gerçek SIGKILL (-9) ile kapatıldı.
  Ürün uygulama ve son teslim ödeme sınırlarında yeni süreç kayıt yükledi;
  her biri9 kontrol/0 hata, tekrar doz/ödeme yok.
- Ek testlerin gerçek sonuçları `docs/testing/tap-resume/supplementary.json`.
- Son kodda altı bölüm:1592/0,11 gerçek sipariş,17 diskten devam;
  son bölüm tekrar oynama18/0; eski yan iş80/0, hedef özeti256/0,
  sonuç ekranı525/0. Son UI sonuçları `acceptance-native.json` içindedir.

Otomatik akış manuel oyuncu veya fiziksel telefon testi değildir. Süreç öldürme
iki temsilî sınırı kapsar; tüm mobil işletim sistemi/pil kesilmesi kanıtı değildir.
Test kayıt adaptörü yalnız geçici dosyaları kullanır; normal oyuncu kaydı korunur.
Önceki başarısız denemeler başarı toplamına katılmaz.

## İnceleme ve kalanlar

`review-guide.md` ayrı kayıtla oynanabilir inceleme komutunu içerir. Kullanıcının
görsel/kullanım onayı, fiziksel cihaz kontrolü ve onaylı PR birleşiminden sonra
birleşmiş release regresyonu beklenir. Geniş #18 kapsamındaki sonraki sürüm
öğretici/çoklu iş kabulleri tamamlanmış sayılmaz; issue açık kalır.
PR açık tutulur; upstream ayarlanmaz, otomatik merge yapılmaz.
