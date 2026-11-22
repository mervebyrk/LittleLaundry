# #8 — Ücretli varyant bakımı

Branch `issue/8-paid-variant-care`, taban `ad43b7d` / açık PR #52.
PR hedefi `release/v0.2.0`. Upstream yok; kullanıcı incelemesinden önce merge yok.
Bu paket #52'nin onaylanan yönlendirmeli kıyafet görünümünü paylaşır.

## Oynanış

Makine gerçekten çalışırken Bakım işi açılır. Önceden temizlenmiş ve bölüm/
kalıcı hakları açık tariflerden tek müşteri teklifi gelir. Aç/kapat teklif,
müşteri, varyant ve ücreti yenilemez. İşi al / Reddet vardır; yeni teklif açıkça
istenir. Kabulde gerçek tarifin bütün dozları gerekir; altın ön ödeme yapılmaz.

Kıyafet, kısa talimat ve tek ana eylemle gerçek ürün dozu/hareket uygulanır.
Normal animasyon veya azaltılmış hareket kontrolü, tarif filmi ve adım tekrarları
ücretsiz pratikle aynı çiziciyi kullanır. Ücretli işlemin modeli ayrıdır.
Kapatma/sahne değişimi ilerlemeyi kaybetmez. Makine bitince iş duraklar;
ana kurutma engellenmez. Sonraki yıkamada aynı müşteri/adım/ücret devam eder.
İptal ayrı onay ister; harcanan dozlar iade edilmez ve ücret ödenmez.

## Altın ve kayıt sözleşmesi

Kullanıcıca onaylanan yeni kural: C = doğru tarifin kesirli doz değeri,
G = ceil(C+5), N = G−C. `PaidCare.COSTS` sürüm1 tarihi fiyat kataloğudur.
Yeni fiyat politikası yeni sürüm gerektirir; v1 yeniden yazılmaz. Katalog ve
mevcut paketlerin eşitliği model testinde doğrulanır. Örnek kahve:
10,8333 malzeme değeri,16 brüt,5,1667 net. İlk paket nakdi50 altındır;
doz değeri bu paket bedeliyle karıştırılmaz ve ikinci kez cüzdandan düşülmez.
Tam tablo: `docs/research/paid-care-fees-v1.md` (üretici araçla oluşturulur).

`extensions.paid_care_v1`: sürüm, sıra, sipariş kimliğine göre tamamlanma
sayacı ve tek teklif/iş. İş; UUID, kaynak sipariş UUID, müşteri, tam tarif
anahtarı, durum, gerçek adım sayacı, sabit brüt/denge sürümü ve tüketilen dozları
saklar. Tarif anahtarı leke/varyant ve katalogdaki giysi tipini belirler.
Gerçek doz, adım, cüzdan ve kaynak sipariş kotası aynı autosave sinyalinde
kaydedilir. Son adım yalnız bir ödeme üretir; eski ID/adım reddedilir.
JSON sayıları kanonikleştirilir; bilinmeyen/bozuk sürüm sıfırlanmaz veya yeniden
fiyatlanmaz. Kayıt ana sürümü değişmedi.

Kota mevcut askı/raf kapasitesini kullanır; yeni altın veya XP değildir.
Tamamlanan ücretli iş kaynak siparişe sayılır; başka sipariş görüntülemek
kotayı sıfırlamaz. Eski leke işi tamamlanmaları mevcut siparişte limite dahildir.
Ücretli iş sürerken ikinci ücretli/leke/çorap işi kabul edilmez; ayrı raf kurtarma erişimi
korunur. Yeni ana sipariş başladığında eski ücretli iş kaybolmaz.

Mevcut tek aktif ana siparişin kalan doğru dozları yan iş teklifinden önce
ayrılır; her gerçek ürün kullanımında yeniden kontrol edilir. Gerçek çoklu ana
sipariş kuyruğunun toplu rezerv sistemi bu pakette değildir. Tamamlanan bakım
ustalık kaydı bırakır; ana teslim hedefi, kalite veya canı değiştirmez.
Eski `side_task_*` işleri otomatik yeni tarif/ücrete çevrilmez; eski12-altın
sözleşmesi sürer. Eski varyant alanlarının tam göçü #8'in kalan kapsamıdır.

## Birlikte test

`tools/preview_paid_care.gd`: ayrı `/tmp/little-laundry-paid-care-review/progress.json`
kaydı. Bilinen kahve, sahip olunan4 doz ve hazırlanmış makine QA fikstürüdür;
kazanılmış teslim veya bölüm değildir. Teklifte İşi al, gerçek doz, film, kapat/
geri dön, tamamlama ve16 altın incelenir. F8 makineyi bitirir; F9 yeni test
sepeti/yıkaması kurarak aynı ücretli müşteriyi sürdürür. Normal oyunda bu
kısayollar yoktur. Kullanıcı kaydı ve önceki pratik penceresi etkilenmez.

#8; ortak dört tür rastgele talep entegrasyonu (#14), serbest yanlış ürünlü bakım,
eski varyant göçü ve gerçek çoklu sipariş rezervi için açık kalır. #15 insan
süresi/uzun dönem dengesi kabulü ayrıca sürer. Kullanıcı testi beklenir.

Ortak çorap erişimi `recovery_available` üzerinden de kapatılır; açık PR #51
aynı kontrolü kullandığından yeni kabul yolu engeli atlayamaz. `paid_care_running`
yalnız gerçek makineyi kontrol eder; kendi işinin devamını engellemez. Bu, PR #51
ile gerçek birleşmiş kaynak testi değildir; birleşim sonrası regresyon gerekir.

## Güncel giriş akışı — 22 Kasım kullanıcı düzeltmesi

Oyuncu Bakım işi alanına girince uygun iş doğrudan başlar; ayrı İşi al/Reddet
sayfası yoktur. Yalnız kazanılacak altın, kıyafet ve sıradaki eylem görünür.
Malzeme değeri ve tahmini net oyuncu ekranından kaldırıldı; onaylanan ücret
hesabı backend ve araştırma tablosunda korunur. Kaynak/yan iş/makine/kota
kontrolleri devam eder; giriş henüz doz harcamaz veya altın ödemez.

Önceki siparişten kalmış ve hiç başlanmamış aday, güncel uygun adayla değiştirilir.
Başlamış müşteri, ücret, adım ve kaynak sipariş kotası korunur. Aç/kapat aynı işi
sürdürür. Tamamlanınca Yeni iş tek dokunuşla sonraki uygun işe geçer; kapanan/iptal
edilen iş kendi kendine yeniden başlatılmaz. Kaynak eksiği kısa mesajla gösterilir.

Yeni önizleme `--direct-review` ile ayrı
`/tmp/little-laundry-paid-care-direct-review/progress.json` kullanır; önceki QA
kaydı da normal oyuncu kaydı da korunur. Önceki kabul/hesap sayfasına ait
belge cümleleri tarihsel tasarımı anlatır; güncel giriş yukarıdaki doğrudan akıştır.
