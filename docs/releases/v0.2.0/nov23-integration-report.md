# 23 Kasım 2026 — #51/#52/#53 release entegrasyonu

Kullanıcı “Yaptığın önceki işleri de release birleştir” diyerek açık onay verdi.
Hedef yalnız `release/v0.2.0`; main `11f8ef8` ve origin/main takibi korundu.
Main merge, sürüm etiketi ve mağaza yayını yapılmadı. Kullanıcının ana checkout'taki
`docs/development/release-workflow.md` değişikliği korunur.

## Gerçek alınan işler

| PR | Kapsam | Release merge |
|---|---|---|
| #51 | Kalıcı müşteri teklifi/kabul/red ve çorap adımına devam | d9904288b341db29015869f3c640386195ca5443 |
| #52 | Kıyafet/talimat/tek eylemle ücretsiz, ödülsüz defter pratiği | b16e3ea1373e096f8476839f480ceebce57fa131 |
| #53 | Doğrudan ücretli varyant bakımı, gerçek doz, tek ödeme, kaynak sipariş kotası | b5c3a0237150e02927c2162b0956e9c39cf4204c |

Üretim/test snapshotı `b5c3a0237150e02927c2162b0956e9c39cf4204c`.
`git diff d6fb008 b5c3a02 -- scripts tools` boş; test edilen birleşik kod release'e
aynı içerikle girdi. Yeni issue branch'lerinde upstream yok, force push kullanılmadı.

#52'de çeviri ve test kayıt ekleri birlikte korundu. #53'te eski çorap başlatma
bloğu yerine kalıcı teklif akışı tutuldu; ücretli iş engeli canonical availability
kontrolünde de korundu. Gerçek iki kabul API'sinin birbirini atlamaması modele,
iki UI arasında geçiş de native teste eklendi. Eski12-altın iş yeniden fiyatlanmadı.

## Testler

Kanıt: `docs/testing/release-integration-nov23/`.

| Aşama | Test | Sonuç |
|---|---|---|
| #52 birleşim hazırlığı | Model grupları | 20/20 |
| #52 birleşim hazırlığı | Gerçek teklif/pratik UI ek kontrolü | 84/0 ve74/0 |
| #53 birleşik aday | Model grupları | 21/21; ücretli bakım457/0 |
| #53 birleşik aday | Müşteri teklifi UI,8 senaryo | 392/0 |
| #53 birleşik aday | Ücretsiz pratik UI,7 senaryo | 197/0 |
| #53 birleşik aday | Ücretli bakım UI,7 senaryo | 305/0 |
| #53 birleşik aday | Eski varsayılan iş devamı UI | 80/0 |
| #53 birleşik aday | Ücretli/çorap geçişi TR/EN | 70/0 |
| Birleşmiş gerçek release | Model grupları | 21/21 |
| Birleşmiş gerçek release | Altı bölüm teslim/kayıt zinciri | 1444/0;10 sipariş,16 diskten yeni sahne |
| Birleşmiş gerçek release | Arka plan/kayıt dönüşü | 591/0;83 kontrol noktası |

Native testler render edilmiş Godot arayüzüne gerçek InputEvent gönderir;
manuel test veya gerçek telefon kabulü sayılmaz. Bölüm zinciri gerçek ana sipariş,
bakım, yıkama, teslim ve diskten yeni sahneye dönüşleri oynar; yalnız animasyon/
makine test süresi hızlandırılır. Yan iş matrislerinin erişim/stok/sepet ve yeni
sipariş kurulumu ayrı fikstürdür; kazanılmış ana bölüm ilerlemesi değildir.

## Açık sınırlar

#8 geniş kapsamı kapanmaz: dört tür ortak rastgele talep, diğer üç tür, eski
varsayılan-dışı kayıt desteğinin yeni PR'ı, serbest yanlış ürün ve gerçek çoklu
ana sipariş rezervi açık. #15 insan süresi/uzun dönem dengeyi bekler.

QA APK189fc01 ve bağımsız PCK13/0 önceki20 Kasım kaynağının tarihsel çıktılarıdır;
bu yeni kaynağın build/device kabulü olarak sunulmaz. #46 güncel build ve fiziksel
kabul için açıktır; iOS fiziksel adımı kullanıcı tarafından ertelendi. Ekran
okuyucu ve güvenli alan kabulleri otomatik masaüstüyle tamamlandı sayılmaz.

Yeni kayıt düzeltmesi ayrı issue branch'inde kalır; bu rapor o işi release'e
entegre edilmiş göstermez. Tam kapsamı bitmeyen issue'lar kapatılmaz.

Gerçek release regresyonu tamamlandı:1444/0 bölüm zinciri ve591/0 arka plan.
Birleşik adayın5 UI grubu1044/0; gerçek release’in2 ek grubu2035/0.
Bu sayılar20 Kasımın7997 kontrolüyle birleştirilerek yeni koşu gibi sunulmaz.
Bu rapor yalnız belge/kanıt değiştirir; üretim kaynak snapshotı b5c3a02 kalır.
