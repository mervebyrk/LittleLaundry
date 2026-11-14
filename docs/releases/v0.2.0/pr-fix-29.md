# Fix paketi — kapsamlı regresyon, ürün/can kuralı ve eski satın alma olayı

Zararsız yanlış ürün, öğretimden sonra can eksiltiyordu. Kullanıcının kararıyla
artık yalnız gerçek doz ve kalite kaybeder. Eski siparişten gecikmiş malzeme alımı
ise yeni müşterinin sepetinde altın harcayabiliyordu; düğme artık sipariş kimliğine
bağlıdır ve eski olay hiçbir alım/pencere açma işlemi yapmaz.

İlgili maddeler: #29 ve #30.
PR: https://github.com/mervebyrk/LittleLaundry/pull/31
Uygulama commit’i: `7fb605a`.
Test kanıtları: `docs/testing/fix29/` (aynı fix branchinde).
Branch: `fix/29-comprehensive-regression`; upstream yok.
Hedef: `release/v0.2.0`; çalışma tabanı `5759606` / açık PR #28.
Bağımlılık sırası: #21 → #22 → #23 → #24 → #25 → #27 → #28 → bu fix.
Kullanıcının istediği tek fix branchinde iki düzeltme ve ortak test güvenilirliği
birlikte sunulur. PR/release/main birleştirilmez.

Release tabanında önceki PRlar henüz birleşmediği için bu PR karşılaştırması onları
da içerir. Yalnız düzeltmeler `5759606..fix/29-comprehensive-regression` aralığındadır.
Önceki PRlar kullanıcı tarafından alındıktan sonra release tabanı yeniden doğrulanır.

## Düzeltmeler

- **#29:** Zararsız yanlış ürünün sonraki siparişte de can, can kaybı sayacı veya
  can yenilenme zamanını değiştirmesi engellendi. Eski `announced_rules.product`
  kayıtları korunur ama can cezası açmaz. Öğretim ve Tuzaklar defteri TR/EN aynı
  kuralı gösterir. Kumaşa zarar veren sert ürünler ve diğer mevcut can kuralları
  bu kullanıcı kararının dışında tutuldu; mevcut regresyonları geçti.
- **#30:** Malzeme alım çağrısı ürünle birlikte `order_job_id` saklar. Kimlik
  değiştiğinde veya kimlik verilmediğinde çağrı reddedilir; aynı sepetin eksiği
  giderilmişse mevcut gereksiz paket koruması da sürer. Gerçek yeni sepet alımı çalışır.
- **Test güvenilirliği:** Yeni başlangıç setinde0 olan ürünleri sonsuz stok
  bayrağı tek başına doldurmadığı için teslim testi dönüp duruyordu. Hedef testi
  açık bir stok fixture'ı kullanır; bakım yardımcısı adım/ilerleme sınırıyla hata
  döndürür. Gerçek ücretli ilerleme ayrı starter/senaryo testlerinde stok hibesi
  olmadan doğrulanır. UI testlerinde doğru mantıksal viewport ve scroll sonrası
  hover beklemesi uygulanır. Üretimin global stretch ayarı değiştirilmedi.
- Python çalıştırıcılar süre sınırını, çıkış kodunu, gerçek tamamlanma işaretini
  ve log hatalarını birlikte denetler. Asenkron testler `--quit-after3` ile erken
  kesilmez. Türkçe loglar UTF-8 okunur. İzin verilen tek özel log istisnası
  macOS sertifika uyarısıdır; `SCRIPT ERROR` başarı sayılmaz.

## Gerçek test sonucu — 15 Kasım 2026

**13 model grubu ve12 native UI grubu geçti.** Native gruplarda toplam1187
pointer/UI-durum kontrolü var; bu sayı1187 insan tıklaması değildir.
Makine çıktısı ve incelenmiş ekranlar `docs/testing/fix29/` altında commitlenmiştir.

| Model grubu | Sonuç |
|---|---|
| Genel oyun/çeviri/layout | 37 regresyon grubu |
| Bölüm motoru | katalog/hedef/teslim/tekrar kontrolü geçti |
| Sipariş üretimi | 200 seed / 2048 sipariş |
| Gerçek teslim zinciri | altı bölüm, JSON, kalite/iptal/tekrar geçti |
| Kayıt/göç | 308 |
| Malzeme planı | 178 |
| Çorap | 60 |
| Raf kurtarma | 165 |
| Doz maliyeti/net | 27 |
| Yeni ürün/can politikası | 31 |
| Ücretli başlangıç ekonomisi | 10 teslim,174 paket altını,508 son bakiye (bu koşu) |
| Makine/yan iş bitişi | 0 hata |
| Senaryo simülasyonu | 10 senaryo iki kez,2970 invariant/0 hata |

| Gerçek InputEvent UI grubu | Kontrol |
|---|---:|
| İlk sipariş→yıkama→teslim→ikinci siparişte yanlış ürün→diskten devam | 98 |
| Defter | 87 |
| Bölüm haritası | 130 |
| Malzeme planı | 66 |
| Malzeme yerleşimi | 120 |
| Makine beklerken çorap/bitince askıya alma | 70 |
| Çorap yerleşimi | 112 |
| Sıfır kaynak→raf işi→paket→gerçek bakım | 214 |
| Raf yerleşimi | 128 |
| Bilinen/eski kazanç detayı | 56 |
| Ürün kuralı/yanlış doz/kayıt/Tuzaklar,TR/EN dar-yatay | 84 |
| Eski satın alma çağrısı ve yeni sepetin gerçek alımı,TR/EN | 22 |

Ürün/can: ilk gerçek teslimden sonra ikinci siparişte satın alma ve yanlış ürün
oynandı; can5 kaldı, sabun bir doz azaldı, parçanın kalitesi95 oldu; diskten
sonra korundu. Eski alım testi düzeltme öncesi6 kontrolde2 hata verdi, düzeltme
sonrası native22 kontrol geçti. Test çalıştırıcısı ayrıca sağlam çıktı, exit0+
SCRIPT ERROR, tamamlanma işareti yok ve timeout enjeksiyonlarıyla4/4 doğrulandı.

Yeniden üretim:

```
python3 tools/run_model_regressions.py
python3 tools/run_ui_regressions.py
```

Model logları `/tmp/ll-fix29-models`; native logları `/tmp/ll-fix29-ui`, son
odaklı koşular `/tmp/ll-fix29-focused-ui` ve `/tmp/ll-fix29-final-playthrough`.
Son katalog/çeviri/satın alma korumasından sonra genel37 grup yeniden geçti.

Testler kişisel kaydı kullanmaz; fixture ve preview modundadır. Gerçek native
macOS pencereleri ve InputEvent kullanıldı; insan testi veya fiziksel telefon
testi değildir. Mantıksal320×568/390×844/844×390/768×1024,TR/EN,haritada%135 metin
ve azaltılmış hareket dahil. Canlı reklam/mağaza adaptörleri ile henüz
uygulanmamış #13/#14/#19/#26 kapsamlarının tamamlandığı iddia edilmez.

## Ekonomi etkisi

Aynı seed505 yanlış-ürün senaryosu artık11 teslimde altı bölümü tamamlıyor:
can5,brüt739,paket nakdi214,son cüzdan537. Kalite/doz cezası sürer; ücret veya
ürün fiyatı değiştirilmedi. Güncel rapor `docs/research/reward-scenario-report-v1.md`.
