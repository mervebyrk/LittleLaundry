# #2 — Son UI üzerinde bölüm zinciri ve disk devamı kabulü

PR: https://github.com/mervebyrk/LittleLaundry/pull/41
Test/kabul commit: `757c5ce`.
Issue: https://github.com/mervebyrk/LittleLaundry/issues/2
Bağlı üretici: https://github.com/mervebyrk/LittleLaundry/issues/3
Branch: `issue/2-final-release-chain`; upstream yok.
Hedef: `release/v0.2.0`; taban `fb60210` / açık PR #40.
Bağımlılık: önceki açık PR zinciri → #40 → bu kabul paketi. Otomatik merge yok.

## Kapsam

Bu paket yeni özellik/ücret/içerik eklemez. Son çalışma ekranı ve olay korumaları
üzerinde mevcut altı bölümün ilk-release kabulünü güçlendirir. Test ve kabul
belgeleri değişir; üretim oyun kuralı değişikliği yapılmaz.

- Gerçek sipariş üretimi → bakım → hazırlık → ayırma → makine → kurutma →
  katlama → ödeme/teslim → hedef → sonraki bölüm bütün zinciri oynanır.
- Her bölümde bakımın ortasında, her teslimde ise ödenmiş sonuçta atomik disk
  kaydı alınır. Oyun sahnesi kaldırılır; yeni sahnede dosya yüklenip gerçek
  HomeStart düğmesiyle devam edilir. İş kimliği, teklif, fiyat, stok, kalite,
  sarf ledgerı, hedef kanıtları ve bekleyen bölüm bildirimi karşılaştırılır.
- Her son katlamada cüzdan artışı, donmuş ödül sonucu ve ekrandaki altın aynı
  tutardır. Yeni işten sonra eski sonuç düğmesi iki kez geciktirilerek çağrılır;
  ikinci ödeme, yeni sepet atlama veya hedef artışı olmamalıdır.
- Gerekli malzemeler yalnız kazanılan altınla gerçek UI alımlarından gelir.
  Altın/stok ekleme, faz atlama, reklam/IAP veya yeni zorunlu yan iş kullanılmaz.
- İlk karşılaştırma kayıt sonrası oluşan boş hedef listelerini yakaladı. Eksik
  ve boş matched-job kümesi aynı sıfır ilerleme olarak normalleştirildi; dolu
  kümeler/iş kimlikleri ve görünür bölüm özeti eksiksiz karşılaştırılır. Üretim
  kaydı bu fark için değiştirilmedi; ilk başarısız koşu başarı sayılmadı.

## Sınırlar

Otomatik macOS Godot/InputEvent testi, manuel/fiziksel telefon kabulü değildir.
Aynı süreçte yeni oyun sahnesi oluşturulur; işletim sistemi öldürmesi test edilmez.
Yalnız animasyon `duration_scale=0.1` ve yıkama `dev_wash_seconds=1` hızlandırılır;
gerçek 180 saniyelik yıkama süresi veya normal hareket hissi için kabul değildir.
Üretim kuralları ve ekonomi değişmez. Kullanıcının kişisel kaydı preview modu ile
korunur. Bu geliştirme zinciri kabulüdür; birleşmiş release regresyonu değildir.

## Kalanlar

#5 son kaynak kurtarması, #19 tamamlanan hedef özeti/legacy yan iş sunumu,
#18 kesinti/jest ve kullanıcının görsel/oynanış kabulü; onaylı PR birleşimleri ve
birleşmiş release regresyonu ayrı kalır. Geniş #2/#3 issue'ları ve ertelenen
#8/#14 kapsamı bu test paketiyle otomatik kapatılmaz.

```sh
python3 tools/run_model_regressions.py --output /tmp/ll-final-chain-models --timeout 300
python3 tools/run_ui_regressions.py --tests test_final_chapter_chain_ui.gd --output /tmp/ll-final-chain-verified --timeout 1200
```

## Gerçek son sonuç

- Son UI ile altı bölüm: **1427 kontrol /0 hata,10 sipariş,16 diskten devam**.
  Altı bakım-ortası ve on teslim-sonu kaydı yeni sahneye yüklendi.
- Teklif her mikro adımda sabit kaldı; her son katlamanın cüzdan farkı, donmuş
  ödül sonucu ve görünür ödeme eşleşti. Eski Continue tekrarları yeni sepette
  ödeme, sepet atlama veya hedef artışı oluşturmadı.
-18 model grubu hatasız;37 genel grup,308 kayıt/göç ve bölüm/üretici/ekonomi
  testleri dahil.
- Kanıt: `docs/testing/final-chapter-chain/`;16 dosyanın envelope checksum'ı
  tekrar denetlendi ve manifestte saklandı. Ham checkpointler `/tmp` içinde;
  üretime test kaydı eklenmez.

## Son bölümden sonra tekrar oynama

`test_final_chapter_replay_ui.gd`, tam zincirin gerçekten kazanılmış son
checkpoint'ini kullanır; altı tamamlanmış bölüm fixture ile icat edilmez.
Son Continue ile yeni sepet, tekrar ödeme olmaması, eski Continue'ın reddi ve
bütün bölüm haklarıyla diskten tekrar devam ayrıca doğrulanır. Bu test tek
başına çalıştırılmadan önce tam zincir üreticisi çalıştırılmalıdır.

## Ortak önkoşul regresyonları

Aynı son geliştirme zincirinde sıfır kaynak → raf → altın → gerçek paket → bakım
214 kontrol; yalnız yıkama beklerken çorap70; teklif/ödeme görünümü208 kontrol
hatasız geçti. Normal ilk-release ücretleri korundu. Bu üç otomatik UI sonucu
`economy-ui.json` içindedir.

Tek doğru oynanış koşusunda670 altın kazanıldı;154 altın paketlere harcandı,
başlangıç12 ile son bakiye528. Bu tek koşu uzun dönem ekonomi dengesi veya
insan araştırması kabulü değildir.

Son bölümden serbest tekrar:18 kontrol/0 hata; kazanılmış son kayıt, gerçek Continue, tekrar ödeme koruması ve diskten devam dahil.

Satın alma/iptal yolları80, eski sepet/kapalı panel alımı28 ve gerçek eski ödeme
fişi43 kontrol/0 hata ile son UI üzerinde tekrar geçti. Eski17 altın ödeme
güncel30 altın teklifine çevrilmedi. Kanıt: `boundaries-ui.json`.

```sh
python3 tools/run_ui_regressions.py --tests test_supply_sort_ui.gd test_recovery_ui.gd test_reward_quote_ui.gd --output /tmp/ll-final-chain-economy-ui --timeout 600
python3 tools/run_ui_regressions.py --tests test_final_chapter_replay_ui.gd test_purchase_routes_ui.gd test_stale_material_purchase_ui.gd test_legacy_reward_receipt_ui.gd --output /tmp/ll-final-chain-boundaries-ui --timeout 600
```
