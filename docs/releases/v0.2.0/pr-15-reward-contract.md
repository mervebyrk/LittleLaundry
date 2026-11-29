# #15 — Sürümlü RewardQuote/Result ve sabit kabul ücreti

Issue: https://github.com/mervebyrk/LittleLaundry/issues/15
PR: https://github.com/mervebyrk/LittleLaundry/pull/37
Uygulama commit: `5e2ce1b`.
Branch: `issue/15-versioned-reward-quotes`; upstream yok.
Hedef `release/v0.2.0`; taban `eb69e06` / PR #36. Önceki #15 PR #28 korunur.
Bu bağımlı devam PR'ıdır; önceki zincir → #36 → bu paket. Otomatik merge yok.

## Davranış

- Yeni ana sepetin oluşturulması mevcut otomatik iş kabulüdür; bu noktada iş
  kimliği, denge sürümü, parça ücretleri, brüt üst sınır ve kalite/eşik politikası
  birlikte kaydedilir. Yeni zorunlu kabul ekranı veya fiyat değişimi yoktur.
- V1 tarife mevcut30 lekeli/10 temiz parça, ortalama20 kalite eşiği ve parça
  başına yuvarlamayı aynen korur. Sonraki denge değişimi yeni katalog sürümü
  gerektirir; eski v1 değiştirilmez. Testte farklı v2 tarife simüle edilir.
- Teslim aynı tekliften hesaplanır; ödeme, kalite farkı ve parça sonuçları mevcut
  donmuş maliyet fişinde saklanır. Görünüm çizmek veya devam etmek ödül vermez.
- Ortak sonuç, gerçekten ödenen brüt altınla gerçek sarf/net bilgisini birleştirir.
  Sarf bedeli ikinci cüzdan kesintisi değildir; geçmiş bilinmiyorsa net uydurulmaz.
- Çorap/raf işi aynı sürümlü tarife kaynağını kullanır; önceki v1 işlerin kaydedilmiş
 5 altın, adım ve kimlikleri korunur. Aktif iş teklif, tamamlanan iş sonuç üretir.
- Eski ana kayıtta ilk teklif yoksa v1 ücret açıkça `legacy_estimate` olarak
  sabitlenir. Geçmişte anlaşılmış fiyat icat edilmez. Gerçek eski ödeme korunur.
  Bozuk isteğe bağlı teklif de geçerli anlaşma gibi sunulmaz.
- JSON'un sayıları float okuması güvenli canonical doğrulamadan geçer. Bedel,
  kimlik, dizi veya sürüm değişikliği sahte teklif/ödül üretemez.
- Kayıt ana sürümü değişmedi; yeni isteğe bağlı extension kullanılır. Gelecek
  global kayıt sürümü koruması ve atomik yazma #6'daki gibi kalır.

## Doğrulama

- `test_reward_contract.gd`:147 kontrol /0 hata.0–100 kalite, karma parça
  yuvarlaması, farklı v2 tarife, JSON, donmuş ödeme, eski eksik kayıt, bozuk sürüm,
  küçük işlerin eski sürümü ve gerçek teslim/cüzdan farkı.
- Bütün18 model grubu geçti;308 kayıt,17 önceki model grubu ve genel37 grup dahil.
- Mevcut native/InputEvent ana sipariş98, çorap70, raf214 kontrol hatasız. Bu
  otomatik oynanıştır; manuel/fiziksel telefon testi değildir. #19 görünür teklif
  entegrasyonu ve son görsel testleri ayrı bağımlı pakette yapılır.
- İlk yeni testler JSON sayısal dizi tipi farkını buldu; canonical doğrulama düzeltildi.
  Kesirli maliyet/net için bit eşitliği bekleyen test de yaklaşık karşılaştırmaya
  alındı; tam sayılı altın/kimlik/sürüm/kalite tam eşitlik ile sınanır. İlk başarısız
  koşular başarılı sayılmaz.

Kanıt: `docs/testing/reward-contract/`.

## Kalanlar

#19 ön teklif/fiş sunumu; #7 gerçek süre/oyuncu araştırması; #14 dört yeni türün
ücretleri; nihai uzun dönem denge ve#13 gerçek reklam/IAP altın adaptörleri açık.
Bu paket ücretleri artırıp azaltmaz veya #15'in bütün ekonomi kapsamını kapatmaz.

```sh
python3 tools/run_model_regressions.py --output /tmp/ll-reward-contract-accepted-models
python3 tools/run_ui_regressions.py --tests test_chapter_ui_playthrough.gd test_recovery_ui.gd test_supply_sort_ui.gd --output /tmp/ll-reward-contract-base-ui
```
