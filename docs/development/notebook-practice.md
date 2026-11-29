# #8 — Yönlendirmeli ücretsiz defter pratiği

Branch `issue/8-notebook-practice`, taban `release/v0.2.0` / `31e3a3d`.
Açık taslak PR #52; upstream ve release birleşimi yok. PR #51'den bağımsızdır.

## Oyuncu akışı

Açılmış tarif sayfasında Ücretsiz dene ile başlanır. Her ekranda kıyafet/leke,
"Lekeye Gliserin uygula" gibi tek kısa talimat, ürün adı ve yeşil Uygula düğmesi
vardır. Hareket adımında Yumuşat/Tamponla gibi tek eylem gösterilir. Başlıkta
adım sayısı vardır. Göster mevcut tarif filmini açıp aynı adıma döner; Kapat
pratiği bırakıp önceki ekrana döner. Tek ürünlü tarifte boş ilk ürün/hareket yoktur.

Mevcut StainDemo çizicisi yalnız bilinçli dokunmada0,65 saniyelik uygulama/hareket
animasyonu gösterir; sonra bir adım ilerlenir. Azaltılmış harekette yeni durum
anında görünür. Tekrarlanan hareketlerin her biri ayrı dokunma ister. Pratik
seçenekler arasında doğru cevap aranan bir quiz değildir.

## Model ve kayıt sınırı

NotebookPractice geçici RefCounted oturumudur; GameState/cüzdan/kayıt referansı
yoktur. Gerçek tarifin adım ve tekrarlarını kullanır. Stok/can/altın, ana kalite,
ücretli iş kotası, ustalık, keşif veya bölüm hedefi değişmez. Sıfır kaynakla
çalışır; kilitli tarif açmaz. Normal makine/can saatleri devam eder.
Kapatma, arka plan ve yeniden başlatma oturumu bırakır; pratik ilerlemesi kalıcı
değildir. Modal generation/cursor ve kaynak WeakRef kontrolleri eski/çift olayları
reddeder. Animasyon kaynağı yok olmuşsa işlem yapılmaz.

Ücretli varyant bakımı, ana stok rezervi, çoklu iş kotası ve #14 diğer iş türleri
bu pakete dahil değildir; geniş #8 açık kalır.

## Birlikte test ve kanıt

`tools/preview_notebook_practice.gd` doğrudan yeni pratiği açar; ayrı
`/tmp/little-laundry-notebook-practice-review/progress.json` kaydı kullanır.
Normal oyuncu kaydı değişmez. Uygula, hareket tekrarları, Göster ile filmden
geri dönüş ve Kapat kontrol edilir. Kullanıcı kabulü beklenir; önceki quiz ve
üç simgeli tasarımlar kullanıcı tarafından kabul edilmedi.

Güncel otomasyon kanıtı `docs/testing/notebook-practice/guided/` altındadır.
Önceki klasörler tarihsel denemelerdir. Testler gerçek InputEvent kullanan
otomatik macOS/Godot akışlarıdır; insan veya fiziksel telefon testi sayılmaz.
