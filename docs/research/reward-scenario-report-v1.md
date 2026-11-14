# Ödül/net senaryo simülasyonu — v1

Çalıştırma: fix/29-comprehensive-regression, taban5759606. Kullanıcı kararıyla zararsız yanlış üründe yalnız kalite/doz cezası uygulanır. Başlangıç fixture'ından sonra gerçek GameState bakım, satın alma, raf, yıkama/kurutma/katlama/teslim eylemleri kullanılır; faz/adım geri alınmaz, ödül elle eklenmez. Üç ana koşuda oyun kendi siparişlerini ve hedeflerini üretir; sabit kahve set_order fixture'ı yoktur.

| Senaryo | Seed | İlk altın | Paket nakdi | Raf iş/altın | Ana brüt | Sarf C | Ana net | Son cüzdan | Teslim | Bölüm | Sonuç |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| perfect-main-only | 101 | 12 | 204 | 0 / 0 | 670 | 157.716667 | 512.283333 | 478 | 10 | 6 | completed |
| perfect-main-only | 202 | 12 | 192 | 0 / 0 | 670 | 144.433333 | 525.566667 | 490 | 10 | 6 | completed |
| perfect-main-only | 303 | 12 | 174 | 0 / 0 | 670 | 149.150000 | 520.850000 | 508 | 10 | 6 | completed |
| zero-stock-recovery | 404 | 0 | 204 | 12 / 60 | 670 | 150.883333 | 519.116667 | 526 | 10 | 6 | completed |
| one-mistake-per-order | 505 | 12 | 214 | 0 / 0 | 739 | 195.316667 | 543.683333 | 537 | 11 | 6 | completed |
| unpaid-first-order | 606 | 12 | 0 | 0 / 0 | 0 | 10.833333 | -10.833333 | 12 | 1 | 2 | one-delivery |
| zero-all-one-order | 707 | 0 | 50 | 10 / 50 | 30 | 10.833333 | 19.166667 | 30 | 1 | 2 | life-blocked |
| perfect-main-only | 404 | 12 | 154 | 0 / 0 | 670 | 150.883333 | 519.116667 | 528 | 10 | 6 | completed |
| perfect-main-only | 505 | 12 | 204 | 0 / 0 | 750 | 169.383333 | 580.616667 | 558 | 11 | 6 | completed |
| zero-stock-recovery | 707 | 0 | 254 | 12 / 60 | 750 | 167.983333 | 582.016667 | 556 | 11 | 6 | completed |

## Bulgular

- Üç gerçek tohumda yalnız ana işler altı bölümü tamamladı; son cüzdan 478–508 altın. Bu üç örnektir, bütün tohumların denge kanıtı değildir.
- Sıfır stok/altın koşusu bölüm sonuna kadar 12 gerçek raf işi / 60 altınla 10 teslim yaptı.
- Sipariş başına bir yanlış doz: 11 teslim, 537 altın, 5 can; sonuç completed. Onaylanan ürün/can düzeltmesi #29'da izlenir. Aktif eylemler süre0 kabul edildiği için bu her insan oyuncuda aynı sonuç veya kalıcı kilitlenme iddiası değildir.
- Ödemesiz teslim: sarf 10.833333, net -10.833333. Sıfır kaynak/can koşusu 10 gerçek raf işiyle paketi alıp mevcut siparişi teslim eder; sonraki siparişte can kapısını atlamaz.
- Eş tohumlu kontroller de çalışır: seed404 doğru başlangıç cüzdanı528, sıfır kaynak cüzdanı526; seed505 doğru bakım11 teslim/5 can, hatalı bakım11 teslim/5 can. Başlangıç altın/stok koşulları tabloda ayrı verilir; farklar yalnız stok etkisi diye yorumlanmaz.

## Denetlenebilir sipariş üretimi

