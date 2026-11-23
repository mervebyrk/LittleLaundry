# #8 — Stok bekleyen ücretli işe raf kurtarmasından dönüş

Issue: https://github.com/mervebyrk/LittleLaundry/issues/8
İlişkili mevcut malzeme sistemi: #5.

- Branch: `issue/8-paid-stock-recovery`; upstream yok.
- Base/hedef: `release/v0.2.0`, `7336330cc475e44cc02eb00b6fb02a7a9e593b08`.
- Uygulama/test commit’i: `39f792baf9d1b8a6eb0734edbfc22e2c1be50673`.
- Açık #55'ten bağımsızdır; tarihî varyant göçü bu pakete kopyalanmadı.
- Durum: ayrı PR incelemesine hazırlık; release'e entegre edilmedi.

## Sorun ve davranış

Raf kurtarması yalnız ana bakım evresinde ve makine çalışmıyorken açılıyordu.
Ücretli müşteri malzeme bekliyorsa, sıfır altınla bu müşteriyi tamamlamak için
malzemesiz işe geçiş yoktu.

Eksik ürünler artık bakım ekranında simge, paket dozu ve gerçek satın alma fiyatıyla
sunulur. Altın kazan doğrudan raf işini açar. Bakım işine dön aynı müşteri/adıma
getirir. Kazanılan altınla gerçek paket alınır; stok tamamlanınca bakım otomatik
sürer. Ayrı İşi al, malzeme değeri veya tahmini net açıklaması yoktur.

Mevcut üç parçalık raf işi beş altın verir. Yeni iş yalnız eksik paketlerin bütçesi
karşılanana kadar sunulur. Ana sipariş rezerviyle kalan bakım ihtiyacı paketler
hesaplanmadan önce toplanır; aynı paket iki kez bütçelenmez. Stok/altın başka
kaynaktan gelirse veya müşteri iptal edilirse başlamış raf işi bir kez tamamlanır,
karşılıksız yeni iş zinciri açılmaz. Ana işe ait eski raf erişim kuralları korunur.

Kayıttaki mevcut raf uzantısına isteğe bağlı doğrulanmış `recovery_for_paid` kimliği
eklenir. Eski kayıtlar bu alanı istemez. Makine bitince raf ilerlemesi korunur;
ücretli bakımın kendisi yalnız uygun yıkamada sürer. Tekrar açma/kayıttan dönüş
müşteriyi, sabit ücreti veya kullanılan dozu yenilemez. Satın alma olayları canlı
kontrol, modal nesli ve ana/ücretli iş kimlikleriyle doğrulanır.

## Doğrulama ve sınırlar

- `python3 tools/run_model_regressions.py --output /tmp/ll-paid-stock-models --timeout 240`:22/22 grup; yeni model483/0.
- Native yeni kurtarma264/0,3 senaryo; ana raf214/0; ücretli bakım305/0,7 senaryo.
- Toplam783/0 native kontrol. TR/EN,320×568/844×390 ve390×844 yarım iş.
- Diskten yeni sahne, sıfır kaynak, reklamsız kazanma→paket→doz→tek ödeme,
  makine bitişi→rafı bitirme→paket→sonraki yıkamada aynı adım dahil.
- İlk derleme/tip hataları ve yanlış test fikstürleri final sonuçlardan ayrılarak
  saklandı; düzeltmeden sonra model bütünü ve yeni native zincir yeniden geçti.
Kanıt dizini: `docs/testing/paid-stock-recovery/`.

Bunlar otomatik masaüstü testidir; fiziksel telefon veya kullanıcı kabulü yerine
geçmez. Tarif erişimi, başlangıç stoğu ve ayrılmış sepet test fikstürüdür. Uzun
kurtarma testinde yalnız başlangıçtaki makine süresi uzatılır; sonraki altınlar,
paketler ve dozlar gerçek oyun işlemleriyle oluşur. Sonraki yıkama fikstürü
kazanılmış ana teslim/bölüm olarak sunulmaz.

İnteraktif önizleme: `tools/preview_paid_stock_recovery.gd`; ayrı kayıt
`/tmp/little-laundry-paid-stock-review/progress.json`. F8/F9 yalnız QA kısayoludur.
Normal oyuncu kaydı değiştirilmez.

## Kalanlar ve alınma sırası

Bu paket geniş #8'i kapatmaz: diğer üç tür/ortak rastgele teklif (#14), serbest
hatalı ürünlü bakım, gerçek çoklu ana sipariş rezervi ve uzun dönem insan ekonomi
incelemesi devam eder. #55 tarihî kayıt düzeltmesi ayrı açık PR'dır.

Yeni paket kullanıcıyla test edilir; onaydan sonra release'e alınabilir. Yeni
birleşim sonrası ortak regresyon gerekir. Main/tag/yayın bu paketin işlemi değildir.

## Kullanıcı kabulü ve gerçek release birleşimi

Kullanıcı akışı anlaşılır buldu; bu ilk yanıt yalnız ekran kabulü olarak kaydedildi.
Sonraki açık “release ile birleştir” talebiyle PR #56,
`3da343761a58bdb0d054c9f0a34e1ba594b1c1b3` commit’inde release'e alındı.
Önceki bölümdeki “hazırlık/entegre edilmedi” ifadeleri paket geçmişidir.
Yeni birleşim regresyonu [raporda](stock-recovery-integration-report.md) ayrıca
izlenir. Geniş #8 tamamlanmadı; #55 bu birleşime dahil değildir. Main/tag/yayın yok.
