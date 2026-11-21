# #8 — Açılmış tarifleri ücretsiz ve ödülsüz deneme

Issue: https://github.com/mervebyrk/LittleLaundry/issues/8

- Branch `issue/8-notebook-practice`, upstream yok.
- Base `release/v0.2.0` / `31e3a3d545b9c3dee63e1a5bde5ecea0b4a7c912`.
- Uygulama ve otomasyon commit `eceab30`; kanıtlar ayrı belge commitindedir.
- PR #51'den bağımsız dilim; release'e entegre edilmedi. Kullanıcıyla test bekliyor.

## Değişiklik

Tarif sayfasındaki Ücretsiz dene gerçek varyant adımlarıyla bağımsız pratik açar.
Yanlış ürün/hareket serbestçe tekrar denenir. Tek ürünlü tarif boş aşama istemez;
hareket tekrarları korunur. Ürün simgeleri, tarif şeridi, tek satır adım sayacı
ve mevcut tarif filmi kullanılır. Film aynı pratik adımına döner. TR/EN var.

Pratik stok/can/altın harcamaz veya kazandırmaz; bölüm, keşif ve ustalık açmaz.
Normal oyun saati çalışır. Kapatılan/arka plana alınan pratik kaydedilmez.
Eski düğme olayları ve çift dokunma adım atlatmaz. Kayıt şeması ve ücretler değişmedi.

## Test ve sınırlar

`docs/testing/notebook-practice/` gerçek sonuçları tutar.

- 19/19 model/regresyon grubu geçti; yeni pratik modeli 12 varyantta264 kontrol/0 hata.
- Yeni pratik UI: 161 kontrol/0 hata,7 senaryo; mevcut defter UI:87 kontrol geçti.
- Native Godot UI testleri gerçek InputEvent kullanır; manuel test değildir.
- Küçük telefon320×568 ve yatay844×390, TR/EN: sıfır kaynakla doğru/yanlış seçim,
  demo dönüşü, tekrarlar, eski olay, tekrar başlatma ve gerçek disk kayıt/yükleme.
- Taze kahve, ipek mürekkebi ve yün yağı UI kontrolleri açık tarifler için ayrı
  kalıcı erişim fikstürü kullanır; bu erişim oynanarak kazanılmış gibi sunulmaz.
- Tüm kayıt sözlüğü önce/sonra karşılaştırılır; doğal can saati başlangıçta kurulur.
- Fiziksel telefon ve bu yeni ekran için kullanıcı kabulü henüz yapılmadı.

İlk otomasyon yanlış Leke kitabı düğme adını aradı; gerçek Kitap gezinmesiyle
düzeltildi. İlk tam kayıt karşılaştırmasında değişen tek alan next_life_at idi:
sıfır can fikstüründe doğal saat henüz kurulmamıştı. Fark anahtarıyla teşhis edildi;
başlangıçta refresh_time çalıştırılarak bütün kayıt için eşitlik korundu.
İlk model grubunda eksik üç EN anahtarı ve sandbox ayar yazma engeli vardı;
çeviriler eklendi, yazma erişimiyle son19 grubun tamamı geçti.
Başarısız koşular ayrı kanıtlarda korunur; başarılı diye sunulmaz.

## Kalan kapsam / birleşme

#8 ücretli varyant bakımı, ana sipariş stok rezervi, çoklu iş kotası ve #14 diğer
üç iş türü açık kalır. #8 kapanmaz. PR #51 teklif akışını kullanıcı anlaşılır buldu;
o PR da halen ayrı/açıktır. İki paket bağımsız değerlendirilebilir; release'e
alındıktan sonra ortak regresyon gerekir. Kullanıcı onayı olmadan merge yoktur.

## Görsel inceleme düzeltmesi

Kullanıcı ilk ekran için “Ekranı sadeleştirelim” dedi; insan kabulü verilmedi.
Tekrarlanan iki açıklama kaldırıldı, tek ücretsiz/ödülsüz başlığı kaldı. Üç seçenek
ürün/hareket simgeleriyle aynı satıra alındı; tarif şeridi ilerleme çubuğuna,
iki büyük alt düğme tek satıra dönüştü. Tamamlanma onay simgesiyle gösterilir.
İlk kart denemesinde ürün adının icon genişliğine sıkıştığı görsel incelemede
bulundu; içerik tam kart genişliğine yayıldı. Aynı branch/PR güncellenir;
kullanıcı yeni ekranı denemeden release'e birleştirilmez.

İlk ek yerleşim testinde İngilizce alt düğme metni320px genişlikte taşma üretti
(78 kontrolde2 başarısızlık). Metin oynat simgesi + kısa Geri düğmesine dönüştü;
ek açıklama/ekran okuyucu adları korundu. İlk başarısız yerleşim sonucu da saklanır.
Simgeli düzenin oynanış regresyonu161/0,7 senaryo geçti. En son değişiklik yalnız
kart iç genişliği ve alt düğmelerin sunumudur; son yerleşim testi ayrıca çalışır.
Bu görsel değişiklik için tüm model grupları yeniden çalıştırılmış sayılmaz;
önceki19/19 sonuçları önceki uygulama commitine aittir.

Son yerleşim testi:78 kontrol/0 hata; TR/EN dar/yatay ekranlarda kart yazısı,
dokunma boyutu, çakışma ve portrede kaydırmasız tüm eylemlerin görünürlüğü geçti.
Kanıt: `docs/testing/notebook-practice/simplified/`.

Son kaynakta iki dilde dar ekran oynanış tekrarı:62 kontrol/0 hata,2 senaryo;
film/dönüş, doğru-yanlış seçim, tekrar, kapanış ve diskten dönüş geçti.
