# Ücretli bakımın tekrarlı ekonomi simülasyonu — v1

#57 / #15. Üretim fiyatı/ücreti değiştirilmedi. Her satır iki kez aynı tohumla çalıştırılır.

| Mod | Seed | Ana iş | Bakım | İptal | Ana brüt | Bakım brüt | Sarf toplamı | Paket nakdi | Raf iş/altın | Cüzdan | Kalan stok değeri | Net varlık |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| main-only | 101 | 30 | 0 | 0 | 2840 | 0 | 636.383333 | 745 | 12 / 60 | 2155 | 108.616667 | 2263.616667 |
| with-paid | 101 | 30 | 60 | 0 | 2870 | 811 | 1168.966667 | 1245 | 12 / 60 | 2496 | 76.033333 | 2572.033333 |
| with-paid | 202 | 30 | 60 | 0 | 2870 | 836 | 1164.750000 | 1215 | 14 / 70 | 2561 | 50.250000 | 2611.250000 |
| with-cancellation | 303 | 30 | 60 | 6 | 2870 | 818 | 1240.100000 | 1281 | 22 / 110 | 2517 | 40.900000 | 2557.900000 |

## Kapsam ve yorum

- Başlangıç fixture’ı:0 altın/stok,5 can; tüm katalog erişimleri ve bilinen tarifler,2 tarihsel teslim sayacı. Bölüm hedefleri tamamlanmış sayılmaz. Bu yeni oyuncunun erişim veya insan oynanışı testi değildir.
- Sonrasında yalnız gerçek ana bakım, raf, paket alımı, ücretli bakım, makine, kurutma, katlama, teslim ve reset kullanılır. Her ücretli adımda gerçek JSON kayıt/yükleme vardır. İptal ilk gerçek dozdan sonra yapılır; iade/ücret yoktur.
- Model saati yalnız gerçek makine bitişine ilerler. Aktif hareketler süre0 kabul edilir: altın/dakika, insan kolaylığı veya makine bekleme süresine kaç iş sığdığı ölçülmez.
- Cüzdan = ana brüt + bakım brüt + raf geliri − paket nakdi. Sarf değeri tekrar cüzdandan kesilmez. Net varlık = cüzdan + kalan dozların kesirli paket değeri. İptal dozları sarfa dahildir.
- Eş seed ana sipariş sayısını kontrol eder; ücretli bakım ustalığı sonraki sepetin dolgu seçimini etkileyebilir. Mod farkları yalnız yan gelir etkisi diye yorumlanmaz.
- İptal dahil toplam netin her zaman5 altın olması beklenmez. En az5 kuralı yalnız doğru tamamlanmış tek bakım sözleşmesidir.
- Bu120 gerçek model teslimi ve 180 tamamlanmış bakımın tekrarlanabilir örneğidir; tüm tohumlar, insan süresi, fiyat optimizasyonu, reklam/IAP, kira ve kapasite dengesi değildir. #15 ve #7 bu kabuller için açık kalır.

## Bakım geliri ve gerçek sarf

Tek-tarif ücretleri [paid-care-fees-v1.md](paid-care-fees-v1.md) içinde korunur. Aşağıdaki bakım sarfına iptal edilen işlerin dozları da dahildir; paket nakdiyle karıştırılmaz.

- main-only / 101: bakım brütü0, bakım sarfı0.000000, bakım neti0.000000 altın.
- with-paid / 101: bakım brütü811, bakım sarfı495.916667, bakım neti315.083333 altın.
- with-paid / 202: bakım brütü836, bakım sarfı520.516667, bakım neti315.483333 altın.
- with-cancellation / 303: bakım brütü818, bakım sarfı531.133333, bakım neti286.866667 altın.
- main-only / 101 varyant sayıları: `{}`.
- with-paid / 101 varyant sayıları: `{"coffee:dried":7,"coffee:fresh":4,"grass:denim":4,"ink:cotton":5,"ink:silk":1,"mud:denim":9,"oil:cotton":2,"oil:wool":8,"rust:cotton":4,"sweat:cotton":7,"wine:fresh":5,"wine:set":4}`.
- with-paid / 202 varyant sayıları: `{"coffee:dried":6,"coffee:fresh":6,"grass:denim":6,"ink:cotton":3,"ink:silk":3,"mud:denim":6,"oil:cotton":5,"oil:wool":6,"rust:cotton":1,"sweat:cotton":6,"wine:fresh":5,"wine:set":7}`.
- with-cancellation / 303 varyant sayıları: `{"coffee:dried":5,"coffee:fresh":5,"grass:denim":9,"ink:cotton":3,"ink:silk":4,"mud:denim":8,"oil:cotton":3,"oil:wool":2,"rust:cotton":8,"sweat:cotton":4,"wine:fresh":6,"wine:set":3}`.
