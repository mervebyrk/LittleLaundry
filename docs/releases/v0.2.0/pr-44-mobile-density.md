# #44 — Mobil bilgi yoğunluğu

Issue: https://github.com/mervebyrk/LittleLaundry/issues/44
PR: https://github.com/mervebyrk/LittleLaundry/pull/45
Branch: `issue/44-mobile-information-density`; hedef `release/v0.2.0`.
Kod/test commit: `78c5c24`.
Taban `8df9aff`, açık PR #43 ve önceki PR zincirine bağımlı. Release'e alınmadı.

## Son davranış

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
