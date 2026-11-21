# #8 — Yönlendirmeli ücretsiz defter pratiği

Issue: https://github.com/mervebyrk/LittleLaundry/issues/8
PR: https://github.com/mervebyrk/LittleLaundry/pull/52

- Branch `issue/8-notebook-practice`, upstream yok.
- Base `release/v0.2.0` / `31e3a3d545b9c3dee63e1a5bde5ecea0b4a7c912`.
- Güncel öğretim/test commit `387a403`; önceki temel `eceab30`, görsel deneme `93cc369`.
- PR #51'den bağımsızdır. Release'e entegre edilmedi; kullanıcı incelemesi bekliyor.

## Davranış

Açılmış tarifte Ücretsiz dene, kıyafet/leke üzerinde yönlendirmeli uygulama açar.
Her adımda doğrudan kısa talimat, ürün adı ve tek yeşil Uygula veya hareket düğmesi
vardır. Mevcut StainDemo çizicisiyle0,65 saniyelik uygulama/hareket gösterilir;
azaltılmış harekette anlık geçiş olur. Her dokunma tek gerçek tarif adımı ilerletir.
Tek ürünlü tarif boş aşama istemez; tekrarlar ayrı dokunmalarla tamamlanır.
Göster mevcut tarif filmini açıp aynı adıma döner; Kapat önceki ekrana döner.

Pratik stok/can/altın tüketmez veya kazandırmaz; ana kalite, keşif, ustalık ve
bölüm hedefi değişmez. Kayıt şeması/ücretler korunur. Sıfır kaynakla çalışır;
kilitli tarif açmaz. Kapanış/arka planda geçici pratik bırakılır. Modal generation,
cursor ve WeakRef kaynak kontrolleri eski olay/çift dokunmanın adım atlatmasını önler.

## Gerçek doğrulama

Güncel kanıt: `docs/testing/notebook-practice/guided/`.

- 19/19 model/regresyon grubu; pratik12 varyantta264 kontrol/0 hata.
- Native Godot gerçek InputEvent yönlendirmeli UI:197 kontrol/0 hata,7 senaryo.
- Mevcut defter UI/katalog/kayıt:87 kontrol geçti.
- Yerleşim:48/0;320×568 ve844×390 TR/EN; talimat, kıyafet ve tek ana eylem,
  bütün düğmelerin kaydırmasız görünürlüğü ve yardım/çıkış çakışmaması kontrol edildi.
- TR normal animasyon ve EN azaltılmış hareket; sıfır kaynak, eski düğme olayı,
  filmden aynı adıma dönüş, tekrarlar, tekrar başlatma, gerçek disk yükleme.
- Taze kahve, ipek mürekkebi ve yün yağı ayrı erişim fikstüründe gerçek UI'dan
  oynandı. Bu erişim oynanarak kazanılmış bölüm gibi sunulmaz. Tam kayıt önce/sonra
  aynıdır; doğal can saati test başlangıcında kurulur.

Bunlar otomatik masaüstü testleridir. Kullanıcı bu güncel ekranı henüz kabul
etmedi; fiziksel telefon testi yapılmış sayılmaz. Önizleme ayrı test kaydını kullanır.

İlk kullanıcı ekranı ve üç simgeli seçenek düzeni anlaşılır bulunmadı; güncel
öğretim quiz seçimini kaldırır. İlk yeni UI testinde kapanmış çiziciye tipli doğrudan
referans hatası çıktı: WeakRef ve canlılık korumasıyla düzeltildi. Ardından tween
çıkarım hatası açık Tween tipiyle giderildi. Kaldırılan quiz metinlerinin kullanılmayan
EN anahtarları genel testte yakalanıp temizlendi. Bu başarısız koşular ayrı saklandı.
Önceki161/78/62 sonuçları önceki görünümlerin tarihsel kanıtıdır, güncel sonuç değildir.

## Kalanlar ve alınma kararı

#8 ücretli varyant bakımı, ana sipariş stok rezervi/çoklu iş kotası, #14 diğer üç
iş türü ve #15 insanla ekonomi değerlendirmesi açık kalır; #8 kapanmaz.
Önce kullanıcı yeni öğretimi oynar. Sonra açık onayla release'e alınabilir ve
ortak regresyon yapılır. PR #51 ayrı/açık kalır. Otomatik release/main merge yoktur.
