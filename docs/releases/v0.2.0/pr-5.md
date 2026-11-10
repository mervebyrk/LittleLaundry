# PR paketi — #5 malzeme erişimi, maliyet ve sıfır kaynak kurtarma işi

Issue: https://github.com/mervebyrk/LittleLaundry/issues/5
PR: https://github.com/mervebyrk/LittleLaundry/pull/27
Branch: `issue/5-gold-stock-economy` → `release/v0.2.0`; upstream yok.
Taban: #25 / `issue/16-chapter-map` / `54dc784`.
Birleşim sırası: #21 → #22 → #23 → #24 → #25 → bu paket.
PR taslak kalır; release/main otomatik birleştirilmez.

## Oyuncunun gördüğü değişiklik

Satın alma oyun katmanında da bölüm erişimini denetler. Kilitli/bilinmeyen ürün,
yetersiz altın veya dolu raf işlemi altın/stoğu değiştirmez. Eski kayıtların
korunmuş ürün hakları bölüm motorundan okunur. Kalan gerçek tarif adımlarından
ürün ihtiyacı çıkarılır. Boş ürün adımı sayılmaz; kullanılmış doz yeniden istenmez.
Eksik dozlar tam ürün paketlerine yuvarlanır. Stok bittiğinde bakım ekranı eksik
dozları ve tam paket altın bedelini TR/EN gösterir; kesirli doz değeri ayrı tutulur.

Ana ekranda ve boş stok desteğinde **Çorap eşle** girişi vardır. Başlangıçtan,
makine çalışmıyorken ve sıfır can/altın/stokla erişilir; reklam/mağaza/ağ gerekmez.
Üç çorabın eşini dokunarak seçmek gerekir. Çizgi, benek ve zikzak desenleri ile
metin adları renk dışında da ayrım sağlar. Yanlış eşin cezası yoktur. İşe dönmek
küçük işi silmez; ana siparişin kimliği, bakımı, kalitesi, stoğu ve bölüm hedefleri
korunur. Yatay ekranda ek düğme dock'u büyütmek yerine oda alanını paylaşır.

## Geçici ekonomi ve kayıt sözleşmesi

- Üç eşleşme bitince aynı cüzdana **5 altın**, yalnız bir kez verilir. Nihai süre/
  ödül dengesi #15'te doğrulanacak; bu değer onaylanmış nihai ekonomi değildir.
- Günlük sınır veya reklam koşulu yoktur. On tamamlanmış iş, ilk iki gerekli
  paketin toplam 50 altın bedeline ulaşır. On ürünün her paketi sonlu sayıda işle
  alınabilir; bölüm erişimi ayrıca korunur, altınla bölüm açılmaz.
- `extensions.recovery_sock_job_v1` kimlik/adım/durum/ödülü v9 atomik kayıtla tutar.
  Son eşleşme ödülü ve tamamlandı durumu aynı snapshot'tadır. Kimlik ve adım bağlı
  olaylar eski çift dokunmayı/önceki iş olayını reddeder. Kayıt formatı yükseltilmedi.
- Yeni iş oyuncunun açık Başla/Yeni küçük iş eylemiyle başlar. Kapatıp açmak,
  kayıttan devam veya ekran yenileme yeniden teklif/ödül üretmez. Korunan bozuk/
  gelecek kayıtta yeni kalıcı ilerleme başlatılmaz.
- Bu tek erişilebilir kurtarma işi, #14'ün dört tür/rastgele müşteri teklifi,
  ekipman filtreleri ve ortak #8 akışının tamamlandığı anlamına gelmez.

## Kalan kapsam

#5 açık kalır. Yeni oyuncu başlangıç setinin bölüm bazlı düzenlenmesi, görev
kabulünden önce bütün malzeme planı, normal leke yan işinin net geliri ve ana
sipariş gelirleriyle uzun dönem denge simülasyonu henüz tamamlanmadı. Reklam/IAP
sağlayıcılarının yalnız altın ödülüne taşınması #13 ile, dört ek iş #14 ve nihai
ödül dengesi #15 ile doğrulanmalıdır. Eski doğrudan doz/can ödülleri bu paketle
altına dönüştürülmüş sayılmaz. Fiziksel telefon veya insan oyuncu hız testi yapılmadı.

## Gerçek doğrulama

Son kurtarma diliminde:
- `tools/test_recovery_job.gd`: **85 kontrol geçti**. Sıfır kaynak, yanlış eş,
  çift olay, her adım/ödül sonrası JSON devamı, ana işin korunması, on işten ilk
  paketlere erişim, satın alınan ürünle ana bakımın sürmesi, bütün on ürünün
  sonlu erişim maliyeti ve bozuk extension/protected-save davranışı.
- `tools/test_recovery_ui.gd`: gerçek macOS penceresinde **79 kontrol geçti**.
  TR/EN, reklam/mağaza kapalı, sıfır kaynak, gerçek pointer ile eşleme; birinci
  çiftte atomik disk kaydı ve yeniden açma; on işten 50 altın, UI'dan gerçek
  paket satın alma ve aynı ana işe dönüş. Fixture gerçek kişisel kayıt değildir.
- `tools/test_recovery_layout_ui.gd`: **128 kontrol geçti**; gerçek pointer ile
  TR/EN 320×568, 390×844, 844×390 ve 768×1024 mantıksal viewport, ana girişler,
  eşleştirme, kapatıp devam ve ekran görüntüleri. macOS fiziksel pencereyi
  sınırlayabildiği için mantıksal viewport ayrıca kontrol edilir.
- `tools/run_tests.gd`: yatay ana ekran taşması düzeltildikten sonra **37 regresyon
  grubu geçti**. Loglar `/tmp/ll-recovery-*-final*.log`; görseller
  `/tmp/ll-recovery-ui/` ve `/tmp/ll-recovery-layout/`.

Önceki erişim/maliyet diliminde 151 model kontrolü, 37 regresyon grubu,
77 gerçek pointer ilk sipariş ve 18 TR/EN satın alma kontrolü geçmişti.
Bu eski sayılar yeni kurtarma testlerinin yerine kullanılmaz.
