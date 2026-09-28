# Little Laundry tasarım yenileme yol haritası

Bu belge tasarım yenilemesinin bağlayıcı planıdır. Yeni ekran, animasyon veya görsel üretimi aşağıdaki sıraya ve kabul ölçütlerine uymadan tamamlanmış sayılmaz.

## Hedef

Little Laundry, “Yaşayan Sakin Atölye” adını verdiğimiz sıcak, dokunsal ve öğretici bir çamaşır bakım dünyasına dönüşecek. Onaylanan ana referans, ilk üretilen zengin atölye konseptidir. Oyuncu her ekranda tek işi hemen anlayacak; oyun nesnesi arayüzden daha baskın olacak; bütün telefon ve tabletlerde aynı bilgi hiyerarşisi korunacak.

Başarı ölçütleri:

- Oyuncu ekrandaki ana eylemi üç saniye içinde ayırt edebilmeli.
- Kritik eylemler kaydırmadan görünmeli; ayrıntı ve koleksiyon ekranları kayabilir.
- Metin görsele gömülmemeli; Türkçe ve İngilizce aynı düzen içinde çalışmalı.
- 320×568 telefondan 1366×1024 tablete, iki yönelimde kırpılma ve üst üste binme olmamalı.
- Dokunma hedefleri en az 48×48 mantıksal piksel olmalı.
- Dekor, oyun nesnesinin silüetini veya hareket geri bildirimini bastırmamalı.

## Karar kaynakları

Çelişki halinde öncelik sırası şöyledir:

1. Oyun davranışı için [game-rules.md](game-rules.md)
2. Görsel dil ve responsive kararlar için [design-system.md](design-system.md)
3. Üretilecek bitmap görseller için [asset-prompt-guide.md](asset-prompt-guide.md)
4. Uygulama sırası ve tamamlanma kapıları için bu belge
5. Mevcut ekranların kaydı için [screen-gallery.md](screen-gallery.md)

`visual-direction.md` tarihsel bağlam ve mevcut varlık envanteridir; yeni kararların kaynağı değildir.

## Değişmez ürün ilkeleri

- Her oyun ekranı: durum → odak nesnesi → tek sonraki karar.
- Aynı anda yalnız bir ana yeşil eylem bulunur.
- Renk tek başına anlam taşımaz; simge, metin veya biçim onu destekler.
- Hata geri bildirimi cezayı, nedeni ve sonraki doğru hareketi birbirinden ayırır.
- Arayüz Godot içinde gerçek kontrollerle kurulur. Görsel üretim aracıyla hazırlanmış ekran görüntüsü, buton veya okunabilir metin doğrudan arayüz olarak kullanılmaz.
- Oyuncunun ilerlemesi, ekonomi dengesi ve oyun kuralları tasarım yenilemesi sırasında sessizce değiştirilmez.

## Uygulama aşamaları

| Aşama | Kapsam | Çıktı | Tamamlanma kapısı |
| --- | --- | --- | --- |
| 0 · Envanter | Mevcut ekranlar, SVG/PNG varlıklar, davranışlar | Galeri ve korunacak/değişecek listesi | Her ekranın sahibi ve durumu biliniyor |
| 1 · Temel | Tasarım sistemi, tokenlar, prompt standardı, cihaz matrisi | Bu dokümanlar, `design_tokens.gd`, responsive ölçüler | Testler tüm hedef ölçülerde geçiyor |
| 2 · Kabuk ve ana ekran | Üst bar, ana ekran, navigasyon, modal ve görev paneli | Yenilenmiş giriş ve genel bileşenler | İlk bakış hiyerarşisi ve güvenli alan kontrolü |
| 3 · Ana oyun döngüsü | Hisset, leke, hazırla, ayır, yıka, kurut, katla, teslim | Sekiz istasyonun yeni düzeni | Bir sipariş yalnız ekrandaki kontrollerle bitebiliyor |
| 4 · Meta alanlar | Leke Kitabı, Dolap, Oda, mağaza, ayarlar | Liste/detay kalıpları | Kilit, satın alma ve geri dönüş durumları tutarlı |
| 5 · Sanat ve hareket | Kıyafet, ürün, leke, oda, efekt ve hareket cilası | Onaylı varlık seti ve animasyon sözlüğü | Prompt kontrol listesi ve görsel QA geçiyor |
| 6 · Erişilebilirlik ve yerelleştirme | Kontrast, metin büyümesi, azaltılmış hareket, TR/EN | Erişilebilir varyantlar | Her cihaz sınıfında iki dil ve büyük metin kontrolü |
| 7 · Yayın sertleştirme | Performans, gerçek cihaz, görsel regresyon | Yayın adayı | Kritik hata yok; ekran matrisi imzalı |

