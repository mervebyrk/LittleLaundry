# #15 — İnsan gözlemlerini doğrulayan net gelir analiz aracı

Issue: https://github.com/mervebyrk/LittleLaundry/issues/15
Branch: `issue/15-baseline-analysis-tools`; upstream yok.
Hedef: `release/v0.2.0`; bağımlı başlangıç `issue/7-baseline-study-kit@578fb8dc0e2b54001669e0edd4333e7604827ba8`.
Önce #7 teknik kiti / PR #110 release'e alınmalıdır. #7 insan raporu olmadan
bu teknik araç geliştirilebilir; #15 denge kararı tamamlandı sayılmaz.

Standart Python CSV doğrulaması ve Decimal hesabı: aktif/bekleme/ara/duvar,
tam build/ayar, 5–8 eşli ve dengeli A/B gözlemi, ayrı5–8 M ana teslimi,
tek cüzdan ve kesirli sarf, tekrar/eksik/boş veri ayrımı. Ana siparişin sıfır
ödemesi ve gerçek kurtarma geliri korunur. Paket nakdi sarf olarak ikinci kez
kesilmez. Yapısal olarak yeterli veri yalnız insan incelemesine uygun işaretlenir;
otomatik fiyat değişikliği veya issue kapanışı yoktur. Stok çalışma sayfası
manuel denetlenir; CSV aracının doğruladığı kapsamla karıştırılmaz.

Testler: `python3 tools/test_analyze_baseline_study.py`: **23/23 PASS**;
bunlar sentetik doğrulama fixture'larıdır, gönüllü ölçümü değildir. Her iki gerçek
boş şablonla CLI `no_human_data`, exit2 döndürdü; sonuç değerleri null kaldı.
[Ham kanıt](../../testing/baseline-study-analysis/).
Üretim GDScript, ekonomi, fiyat, kayıt ve arayüz değişmedi; bu PR için yeni
oynanış UI testi gerekmez. #7'nin arayüz doğrulaması kendi paketindedir.

[Kullanım ve hesap sınırları](../../research/baseline-study-v1/analysis.md).
Refs #15. Gerçek insan verisi, stok/yardım/düşük kalite yorumu ve gerekçeli karar
raporu henüz yok; **#15 açık kalır**. İlgili #57 model araştırması insan zamanı
veya yeni üretim fiyatı kanıtı sayılmadı. Main/tag/yayın yoktur.
