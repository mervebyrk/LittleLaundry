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


## Devam — çalışma ekranları

Kod/test `12ea7e4`; aynı #20 / açık PR #48. Başlangıçta64 çalışma görünümünde66 geometri hatası
üretildi. Dar ekranda bölüm düğmesi durum çubuğundan ayrılıp tam genişlikte
satır oldu; yatayda120 px alt sınırla çubukta kalır. Sonraki kontrollerde11,
sonra6, sonra2 hata kaldı; bunlar başarı sayılmadı. Son iki hata yalnız büyük
yazılı yatay TR ayırma kartının yüksekliğiydi; sepet minimumu yalnız kısa
ekranda112'den100'e indirildi (dokunma hedefi48 px altına inmedi).

Sepet görünür adları Beyaz/Renkli/Koyu; tam grup tooltip/erişilebilir adında
korunur. Ürün seçimi kısa “1 uygulama · 1 doz” satırını kullanır. Yatayda
şişe simgesi24 px ve eylem aralığı6 px; normal portre simgesi/boşluklar korunur.
İş kuralları, ücret, ürün dozu, zarar/can ve kayıt şeması değişmedi.

Matris dört boyut×TR/EN×8 aşama,%35 font büyütme ile64 görünümdür.
Bunlar açık phase/bakiye fixture'larıyla geometri kontrolüdür; gerçek teslim
ödülü veya InputEvent oynama diye sunulmaz. Öğretici film ve kural modalları
fixture'da ayrı tutulur; bu modalların testi bu matrisin kapsamı değildir.
İlk görüntülerde modal örtüsü vardı; son ekran görüntüleri açık çalışma alanıdır.
TR normal,EN azaltılmış hareket; bütün hareket kombinasyonları denenmedi.

Gerçek InputEvent ilk sipariş/bölüm2/diskten devam85 kontrol ve37 genel kontrol
geçti. Pointer test yardımcı seçicisi kısa görünen grup etiketini tam erişilebilir
adından da bulur; gerçek fare girdisiyle aynı sepet tıklanır. Bunlar son yalnız
12 px minimum sepet yüksekliği ayarından önceki dilim üzerindedir; son geometri
matrisi bu ayardan sonra ayrıca çalıştırılır. Kanıt `docs/testing/ui20/work/`.
Bir ilk scope hatası düzeltildi; başarısız logu ayrı saklandı.

İnceleme `tools/preview_work_large_text.gd`; ayrı geçici kayıt
`/tmp/little-laundry-work-review/progress.json`, eski canlı incelemeyi değiştirmez.
Genel #20 ve #46 fiziksel cihaz kapıları hâlâ açık, release'e merge yok.

Önceki başlık matrisi bu devamda yeniden1108/0,56 görünüm geçti.

Son çalışma matrisi: **1400 kontrol/0 hata,64 görünüm**; `final-work.json`.
Sepetlerin kısa metninin tek parça sığması ve tam erişilebilir adı da kontrol edildi.

Güncel Android QA kaynağı **12ea7e4**; yeni dosya
`exports/mobile/LittleLaundry-0.2.0-qa-12ea7e4.apk` ana checkout'tadır.
İmza v2/v3,ARM64,paket içeriği ve16KB hizalama geçti;77422911 byte,
SHA256 `39fa23c75dd620eb7d93acc3b9c1e3601e89121a1038e05a0568583174378b85`.
Önceki APK'lar korundu. Fiziksel cihazda kurulmadı/oynanmadı;
rapor `docs/testing/ui20/work/android-apk.json`.


## 20 Kasım — birleştirme öncesi son erişilebilirlik düzeltmesi

Kullanıcı kalan ilk-release işleri giderip branch'leri release'e birleştirmeyi
onayladı. İlk22 PR release'e alınırken #48'in son düzeltmeleri ayrıca test edilir.
Beyaz yazılı ana/seçili yeşil düğmeler mevcut GREEN_DARK tonuna taşındı;
normal durum hesaplanan kontrastı3,44'ten5,79'a yükseldi. Test normal/hover/pressed
durumlarında beyaz metni ayrıca doğrular; bütün uygulamanın erişilebilirlik
sertifikası veya gerçek ekran okuyucu testi değildir.

44/42 mantıksal px kalan birincil eylem, kumaş testi, ürün bilgisi, fiş, ücret
ve kitap kontrolleri ortak48px tabanına alındı. Kısa yatay eylem aralığı4px;
düğme hedefleri küçültülmez. Büyük yazıda bölünen Malzemeler kısayolu Stok
olarak kısaltıldı, tam erişilebilir adı Malzemeler kalır.

Son native başlık1872/0,56 görünüm; çalışma1912/0,64 görünüm geçti.
Görünen Button boyutları ve beyaz yazı kontrastı, mevcut yerleşim/kayıpsız
gezinme kontrollerine eklendi. Kaynak üretim ekonomisi değişmedi.
Kanıt `docs/testing/ui20/contrast/`. Fiziksel Android/iOS ve ekran okuyucu
kabulleri #46/#20'de açık kalır; main/tag/yayın yapılmaz.

Son kod `46ed117`: tüm10 ürün/80 büyük yazı durumu1057/0 geçti.
1872 başlık ve1912 çalışma kontrolleri de aynı48px/kontrast kaynağı üzerindedir.
