# #20 — Mobil başlık ve büyük yazı düzeni

Issue: https://github.com/mervebyrk/LittleLaundry/issues/20
PR: https://github.com/mervebyrk/LittleLaundry/pull/48
Kod/test8fb4ebd; ilk kanıt paketi58eb323.
Branch: `issue/20-mobile-header-accessibility`; hedef: `release/v0.2.0`.
Kod/test: `8fb4ebd`.
Taban: `3fc6a5b`, açık PR #47 ve önceki zincire bağımlı. Upstream yok.

320 px İngilizce büyük yazıda ekran başlığı, defter sekmeleri ve kiralama
satırları kullanılabilir genişliği aşıyordu; yatay ana ekran özeti alt gezinmeyi
itiyordu. Başlık tam genişlikte ayrı satıra alındı; durum çubuğu ve defter
sekmeleri gerekince yeni satıra geçiyor. Dar ekranda kiralama satırları dikey;
yatay ana ekranda özet içerik sütununda. Bölümler başlığı kelime ortasından
bölünmüyor. Defterde ücretsiz tarif açıklaması ve yinelenen hedef metni kısaltıldı.
Geri/ayarlar, tam altın/can ve seçili gezinme sekmesine erişilebilir ad eklendi.

Ekonomi, sipariş hedefleri, ürün erişimi, kiralama ücreti ve kayıt şeması değişmedi.
Eski gezinme testinin kaldırılmış “Tarifleri gör” seçicisi mevcut küçük ürün
bilgisi aç/kapat akışına uyarlandı; ücretsiz defter erişimi ayrıca test edilir.

## Doğrulama

Otomatik native Godot InputEvent testleridir; manuel/fiziksel telefon testi değildir.
İlk başlık denemesi 72 kontrolde 7 hata, ilk geniş matris 828 kontrolde 23 hata
üretti. Ön düzeltme sonuçları ve son kanıtlar `docs/testing/ui20/` altında.

- Son büyük yazı matrisi:1108 kontrol/0 hata,56 görünüm; `final-header.json`.
- Gezinme: 430 kontrol, 0 hata; altın/sipariş/hedef korunumu.
- Bölüm oynanışı: 85 kontrol; gerçek bakım/yıkama/teslim bölüm 2'yi açtı,
  disk yeniden açılışı ve eski kayıt uyarısı doğrulandı.
- Ana ekran 352/0 ve defter 87/0; sonuçlar `final-ui.json`.
- Genel oynanış/ekonomi/timer regresyonu:37/0, `general.log`.
  Sandbox test ayar dosyasını yazmayı engellediği ilk koşuda 3 hata çıktı;
  gerekli dosya erişimiyle tekrar geçti. Oyuncunun gerçek ayarı kullanılmaz.

Başlık matrisi dört boyutta (320×568,390×844,844×390,768×1024) TR/EN,
7 görünüm ve %35 font büyütme kullanır. TR normal, EN azaltılmış hareket;
bütün kombinasyonların çarpımı veya gerçek işletim sistemi yazı ölçeği değildir.
99999 altın ve 3 tamamlanmış sipariş yalnız mevcut UI erişim fixture'ıdır;
oynayarak kazanılan ilerleme diye raporlanmaz. Tab girdileri gerçek InputEvent'tir.

Son kelime genişliği düzeltmesinde aynı scope içindeki değişken adı çakışması
parse hatası verdi; ad ayrıştırılıp başlık ve genel testler tekrar çalıştırıldı.
Bu hatalı koşu başarı değildir; `chapter-width-parse-failure.log` korunur.
Gezinme/oynanış/ana ekran/defter testleri bu son küçük genişlik ölçümünden önceki
aynı dilim üzerindedir; son genişlik sonucu ayrı başlık matrisiyle doğrulanır.

Tekrar: `python3 tools/run_ui_regressions.py --tests test_mobile_header_ui.gd`
ve `Godot --headless --path . --script tools/run_tests.gd`.

## Kalan kapsam ve inceleme

#20'nin bütün tema/kontrast, dokunsal geri bildirim, tüm çalışma ekranları,
48 mantıksal px/platform dp-pt, safe-area ve gerçek TalkBack/VoiceOver kabulleri
bitmedi. Ertelenen dört mini iş bu ilk release dilimine eklenmedi. Issue açık
kalır; tam kapsam tamamlanmadığı için atanmaz/kapatılmaz. #46 Android ve iOS
fiziksel kabulü, iOS Team ID ve Xcode bekler.

Bu PR açık/taslak olarak release'i hedefler. PR #47'den sonra değerlendirilir;
önceki PR'lar kullanıcı tarafından alındıktan sonra tabanı güncellenir.
Kullanıcı onayı olmadan merge, main push veya sürüm etiketi oluşturulmaz.
Birleşik release regresyonu birleşimlerden sonra ayrıca yapılır.

İnceleme: `Godot --path . --script tools/preview_mobile_header.gd` ayrı geçici
kayıt kullanır. Yeni Android QA APK `8fb4ebd` kaynağından üretildi; imza v2/v3,
ARM64 ve16KB hizalama kontrolleri geçti. Gerçek rapor `android-apk.json`.
Ana checkout altında `exports/mobile/LittleLaundry-0.2.0-qa-8fb4ebd.apk`
(77422911 byte, SHA256 `02a6bc1c7130444094ab020b7db1af61ae6666ea398ccfecfa6bdbc635de0c96`).
Önceki80cdbdf dosyası korundu. APK üzerinde fiziksel cihaz testi yapılmadı;
son native UI testleri kaynakla macOS üzerinde çalıştırıldı.
