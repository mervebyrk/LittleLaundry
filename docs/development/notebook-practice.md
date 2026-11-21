# #8 — Ücretsiz defter pratiği

`issue/8-notebook-practice`, taban `release/v0.2.0` / `31e3a3d`.
Bağımsızdır; PR #51 müşteri teklifine ihtiyaç duymaz. Upstream yok, merge yok.

Açılmış bir tarifin sayfasında **Ücretsiz dene** ile başlanır. Ürün simgeleri,
tarif şeridi ve kısa hareket seçimleri kullanılır. **Tarifi izle** mevcut tarif
filmini açar ve aynı pratik adımına döner. Yanlış seçim adımı değiştirmez;
doğru seçim gerçek varyantın adımlarını ve tekrarlarını ilerletir. Tek ürünlü
tarif boş ilk ürün/hareket istemez. İstenen kadar tekrar denenebilir.

`NotebookPractice` geçici RefCounted oturumudur. GameState/cüzdan/kayıt referansı
yoktur. UI yalnız uygun tarif listesini ve saf seçenek üreticilerini okur.
Stok, can, altın, kalite, ücretli iş kotası, ustalık, keşif ve bölüm hedefi değişmez.
Sıfır altın/stok/canla çalışır; kilitli tarif erişimini açmaz. Güncel UI oturumu
ve modal generation eski/çift dokunmaları reddeder. Kapatma/arka plan/yeniden
başlatma pratik oturumunu bırakır; kalıcı pratik ilerlemesi kaydedilmez.
Oyunun doğal makine/can saatleri normal çalışır; bu ekran zamanı dondurmaz.

Hareketler erişilebilir düğme seçimidir; mevcut tarif filmi paylaşılır.
Yeni ücretli bakım veya yeni çorap/paketleme/düğme/ütü oyunu değildir.
Ücretli bakımın stok rezervi/çoklu sipariş kotası ve varyant sözleşmesi #8'de
ayrıca devam eder. Bu dilim tüm #8'in bitmesi anlamına gelmez.

## Birlikte test

`tools/preview_notebook_practice.gd` ayrı
`/tmp/little-laundry-notebook-practice-review/progress.json` kaydı kullanır;
oyuncunun normal kaydını değiştirmez. Açılan kahve sayfasında **Ücretsiz dene**,
yanlış/doğru ürün, tarif filmi, hareket tekrarları, tekrar deneme ve deftere
dönüş kontrol edilir. Bu kullanıcı testi sonrası PR açıkça onaylanırsa release'e
alınabilir. PR #51'in kullanıcıca anlaşılır bulunması bu yeni dilimin kabulü değildir.

## Kullanıcı geri bildirimiyle sadeleştirme

İlk ekran kullanıcı tarafından fazla yoğun bulundu; kabul edilmedi.
Tekrarlanan güvence satırları tek Ücretsiz · Ödülsüz başlığına indirildi.
Tarif şeridi yerine ince ilerleme çubuğu; ürün/hareketler için yan yana üç
simgeli kart; film için oynat simgesi ve dönüş için Geri düğmesi tek alt satırda kullanılır. Tamamlanma ekranı
bir onay simgesi ve iki kısa eylemle kalır. Kart adları tam kart genişliğinde
sarılır; erişilebilir adları ürün/hareket adını taşır. Yeni kullanıcı testi beklenir.
