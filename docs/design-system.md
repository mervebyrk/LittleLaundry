# Little Laundry tasarım sistemi

> Güncel esas referans: [kullanıcının seçtiği görsel](art-direction/v0.3.0/approved-style/user-selected-reference.png). Önceki S1/S2 etiket eşleştirmesi düzeltildi. Belirgin konturlar, çoğunlukla düz renk, sade gölge ve hafif kâğıt dokusu korunur; yoğun yağlıboya/gerçekçi3D referans sayılmaz. [Güncel sözlük](art-direction/v0.3.0/style-dictionary.md).

## Kuzey yıldızı: Yaşayan Sakin Atölye

Oyun, temizliği hız ve baskı üzerinden değil özen, merak ve küçük ustalıklar üzerinden hissettirmeli. Görsel dil sıcak bir butik çamaşır atölyesi ile resimli bir hikâye kitabının birleşimidir: inandırıcı ahşap, kumaş, emaye ve bitki dokuları; yumuşak gün ışığı; zengin fakat düzenli bir 2.5D diorama hissi.

Üç ana sıfat: **sıcak, yaşayan, dokunsal**. Arayüz ilk bakışta anlaşılır kalır.

Ana görsel referans [ilk üretilen sıcak atölye konseptidir](concepts/cozy-atelier-reference-v01.png). Bu referansın ışığı, malzeme zenginliği, bitkileri ve yaşanmışlık hissi alınır; görsele gömülü metinleri, aşırı büyük marka alanı ve oyun dışı sayaçları alınmaz.

Kaçınılacak yönler: steril beyaz uygulama görünümü, parlak plastik mobil oyun 3B’si, karanlık/dramatik fotogerçekçilik, neon, sahte reklam estetiği, her bilgiyi ayrı karta koymak ve dekoratif ayrıntıyla oyun nesnesini boğmak.

## Görsel katmanlar

1. **Arka oda:** duvar, pencere ışığı ve ana mimari; düşük hareketli veya sabit.
2. **Orta dekor:** raf, havlu, bitki, sepet ve masa; oyunu çevreler ama kapatmaz.
3. **Oyun nesnesi:** en net silüet ve en yüksek yerel kontrast. Kıyafet, makine veya sepet burada yaşar.
4. **Etkileşim:** parmak izi, yön oku, leke değişimi, köpük ve seçim çerçevesi. Hareketin sonucunu gösterir.
5. **Ön atmosfer:** hafif yaprak, ışık ve gölge katmanları; dokunmayı engellemez.
6. **Arayüz:** kâğıt yüzeyler, kısa metinler ve gerçek Godot kontrolleri. Görsele gömülü metin kullanılmaz.

## Renk rolleri

Kod karşılığı `scripts/design_tokens.gd` dosyasındadır. Ekran içinde yeni hex değeri eklemek yerine önce semantik bir rol tanımlanır.

| Rol | Değer | Kullanım |
| --- | --- | --- |
| Mürekkep | `#463A57` | Ana metin ve simge |
| Erik | `#624C71` | Başlık, seçili navigasyon, vurgu |
| Kâğıt | `#FFF9EF` | Kart ve görev yüzeyi |
| Krem | `#F6EBD9` | Yardımcı sıcak yüzey |
| Atölye yeşili | `#5D9678` | Ana eylem ve başarı |
| Koyu yeşil | `#3F6F59` | Yeşil üstünde koyu vurgu |
| Kehribar | `#D89D32` | Sıradaki adım, ödül, bekleme |
| Mercan | `#C75D53` | Hata ve can kaybı |
| Lavanta duvar | `#EADDE8` | Genel oda zemini |
| Sıcak duvar | `#F2E3D8` | Bakım ve katlama |
| Serin duvar | `#DEEBEF` | Yıkama ve kurutma |
| Ahşap zemin | `#D7AA82` | Mekânsal alt katman |

Ana yeşil yalnız yapılabilir ana eylemde kullanılır. Kehribar hata rengi değildir. Mercan yalnız sorun, zarar veya geri alınması gereken kararda görünür.

## Tipografi

Tek aile Nunito Variable’dır. Gövde ağırlığı 600, vurgu 800, başlık 900’dür.

| Stil | Telefon | Tablet | Kullanım |
| --- | --- | --- | --- |
| Büyük başlık | 28–30 | 32 | Ana ekran ve bölüm girişi |
| Görev başlığı | 20–22 | 24 | O anki tek iş |
| Gövde | 14–16 | 16 | Yönerge ve açıklama |
| Yardımcı | 12–13 | 13–14 | Stok, süre, kilit şartı |
| Düğme | 15–16 | 16 | Kısa fiil veya fiil grubu |

Başlıklar en fazla iki satır, düğmeler mümkünse tek satırdır. Büyük harfli uzun metin kullanılmaz. Sayılar tabular görünüm gerektiren sayaçlarda sabit genişlikte alan içinde tutulur.

## Boşluk, biçim ve dokunma

- Temel boşluk ritmi: 4, 8, 12, 16, 24, 32.
- Dış pay: küçük telefonda 12, telefonda 16, küçük tablette 24, büyük tablette 32.
- Dokunma hedefi: en az 48×48.
- Düğme köşesi: 16; ana kart köşesi: 24.
- Sınırlar 1–2 px ve düşük kontrastlıdır. Gölge yalnız katman ayrımı gerektiğinde kullanılır.
- Yan yana kararlar arasında en az 8 px bulunur.