## Yenileme sırası

Her aşamada çalışma sırası sabittir:

1. Akış ve durumlar doğrulanır.
2. Gri kutu yerleşim telefon ve tablette çözülür.
3. Tasarım tokenlarıyla bileşenler uygulanır.
4. Gerekli varlıklar prompt standardıyla üretilir veya repo içi SVG olarak çizilir.
5. Hareket ve ses eklenir.
6. Türkçe/İngilizce, safe-area ve cihaz matrisi test edilir.
7. Onaylanan ekran galeriye alınır.

## Cihaz doğrulama matrisi

Asgari otomatik ve görsel kontrol seti:

| Sınıf | Dikey | Yatay | Beklenti |
| --- | --- | --- | --- |
| Küçük telefon | 320×568 | 568×320 | Sıkı boşluk, 48 px hedef, kritik eylem görünür |
| Standart telefon | 390×844 | 844×390 | Varsayılan kompozisyon |
| Büyük telefon | 412×915 | 915×412 | Gereksiz ölçek büyümesi yok |
| Küçük tablet | 600×960 | 960×600 | Daha geniş sahne, okunabilir sütun |
| Tablet | 768×1024 | 1024×768 | Dikey tek odak, yatay iki bölge |
| Büyük tablet | 1024×1366 | 1366×1024 | İçerik aşırı yayılmaz; boşluk bilinçli kullanılır |

Ek olarak çentik, yuvarlak köşe ve ana ekran göstergesi için işletim sisteminin safe-area değerleri uygulanır. Klavye açılan geliştirici alanı dışında oyun ekranları sanal klavyeye bağlı olmamalıdır.

## Her ekran için kabul listesi

- Başlık, durum göstergeleri ve geri dönüş yolu doğru mu?
- Odak nesnesi ilk bakışta diğer katmanlardan ayrılıyor mu?
- Yalnız bir ana eylem mi var?
- Butonlar en az 48×48 mi ve aralarında yanlış dokunmayı önleyen boşluk var mı?
- 320×568 ve iki tablet yöneliminde kırpılma var mı?
- Türkçe ile İngilizce metin taşmadan sarılıyor mu?
- Başarı, hata, kilitli, devre dışı ve yükleniyor durumları var mı?
- Animasyon atlandığında veya azaltılmış hareket açıkken sonuç anlaşılır mı?
- Görsel varlık [asset-prompt-guide.md](asset-prompt-guide.md) kontrolünü geçti mi?
- Yeni ekran görüntüsü [screen-gallery.md](screen-gallery.md) içine işlendi mi?

## İlk sprint: temel ve kabuk

Bu sürümde başlayan işler:

- [x] Bağlayıcı tasarım yönü ve yol haritası
- [x] Görsel üretim prompt standardı
- [x] Ortak renk/ölçü token dosyası
- [x] Telefon/tablet boyut sınıfları ve yatay tablet genişliğinin açılması
- [x] Ana sanat referansının seçilmesi ve animasyon katman sözleşmesi
- [ ] Ana ekranın yaşayan atölye bileşen anatomisine taşınması *(kod tabanlı ilk geçiş ve ortam hareketi tamamlandı; nihai katmanlı sanat bekliyor)*
- [ ] Üst bar, görev paneli ve modal durumlarının tek bileşen ailesinde birleştirilmesi
- [ ] Cihaz matrisinden karşılaştırmalı ekran görüntüleri

Sonraki uygulama işi Aşama 2’dir: önce ana ekran ve genel kabuk yenilenecek; bu temel onaylanmadan sekiz oyun istasyonunun sanat üretimine geçilmeyecektir.

## Bekleyen ürün kararları

- **Su damlası / premium para birimi:** Onaylanan ilk konseptte altının yanında görülen su damlası, elmas benzeri ikinci para birimi adayı olarak not edildi. Ekonomiye uygulanmadı; kapsam, kazanma yolları, harcama alanları ve etik sınırlar ayrı görüşülecek. Ayrıntı: [economy-and-liveops.md](economy-and-liveops.md#karar-bekleyen-fikir-su-damlası).
