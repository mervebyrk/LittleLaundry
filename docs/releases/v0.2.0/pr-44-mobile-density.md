# #44 — Mobil bilgi yoğunluğu

Issue: https://github.com/mervebyrk/LittleLaundry/issues/44
PR: https://github.com/mervebyrk/LittleLaundry/pull/45
Branch: `issue/44-mobile-information-density`; hedef `release/v0.2.0`.
Son görsel kod: `a00e70f`; ilk sadeleştirme kodu: `78c5c24`.
Taban `8df9aff`, açık PR #43 ve önceki PR zincirine bağımlı. Release'e alınmadı.

## Tüm ürünlerde büyük metin — son kabul devamı

Kod/test `bf5d672`:1057 kontrol/0 hata,80 ürün durumu ve37 genel kontrol geçti.

Bu tur bütün10 ürünün ayrıntı ekranını,4 boyut ×TR/EN ve yüzde35 artırılan
test fontlarıyla kontrol eder. TR normal, EN azaltılmış hareketle çalışır;
bu tam dil×hareket faktöriyel matrisi veya gerçek cihaz yazı ölçeği testi değildir.
Açılmış içerik hakları gerçekten kazanılmış son bölüm kaydından yüklenir;
alım sınırları için stok/bakiye fixture olarak ayarlanır, haklar debug ile açılmaz.

Başlık, gerçek paket miktarı/fiyatı, alkol/limonun ipek-yün uyarısı, bilgi aç/kapa,
native satın alma, eski alım olayı, sıfır altın ve dolu raf kontrol edilir.
İlk897 kontrol geçmesine rağmen ekran görüntüsü incelemesi İngilizce “4 left”
birimini ve büyük fontta yinelenen üst başlığın kırpılmasını yakaladı. Çeviri
“4 doses” olarak düzeltildi; ürün kartının başlığı korunup üstteki tekrar gizlendi.
Son teste bu iki görünür sonuç da eklendi. İlk yeni birim testi, yardımcı işlevin
tam eşleşme yaptığını atlayıp yalnız “doz” alt metnini aradığı için hatalıydı;
“4 doz / 4 doses” tam görünür miktarla düzeltildi. Bu ilk hata başarı sayılmaz.

Kanıt `docs/testing/mobile-density/all-products/`. Ekonomik kural ve kayıt şeması
değişmedi; otomatik macOS render/girdi testi fiziksel telefon testi değildir.

Ayrıca21 açık PR'ın hedefi,20 sıralı commit bağımlılığı ve22 yerel iş/release/fix
ref'inin tracking durumu kontrol edildi. Birleşim yapılmadı;
[pre-merge-review.md](pre-merge-review.md) denetim anındaki sıra ve kalan kapıları içerir.
Gerçek telefon hedefi için Android/iOS sorusu gönderildi, yanıt bekleniyor.
Son pencere “#44 Ürün Kontrolü”, ayrı kayıt `/tmp/little-laundry-product-review/progress.json`;
ilk açılışta önceki bölüm/fiş incelemesi yalnız kopyalanır, canlı kayıt değiştirilmez.

## Bölüm içeriği ve sade fiş — son kullanıcı geri bildirimi

Kod `d17fdd3`, aynı #44/PR #45. Yeni bölüm görsellerinin üzerine “Bu bölümde
açılanlar” başlığı eklendi; normal/final teslimde ve kilitli bölüm önizlemesinde
bu başlık gösterilmez. Görsellerin hangi açılışa ait olduğu bölüm adıyla birlikte
belirtilir; ek geçiş ekranı veya yeni dokunma zorunluluğu eklenmedi.

Fişte Ödenen üstte; tek parçanın temizliği tekrar edilmez. Parça satırındaki
tekrarlanan ücret/maksimum kaldırıldı. Tam ücret/kesinti yalnız gerçekten
kesinti varsa görünür. Uzun ödül politikası paragrafı kaldırıldı; hedefler gerçek
ID'den türeyen kısa ad+sayaç olarak gösterilir. Malzeme değeri ve Net kazanç
sayısal olarak korunur, “Bilgi amaçlı; tekrar kesilmez.” notu açıktır. Tarihî teklif
ve maliyet bilinmiyorsa kısa bilinmiyor bilgisi kalır; ücret veya net icat edilmez.