- perfect-main-only / 101: seed dizisi `[59339390, 1219197910, 4026153112, 357526643, 1439366879, 3364899873, 12335626, 2701346142, 2056549408, 621990102]`; tarif dizisi `["coffee:dried", "oil:cotton", "wine:fresh", "grass:denim", "mud:denim", "ink:silk", "oil:wool,coffee:dried", "sweat:cotton,ink:silk,mud:denim", "rust:cotton,ink:silk,coffee:dried", "wine:set,oil:wool,ink:silk"]`.
  Can=5, yanlış doz=0, model saati ilerlemesi=3276 sn (aktif süre ölçümü değil).
- perfect-main-only / 202: seed dizisi `[1464048851, 1590716355, 824825621, 4089396658, 364900112, 2198509256, 2998748993, 673378114, 1921960417, 3946202263]`; tarif dizisi `["coffee:dried", "oil:cotton", "wine:fresh", "grass:denim", "mud:denim", "ink:silk", "oil:wool,oil:cotton", "sweat:cotton,ink:silk,oil:cotton", "rust:cotton,sweat:cotton,oil:cotton", "wine:set,grass:denim,oil:cotton"]`.
  Can=5, yanlış doz=0, model saati ilerlemesi=3276 sn (aktif süre ölçümü değil).
- perfect-main-only / 303: seed dizisi `[1797170600, 3366187278, 2926495413, 4119868252, 4268702059, 211180552, 1476670758, 625730001, 718553949, 4227340106]`; tarif dizisi `["coffee:dried", "oil:cotton", "wine:fresh", "grass:denim", "mud:denim", "ink:silk", "oil:wool,grass:denim", "sweat:cotton,coffee:dried,oil:cotton", "rust:cotton,grass:denim,sweat:cotton", "wine:set,mud:denim,oil:cotton"]`.
  Can=5, yanlış doz=0, model saati ilerlemesi=3683 sn (aktif süre ölçümü değil).
- zero-stock-recovery / 404: seed dizisi `[3105661821, 2011231611, 103363153, 849175716, 1307955167, 116945392, 1513579342, 3979180552, 1962813554, 1280864517]`; tarif dizisi `["coffee:dried", "oil:cotton", "wine:fresh", "grass:denim", "mud:denim", "ink:silk", "oil:wool,grass:denim", "sweat:cotton,grass:denim,oil:cotton", "rust:cotton,ink:silk,sweat:cotton", "wine:set,wine:fresh,mud:denim"]`.
  Can=5, yanlış doz=0, model saati ilerlemesi=3457 sn (aktif süre ölçümü değil).
- one-mistake-per-order / 505: seed dizisi `[3381001921, 3398013036, 1260826900, 2027478159, 1140727579, 2384515834, 2294036476, 1575664607, 1678897155, 452072282, 4028998646]`; tarif dizisi `["coffee:dried", "oil:cotton", "wine:fresh", "grass:denim", "mud:denim", "ink:silk", "oil:wool,oil:cotton", "ink:silk,wine:fresh", "sweat:cotton,mud:denim,grass:denim", "rust:cotton,mud:denim,coffee:dried", "wine:set,grass:denim,sweat:cotton"]`.
  Can=5, yanlış doz=11, model saati ilerlemesi=3954 sn (aktif süre ölçümü değil).
- unpaid-first-order / 606: seed dizisi `[3494754703]`; tarif dizisi `["coffee:dried"]`.
  Can=4, yanlış doz=0, model saati ilerlemesi=16 sn (aktif süre ölçümü değil).
- zero-all-one-order / 707: seed dizisi `[1649368218]`; tarif dizisi `["coffee:dried"]`.
  Can=0, yanlış doz=0, model saati ilerlemesi=16 sn (aktif süre ölçümü değil).
- perfect-main-only / 404: seed dizisi `[3105661821, 2011231611, 103363153, 849175716, 1307955167, 116945392, 1513579342, 3979180552, 1962813554, 1280864517]`; tarif dizisi `["coffee:dried", "oil:cotton", "wine:fresh", "grass:denim", "mud:denim", "ink:silk", "oil:wool,grass:denim", "sweat:cotton,grass:denim,oil:cotton", "rust:cotton,ink:silk,sweat:cotton", "wine:set,wine:fresh,mud:denim"]`.
  Can=5, yanlış doz=0, model saati ilerlemesi=3457 sn (aktif süre ölçümü değil).
