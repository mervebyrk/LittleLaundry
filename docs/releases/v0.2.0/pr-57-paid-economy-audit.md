# #57 — Ücretli bakımın tekrarlı stok/cüzdan araştırması

Issue: https://github.com/mervebyrk/LittleLaundry/issues/57
Üst iş: #15. Branch `issue/57-paid-economy-audit`, upstream yok.
Taban/hedef: `release/v0.2.0@3da3437` (onaylı #56 birleşimi).
Uygulama/rapor kaynağı: `528a8d5`.
Yeni araştırma PR'ı ayrıca inceleme/onay bekler; release'e alınmış sayılmaz.

## Sonuç ve kapsam

Önceki tek-tarif ücret tablosu çok sayıda gerçek paket yenilemesinin cüzdanla
ilişkisini göstermiyordu. Yeni `simulate_paid_economy.gd` gerçek ana siparişler,
ücretli işler ve raf gelirleriyle dört senaryoyu iki kez çalıştırır. 30'ar ana
sipariş: yalnız ana işler, iki farklı tohumda ana+ücretli işler ve düzenli iptal.
Toplam120 ana teslim/180 ücretli tamamlanma ve6 gerçek doz sonrası iptal vardır;
12 varyantın tamamı görülür. Tüm senaryolar0 altın ve0 stokla başlar.

Cüzdan = ana brüt + bakım brüt + raf geliri − gerçek paket nakdi.
Kalan stok değeri = başlangıç stok değeri + paket nakdi − gerçek ana/yan sarf.
Net varlık = cüzdan + kalan stok değeri. İptal dozları da sarfa dahildir.
Doğru tamamlanan her bakımın sabit ücreti gerçek sarfın en az5 altın üzerindedir.
Tekrar olay ödemez; müşteri/adım/stok her ücretli adımda JSON'dan geri yüklenir.
Kaynak ana sipariş kotası gerçek teslim/reset döngüsünde kontrol edilir.

Başlangıçtaki tüm içerik erişimi, bilinen tarifler ve2 tarihsel teslim sayacı
araştırma fikstürüdür. Hedefler tamamlandı sayılmaz. Sonrasında yalnız gerçek oyun
eylemleri vardır; altın/doz hibesi veya faz atlama yoktur. Aktif eylemler model
süresinde0 kabul edilir; gerçek makine bitişi ve doğal can saati korunur.

Rapor: `docs/research/paid-economy-scenarios-v1.md`. Rapor yalnız bütün denklemler
geçerse yazılır. Aynı tohumda sonuçların eşitliği UUID'ler hariç gerçek sayısal
satırlar üzerinde aranır. Eş seed modları aynı yan iş etkisinin temiz nedensel
karşılaştırması değildir: bakım ustalığı sonraki sepetin dolgusunu değiştirebilir.

## Test

İlk tek başına koşu:4 satır iki kez,180 ücretli iş,11646 kontrol/0 hata.
Bütün model regresyonu23/23 geçti. Son rapor sunumuyla yeni simülasyon ayrıca tekrar11646/0 geçti. Kanıt: `docs/testing/paid-economy-audit/`.
Ana rezervin sıfır olmadığı askıda bakım sınırı mevcut paid-care/paid-stock
model gruplarıyla kontrol edilir; uzun senaryoda ana bakım önce tamamlanır.

Üretim kodu/ekonomi sabitleri/arayüz değişmedi. Bu nedenle yeni bir native UI
akışı icat edilmez. Birleşmiş taban3da3437'nin InputEvent regresyonu ayrı release
raporunda izlenir; yeni araştırmanın insan oynanışı sayılmaz.

## Sınır ve kalan üst işler

Bu alt issue yalnız tekrarlanabilir model araştırmasıdır. İnsan aktif süresi,
net altın/dakika, hata yapan/yavaş oyuncu örneklemi, gerçek telefon, dört yeni iş,
reklam/IAP/kira/kapasite duyarlılığı veya nihai fiyat optimizasyonu değildir.
#15/#7 ve geniş #8 bunlar için açık kalır. Bu paket üretim fiyatı değiştirmez.
PR onaylanmadan release'e birleştirilmez. Main/tag/yayın yoktur.

## Sonraki kullanıcı onayı ve gerçek birleşim

Kullanıcı diğer açık işleri de release’e birleştirmeyi açıkça istedi. PR #58
771d540 ile release/v0.2.0’a alındı. Önceki açık/inceleme/birleşmedi ifadeleri
geliştirme geçmişidir. Güncel ortak test ve scope: [birleşim raporu](remaining-integration-report.md).
Main/tag/yayın yoktur; geniş üst issue kapsamları otomatik kapatılmaz.