Son testler:328 bölüm/hedef/fiş,56 kesirli maliyet/net,43 tarihî ödeme,
525 sonuç yerleşimi,85 gerçek sipariş ve37 genel kontrol geçti.
Son test kanıtları `docs/testing/mobile-density/receipt-simple/` içindedir.
İlk genel koşudaki eksik/eskimiş çeviri anahtarları düzeltildi; başarısız koşu
başarı sayılmadı. Otomatik test manuel veya fiziksel telefon kabulü değildir.

Yeni pencere “#44 Bölüm ve Fiş”, ayrı kayıt
`/tmp/little-laundry-receipt-review/progress.json`. İlk açılışta önceki görsel
incelemenin kaydı varsa yalnız bir kopyası alınır; eski canlı kayıt değiştirilmez.
Issue/PR açık kalır, kullanıcı onayı ve fiziksel cihaz kabulü beklenir; merge yok.

## İkinci oyuncu geri bildirimi — görselleştirme

Kullanıcı ilk sadeleştirmeyi yeterli bulmadı; kabul verilmiş sayılmaz.
Aynı #44 / PR #45 üzerinden devam edildi, yeni issue veya release birleşimi yok.

- Kazanç artık mevcut altın simgesi ve gerçek +sayı ile; tam birim erişilebilir adında.
- Yinelenen teslim hedefi satırı fişe taşındı. Normal sonuçta gerçek bölüm sayacı
  ve dolan çubuk; açılışta bölüm adı ve en fazla üç içerik görseli kalır.
- Fiş küçük52×44 yardımcı giriş olarak başlıkta; dock'ta tek büyük Devam kalır.
- Ürün bilgisi44×44 “i” girişidir. Paket düğmesi şişe/doz ve altın/fiyatla çizilir;
  tam miktar/fiyat erişilebilir adında da vardır. İpek/yün uyarısı metinle korunur.
- Ayrıntılardaki yinelenen Tüm ürünler/Bütün bölümler düğmeleri kaldırıldı;
  üst geri oku aynı gerçek hedefe döner. Gereksiz ürün açıklama şeridi kaldırıldı.
- Kırpılan dolap başlığı Ürünler olarak kısaltıldı. Yeni raster varlık veya tema
  üretilmedi; mevcut çizilen ikonlar ve renkler kullanıldı.
- Yeni inceleme penceresi “#44 Görsel İnceleme”, ayrı geçici kayıt
  `/tmp/little-laundry-visual-review/progress.json`; önceki inceleme kaydı korunur.

Aşağıdaki ilk tur sonuçları tarihsel kanıttır; son görsel tur ayrıca
`docs/testing/mobile-density/visual/` içinde izlenir. İlk tam sipariş otomasyonu
eski fiş metnini aradığı için başarısız oldu; sabit düğme kimliği üzerinden
aynı gerçek pointer girişiyle tekrar çalıştırıldı. Altı bölüm testinin altın
beklentisi de simge+sayı sunumuna güncellendi; son görsel turda bu uzun test
tekrar çalıştırılmadı, önceki1592 sonucu güncel tur sonucu diye sunulmaz.

Son görsel tur:128 ürün/kilit,304 gerçek ödeme/hedef/fiş/ilerleme çubuğu,
130 harita,525 sonuç ekranı ve97 baştan sona sipariş kontrolü geçti.
37 genel kontrol de geçti. Yeni mekanik/model kuralı değiştirilmedi; önceki
17 model sonucu bu tur yeniden koşulmuş gibi sayılmaz. Ürün matrisi Gliserin
fixture'ıdır; gerçek telefon, tüm ürünlerde büyük metin ve kullanıcı görsel kabulü
halen tamamlanmış sayılmaz. Ekran görüntüleri ve başarısız ilk otomasyon ayrı
saklandı; otomatik testler manuel kabul değildir.

## İlk tur davranışı ve tarihsel kanıt

- Sonuçta büyük gerçek kazanç, kısa gerçek hedef sayısı ve bölüm bilgisi kalır.
  Ödemenin eklendiğini tekrarlayan açıklama kaldırıldı; hedef isimleri ve tam
  muhasebe Fiş ayrıntılarında ücretsiz erişilebilir. Devam dock'ta korunur.
