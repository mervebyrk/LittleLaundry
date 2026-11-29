# #19 — Aynı teklifin ana ekran, çalışma ve sonuç/fiş sunumu

Issue: https://github.com/mervebyrk/LittleLaundry/issues/19
PR: https://github.com/mervebyrk/LittleLaundry/pull/38
Uygulama commit: `917404a`.
Branch: `issue/19-visible-reward-contract`; upstream yok.
Hedef `release/v0.2.0`; taban `5e2ce1b` / açık PR #37. Önceki açık zincir →
#36 → #37 → bu PR; release/main'e otomatik merge yapılmaz.

## Davranış

- Home'daki mevcut kısa durum satırı, aktif işte backend'in “En fazla30 altın ·
  Kaliteye bağlı” özetini gösterir. Yeni bir home satırı/kartı veya zorunlu onay
  ekranı eklenmez; yıkama sayacı ve tamamlanmış işin gerçek ödeme bilgisi korunur.
- Çalışma ekranında bölüm özeti yanındaki küçük altın düğmesi aynı snapshot'ın
  ücretsiz açıklamasını açar. Yardım/kalite/eşik ve malzeme/net ayrımı okunabilir;
  teknik sürüm numarası oyuncu akışına konmaz.
- Görünümü terk eden eski ücret düğmesi pencereyi yeniden açamaz; ayrıntıyı
  okumak altın, stok, kalite veya hedef ilerlemesi değiştirmez.
- Sonuç kartı ve fiş ortak donmuş RewardResult'tan okur. Varsa kabul edilmiş
  maksimum, kalite farkı, gerçek ödeme ve analitik maliyet/net aynı kaynaktadır.
  Kullanılmış doz cüzdandan ikinci kez düşülmez; bonus uydurulmaz.
- İlk teklif eksik eski işte tahmin açıkça ayrılır. Eski teslimde özgün ücret
  yoksa parça başına tarihî ücret vaat edilmez; kayıtlı gerçek ödeme gösterilir.
  Maliyet geçmişi yoksa net hesaplanmaz. Sentetik eski17 altın ödeme30'a çevrilmez.
- Aktif çorap/raf işinin kaydedilmiş sürümlü ödülü gösterilir. Yeni iş öncesi
  mevcut tarife okunur. Şu an tutarlar değişmedi;5 altın geçici v1 değeridir.

## Gerçek testler

- `test_reward_quote_ui.gd`:208 native kontrol /0 hata;4 boyut ×TR/EN ×yeni/eski
  teklif, küçük İngilizce büyük yazı, home eylem sınırları, ilk eylem öncesi fiyat,
  gerçek pointer ile aç/kapat, salt-okunurluk ve eski düğme olayı. Gerçek normal/
  sıfır ödemeli fiş snapshot'ları da karşılaştırıldı.
- `test_legacy_reward_receipt_ui.gd`:43 native kontrol /0 hata;320×568 TR/EN,
  maliyet biliniyor/bilinmiyor; eski17 altın tutarı, eksik ilk teklif, net gizleme.
- Mevcut native/InputEvent ilk sipariş98, sonuç525, çorap70, raf214 kontrolü geçti.
- Bütün18 model grubu; son metinlerle37 genel regresyon grubu ayrıca geçti.
- İlk yeni çeviri yüzde formatı sırasını bozduğu için testte reddedildi; metin
  eşleşen tek sayısal alanla düzeltildi. Başarısız koşu başarılı sayılmaz.
- Görüntüler/JSON: `docs/testing/reward-ui/`. Native otomatik oynanış manuel
  oyuncu testi veya fiziksel telefon testi olarak sunulmaz.

## Kalanlar

#15 nihai uzun dönem ücret/süre dengesi, #7 insan araştırması, #13 gerçek altın
reklam/IAP ve#8/#14 yeni müşteri işleri açık. Eski malzemeli leke yan işinin ortak
teklif/net altyapısı da #8 kapsamındadır; mevcut12 altın davranışı değiştirilmedi.
Bu paket mevcut ana sipariş+çorap+raf kapsamıdır. #17/#18 genel ekran sadeleştirmesi,
kullanıcı görsel onayı ve birleşmiş release regresyonu ayrıca bekler. Genel #19
bu açık kabuller bitmeden kapatılmaz; hiçbir PR merge edilmez.

```sh
python3 tools/run_ui_regressions.py --tests test_reward_quote_ui.gd test_chapter_ui_playthrough.gd test_delivery_results_ui.gd test_recovery_ui.gd test_supply_sort_ui.gd --output /tmp/ll-visible-reward-ui --timeout 600
python3 tools/run_ui_regressions.py --tests test_legacy_reward_receipt_ui.gd --output /tmp/ll-legacy-visible-reward-ui
```