- perfect-main-only / 505: seed dizisi `[3381001921, 3398013036, 1260826900, 2027478159, 1140727579, 2384515834, 2294036476, 1575664607, 1678897155, 452072282, 4028998646]`; tarif dizisi `["coffee:dried", "oil:cotton", "wine:fresh", "grass:denim", "mud:denim", "ink:silk", "oil:wool,oil:cotton", "ink:silk,wine:fresh", "sweat:cotton,mud:denim,grass:denim", "rust:cotton,mud:denim,coffee:dried", "wine:set,grass:denim,sweat:cotton"]`.
  Can=5, yanlış doz=0, model saati ilerlemesi=3954 sn (aktif süre ölçümü değil).
- zero-stock-recovery / 707: seed dizisi `[1649368218, 3746596074, 3391996020, 1234079162, 1521353980, 1572846515, 2327196110, 809704649, 516866954, 1579883615, 1662653654]`; tarif dizisi `["coffee:dried", "oil:cotton", "wine:fresh", "grass:denim", "mud:denim", "ink:silk", "oil:wool,oil:cotton", "coffee:dried,wine:fresh", "sweat:cotton,mud:denim,wine:fresh", "rust:cotton,ink:silk,oil:cotton", "wine:set,mud:denim,ink:silk"]`.
  Can=5, yanlış doz=0, model saati ilerlemesi=3954 sn (aktif süre ölçümü değil).

## Kapsam ve anlam

- İlk üç satır gerçek yeni kurulumdaki 12 altın / 4 gliserin / 6 sabun ile başlar; diğer ürünler sıfırdır. Reklam, IAP veya yan gelir olmadan altı bölüm hedeflenir. Bölüm altınla açılmaz.
- zero-stock-recovery sıfır stok/altın ve 5 canla başlar; gerçek raf işleri yalnız paket bütçesi eksikken kullanılır. zero-all-one-order ayrıca 0 can ve bitmiş günlük reklam hakkıyla başlar; mevcut siparişten sonra yeni siparişin can kapısında durduğu doğrulanır. Sonsuz can veya fazladan can hibesi yoktur; mevcut doğal yenilenme kuralı model saatinde aynen çalışır.
- Hatalı ürün mümkünse her siparişte bir kez gerçekten tüketilir; doğru bakım ardından sürer. unpaid-first-order'da 25 yanlış katlama girdisiyle kalitesi düşen ilk sipariş gerçekten teslim edilir; negatif net gizlenmez.
- C yalnız gerçek ana bakım doz değeridir, paket nakdi değildir. Cüzdan = ilk altın + ana brüt + raf altını − paket nakdi. Ana net = ana brüt − C; raf sarfı0 olduğu için rafın kendi neti brütüne eşittir. Artan stokun değeri nedeniyle ana net ile son cüzdan aynı sayı olmak zorunda değildir.
- Test-only saat alt sınıfı yalnız _resolve_time kaynağını değiştirir; tüm örtük çağrılar aynı monoton çizgidedir. Her yıkama gerçek bitiş zamanına ilerletilir, doğal can yenilenmesi bastırılmaz; aktif eylemler için süre tahmini eklenmez. Bu bir süre ölçümü veya insan oynanışı değildir. Yavaş/erişilebilir oynama, net altın/dakika, kira/kapasite, dört rastgele iş ve provider fiyatları bu raporda yoktur.
- Her döngü sınırlıdır (40 sipariş, bakımda500 adım, eksik paket başına100 raf işi); başarısız alım ilerlemeden dönmez. wallet-blocked/life-blocked sonuçları hata gizlemek için para eklenmeden raporlanır.

Doğrulama: 10 senaryo iki kez çalıştı; 2970 invariant kontrolü, 0 hata. Rapor ancak hatasız koşuda yazılır.