- Yeni bölümde en fazla üç içerik görseli ve kısa ad gösterilir. Kilitli bölüm
  ayrıntısında gelecekteki bütün tarif/hedef metinleri yerine önceki bölüm koşulu
  ve görsel önizleme vardır. Açık bölümün gerçek hedefleri ve Tarif erişimi korunur.
- Ürün detayında görsel/ad, doz/kapasite, miktarı ve altın fiyatı açık satın alma
  eylemi gösterilir. Açıklama/tarif listesi dokunarak açılan Ürün bilgisi içine
  taşındı; kumaşa zarar uyarısı görünür kaldı. Yetersiz altın/raf dolu açıklanır.
- Yeni leke ilk filminde kısa tek yönerge var; neden metni üst üste gösterilmez.
  İsteğe bağlı tekrar filminde ve ücretsiz Kitap/? yolunda tam açıklama kalır.
  Yeni kayıt/öğretici alanı eklenmedi; mevcut tanışma kuralları kullanılır.
- Ekonomi, doz, gerçek ödeme, bölüm hedefleri ve kayıt şeması değişmedi.

## Doğrulama

Sonuçlar: ürün/kilitli bölüm128/0, ilk tanışma/tekrar56/0, gerçek ilk sipariş86/0,
hedef/fiş256/0, bölüm haritası130/0, satın alma yolları80/0, sonuç ekranı525/0.
17 model grubu ve son kodla yeniden çalıştırılan37 genel kontrol geçti.

Komutlar: `python3 tools/run_ui_regressions.py --tests test_mobile_density_ui.gd
 test_mobile_teaching_ui.gd test_chapter_ui_playthrough.gd` ve kayıtlı diğer dört
native test; model grupları `tools/run_model_regressions.py`, genel son tekrar
`Godot --headless --path . --log-file /tmp/ll-density-general-final3.log
 --script tools/run_tests.gd`. Native koşular sırayla çalıştırıldı.

Kanıtlar `docs/testing/mobile-density/` içinde. Otomatik Godot/InputEvent testleri
manuel oyuncu veya fiziksel telefon testi değildir. Test fixture'ları açıkça
ürün stok/bakiye durumlarını hazırlar; satın alma ve inceleme gerçek girdilerdir.
Sonuç testleri gerçekten kazanılmış bölüm teslim kayıtlarını da kullanır.

İlk koşularda eksik argüman ve yinelenen çeviri anahtarı bulundu ve düzeltildi.
Genel test eski etiket beklentileri/kullanılmayan çevirileri yakaladı; beklenti
miktarlı düğmenin gerçek fiyat ve doz sonucunu kontrol edecek biçimde güncellendi.
Başarısız ilk koşular final başarı olarak raporlanmaz. Sandbox nedeniyle
ayar testinin dosya erişimi engellenen koşusu da başarılı sayılmaz.

Yatay844×390 ürün ekranında satın alma aşağıda kalıyordu; aynı128 kontrolün
ilk koşusunda2 görünürlük hatası çıktı. Ürün görseli ve kart yatayda yan yana
alındı; görünürlük beklentisi gevşetilmedi. İlk hata kanıtı ayrı tutulur.

## Kalan kabul

Kullanıcının yeni görünümü oynayarak değerlendirmesi, fiziksel telefon doğrulaması
ve onaylı birleşimden sonra release regresyonu bekler. #44 bu kabuller bitmeden
kapatılmaz. İlgili #16/#17/#18/#19/#20 ve eski #26'nın hesap/kayıt sözleşmeleri
bu görünüm işiyle tamamlandı sayılmaz. PR açık kalır; upstream ve otomatik merge yok.

İnceleme: `tools/preview_mobile_density.gd`, ayrı kayıt
`/tmp/little-laundry-mobile-review/progress.json`; eski inceleme/oyuncu kaydı korunur.

Önce/sonra: eski sonuç ekranı `docs/testing/release-receipt-goals/320-delivery-01.png`,
yeni sonuç aynı isimle `docs/testing/mobile-density/` içinde. Ürün kartında tam
kullanım açıklaması/tüm tarifler/paket ve raf tekrarları yerine doz ve miktarlı
alım vardır. Kilitli bölümde bütün gelecek hedefler yerine tek açılma koşulu vardır.

İnceleme komutu:
```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --log-file /tmp/little-laundry-mobile-review.log --script tools/preview_mobile_density.gd
```