## Responsive yerleşim modeli

Yerleşim cihaz adına değil mevcut alana göre karar verir.

- **Compact:** kullanılabilir genişlik 600’den az. Dikeyde sahne üstte, görev paneli altta. Yatay telefonda iki bölge kullanılır; görev paneli en az 280 px kalır.
- **Medium:** 600–839. Dikey tablette okunabilir tek sütun; yatayda sahne ve görev paneli yan yana.
- **Expanded:** 840 ve üzeri. Yatay tuval en fazla 1180 px, dikey içerik en fazla 760 px. Boşluk büyür; metin ve düğmeler orantısız büyümez.

Dikey düzende kritik görev paneli kaydırma alanından ayrıdır. Uzun liste ve detay ekranları kayabilir. Yatay düzende sahne solda, karar alanı sağdadır; okuma sırası ve klavye odağı da bunu izler.

## Ekran anatomisi

### Ana ekran

- Üstte marka, can/altın ve ayarlar.
- Ortada yaşayan ama etkileşimsiz atölye sahnesi.
- Altta mevcut siparişin tek özeti ve tek ana eylem.
- Leke Kitabı, Dolap ve Oda ikincil hedeflerdir; kilitliyse açılma koşulu görünür.

### Oyun ekranı

- Üst şerit: geri, kısa ekran adı, can ve altın.
- İnce yol göstergesi: mevcut aşama; metin duvarı değil.
- Sahne: tek büyük oyun nesnesi ve doğrudan hareket geri bildirimi.
- Görev paneli: görev başlığı, bir cümle yönerge, seçenekler ve ana eylem.
- Yardım: `?` ile açılır; ilerlemeyi değiştirmez.

### Liste ve detay

Liste kartı yalnız ad, durum ve bir ayırt edici görsel taşır. Açıklama ve satın alma ayrı detay sayfasındadır. Tabletlerde liste/detay iki sütun olabilir; telefonda geri dönüşlü tek sütundur.

### Modal

Modal yalnız karar gerçekten akışı kesiyorsa kullanılır: can kuralı, tarif gösterimi, satın alma doğrulaması. Bilgilendirme tost veya görev paneli içinde kalır.

## İllüstrasyon dili

- Stilize 2.5D hikâye kitabı dioraması; yarı gerçekçi malzeme, yumuşak boyalı yüzey ve el işi sıcaklığı.
- Ahşap damarı, havlu havı, kumaş örgüsü, hasır ve mat emaye okunur; mikro ayrıntı mobil ölçekte gürültüye dönüşmez.
- Dış silüet temiz; nesneler gerçekçi hacme sahip olsa da parlak plastik gibi görünmez.
- Işık sol üstten sıcak gün ışığıdır. Pencere ışığı ve yumuşak temas gölgeleri mekânı kurar; neon ve sert sinema ışığı yoktur.
- Oyun nesneleri ön veya hafif üstten görünür; perspektif bütün set boyunca tutarlıdır.
- Kıyafetler tam görünür ve çevresinde animasyon için pay bırakır.
- Leke, ürün ve kumaş küçük ekranda yalnız biçimle de ayrışabilmelidir.
- UI metni, logo, marka, filigran, el ve gereksiz aksesuar varlığa gömülmez.
- Bitki, havlu, lamba ve makine kapağı gibi hareket edecek parçalar birleşik arka plana gömülmez; ayrı katman üretilir.

Basit ikonlar, kontrol yüzeyleri ve tekrarlanabilir şekiller kod/SVG olarak üretilir. Bitmap üretimi oda atmosferi, kumaş dokusu veya organik efekt gibi gerçekten resimsel varlıklar içindir.

## Hareket dili

- Hızlı durum tepkisi: 140 ms.
- Standart arayüz geçişi: 240 ms.
- Oyun nesnesi yerleşme hareketi: 420–520 ms.
- Dokunsal işler mevcut oynanış süresini korur; hareket sonucu işlem başlamadan önce belirsiz bırakılmaz.
- Eğriler nesnenin ağırlığını hissettirir: hızlı başlangıç, yumuşak yerleşme ve çok küçük ikincil salınım.
- Ortam hareketleri 4–8 saniyelik yavaş döngülerdir: yaprak salınımı, lamba ışığı, çalışan makine tamburu. Aynı anda en fazla iki dikkat çekici ortam hareketi görünür.
- Ürün, leke, kıyafet ve efekt animasyonları aynı kamera/perspektif, ışık yönü, anchor ve ölçeği korur.
- Azaltılmış hareket modunda konum animasyonu kısa solma/ölçek değişimine dönüşür; oyun bilgisi kaybolmaz.

## Erişilebilirlik

- Normal metin ve zemini en az 4.5:1, büyük metin ve kritik şekiller en az 3:1 kontrast hedefler.
- Renk körlüğüne karşı sepet, durum ve sonuçlar simge/etiketle desteklenir.
- Haptik ve ses hiçbir zaman tek geri bildirim kanalı değildir.
- Süreli yıkama dışında arayüz kararları zaman baskısı yaratmaz.
- Metin büyüdüğünde kartlar dikey genişler; sabit yükseklikte metin kırpılmaz.
