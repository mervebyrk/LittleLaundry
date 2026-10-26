# Little Laundry · V03 UI/UX tasarım keşfi

> **Durum: Direction C pastel onaylandı — ayrıntılı ekran incelemesi bekliyor; çalışma zamanına uygulanmadı.** Bu klasördeki PNG'ler görsel inceleme artefaktıdır, oyun sahnesi/scripti veya üretim asset'i değildir. Mevcut kirli çalışma korunmuştur.

## İnceleme panoları

| Yön | Görsel | Kısa tanım |
|---|---|---|
| **A · Bakım Tezgâhı** | [PNG](board-a-care-bench.png) | Sıcak ama oda-merkezli olmayan editoryal bakım masası; ürün, kumaş ve tarif anlatımı önde. |
| **B · Lekeyi Çöz** | [PNG](board-b-clean-lab.png) | Kontrastı güçlü, oyuncu/operasyon odaklı temiz laboratuvar; akış, risk ve kapasite önde. |

**Görsel inceleme notu:** Panolar Imagegen ile üretilmiş sanat/UI yönü örnekleridir. Görsellerdeki fiyat, stok ve seviye değerleri bağlayıcı değildir. Tuz türleri seçimi, seviye yıldızları veya kurutma makinesi gibi üretim sırasında çıkan ayrıntılar mevcut oyuna yeni mekanik ekleme önerisi değildir. Onaylanan stilin ayrıntılı ekranları aşağıdaki gerçek katalog ve akış envanterine göre çizilecektir.

Ek yalnız atmosfer araştırmaları: [A](direction-a-workbench-atmosphere.png), [B](direction-b-lab-atmosphere.png). Kaynak düzen taslağı: `review-boards.html` (Chrome headless bu sandbox’ta 134 ile kapanıp PNG üretemedi; PNG panolar Imagegen ile ayrıca üretildi ve denetlendi).

### Yön A — “Bakım Tezgâhı”

- **Dil:** koyu lacivert + fildişi çalışma yüzeyi, fırçalanmış metal/keten, adaçayı ana eylem.
- **Vaat:** leke çözme bir “bakım ritüeli”; ürünün ne yaptığı, kumaşa neden uygun olduğu ve hareketin nedeni okunur.
- **En iyi olduğu yer:** ürün dolabı/detayı, Leke Kitabı, ilk leke öğretimi, bakım ve teslim sonuçları.
- **Risk:** koyu atmosfer varlığı telefonlarda kalabalıklaşabilir; dekor kesinlikle sadece arka atmosfer katmanı olmalıdır.
- **Koruma kuralı:** ana ekranda oda resmi yok; bakım ekranında ise görsel zemin UI’ın/kararların konumunu belirlemez.

### Yön B — “Lekeyi Çöz”

- **Dil:** midnight teal + buz beyazı, mint durumlar, mercan ana eylem/risk, oyuncak-3B araç dili.
- **Vaat:** oyuncu o an neyin beklediğini, hangi riski aldığını, stok/timer/kuyruğu anında görür.
- **En iyi olduğu yer:** istasyon panosu, yıkama bekleme, ekipman/yükseltme, kumaş testi, mobil okunurluk.
- **Risk:** fazla parlak efekt çocuk oyunu izlenimi yaratabilir; gerçek ürün bilgisi yüzeyde ve sakin tutulmalıdır.
- **Koruma kuralı:** glow yalnız etkileşim durumu için; süre, risk ve CTA aynı renkle anlamlandırılmaz.

> **Öneri:** temel sistem için **B’nin bilgi hiyerarşisi**, ürün/kitap detaylarında **A’nın malzeme ve açıklama tonu**. Kullanıcı iki tam yönün birini de seçebilir; hibrit yalnız açık onayla hazırlanır.

## V03 ürün ilkeleri

1. **Oda ≠ iş alanı.** Lobi, iş akışını açan bir merkez sayfasıdır; dekoratif oda yalnız bağımsız/ölçeklenebilir atmosfer olabilir. Bakım/yıkama/kumaş kararlarında arka plan koordinatına konan prop veya kâğıt panel yoktur.
2. **Üç katman:** `Uygulama kabuğu` (safe area, üst bilgi, geri) → `mantıksal sahne` (tek giysi/makine/sepet) → `karar yüzeyi` (tek görev, tek CTA, seçenekler). Sahne ve karar yüzeyi bağımsız responsive container’lardır.
3. **Bir faz, bir birincil eylem.** Seçim yapma + uygulama iki kontrollü ise yalnız doğru sıradaki kontrol birincildir; diğerleri ikincildir/bağlama göre pasiftir.
4. **Bilgi cezadan önce gelir.** Kumaş, leke durumu, beklenen etkiler ve güvenlik riski seçimin yanında; Leke Kitabı her zaman ücretsiz ve cezasızdır.
5. **Operasyon görünürdür.** Stok doz, bir sonraki makine boşluğu, aktif timer, askı/raf kapasitesi ve bekleyen iş tek sistem durum alanında görünür.
6. **Gerçek oyun mantığı korunur.** İki kumaş testi, hassas program, açık→koyu yıkama sırası, kurutma konumu, kalite yüzdesi, can sınırı, teslimin her zaman kabul edilmesi değişmez.

## Mimari / responsive karar

| Bölge | Telefon dikey | Geniş/yatay | Uygulama notu (onay sonrası) |
|---|---|---|---|
| Uygulama kabuğu | Üstte 56–64dp bilgi satırı, altta güvenli alan | Sol/sabit bilgi şeridi veya üst satır | `Control` full-rect + safe area; ayrı `CanvasLayer` değil tek UI kökü |
| Mantıksal sahne | İçeriğe göre 36–48vh, sabit **aspect** kutusu | Sol 56–62%, 1:1–4:3 sahne | `AspectRatioContainer`; giysi/istasyon kendi yerel koordinatında |
| Karar yüzeyi | Sahnenin altında, kaydırılabilir; CTA dipte | Sağ 38–44%, sabit eylem altı | `MarginContainer` + `ScrollContainer` + `VBoxContainer` |
| Seçenekler | 1 sütun / 2 küçük araç kartı | 2–3 sütun | En az 48×48dp hedef; uzun TR metninde artan yükseklik |
| Modal | Alt sayfa veya merkez diyalog | Merkez 560–680dp | Modalın kendi scroll’u; arka oda prop’ına bağlı değil |

Bu model, mevcut “sahne resmi üstüne mutlak prop/paper koordinatı” kırılganlığını çözer: UI yükseklik değişse dahi makine/masa veya buton zemin çizgisini paylaşmaz; her biri kendi kapsayıcısında yeniden akar.

## Ortak tasarım tokenları (öneri)

- **Yazı:** Nunito korunur; başlık 24/30, bölüm 18/24, gövde 15/21, mikro 12/16. Sayısal timer için tabular figure.
- **Yarıçap:** kart 20, kontrol 14, pill 999; gölge yalnız katman ayrımı için.
- **Durumlar:** başarı/uygun `#48A889`; birincil A `#386F65`, B `#FF755F`; bilgi `#2D86C9`; uyarı `#C9792E`; hasar `#C84D53`; nötr `#6A7480`.
- **Erişilebilirlik:** renk + ikon + kelime; timer için `02:14 kaldı`; düşük stok için `1 doz · düşük`; azaltılmış hareket seçeneği; kontrast AA; hiçbir kural yalnız renk/gölge ile verilmez.

## Tam ekran / alt sayfa / modal envanteri

Aşağıdaki liste, `main.gd`, `tools/capture_ui.gd`, `game-rules.md`, katalog ve ekonomi kurallarındaki **mevcut işlevleri** kapsar. “V03 çözümü” yeni oyun mekaniği değil, sunum/kabuk tasarımıdır.

| Alan | Mevcut durum / sayfa | V03 bilgi ve birincil eylem | A/B eşlemesi |
|---|---|---|---|
| Lobi | İlk giriş, devam eden sipariş, yıkama sürerken lobi | Aktif iş kartı + 1 CTA: `Siparişi aç`/`Devam et`/`Fişi aç`; yan durumlar: stok, makine, kitap | A sıcak görev kartı / B komuta merkezi |
| Bakım: Hisset | 4 test, en fazla 2; kumaşı adlandırma; lamba kısa yolu | Tek test CTA, sonra `Kumaşı seç`; sonuç/kanıt ve ipek-yün risk bandı | B ana örnek; A sakin kart |
| Bakım: Leke formülü | Ürün seçimi → uygula → hareket → tekrar; yeni leke tarifi | Giysi + leke + kumaş + adım şeridi; ürün kartında doz/etki/uyumluluk; tek CTA `Uygula` veya hareket | A ana örnek / B hızlı varyant |
| Bakım: tarif film / kitap açılışı | Yeni leke otomatik gösterim, yeniden oynatma | Full-screen değil sahne üstü sheet; `Atla`, `Tekrar izle`, 1–2 kısa neden | A kitap/film |
| Bakım: stok kesintisi | Bitmiş ürün, reklam/mağaza/dolap | Karar kaybı yok: `1 doz al`, `Rafı doldur`, `Dolaba git`; günlük reklam hakkı sayısız değil açık | A dolap / B durum chip |
| Bakım: kural kartı | İlk yanlış ürün/kurutma uyarısı, can kuralı | Risk kartı: “Bu siparişte uyarı”; gelecek sonuç; `Anladım` | B yüksek kontrast |
| Hazırla | Cep, kapama/etiket, ters çevir | Dikey 3 görev; yalnız sıradaki açık, bir eylem | A materyal close-up |
| Ayır | Beyaz/Renkli/Koyu; sürükle/dokun | Tek parça + üç hedef; seçilince net onay; kalite etkisi yardımda | B kontrol hassasiyeti |
| Yıkama seçimi | Açık→koyu yük; Normal/Hassas; makine seçimi/kiralama | “Sıradaki doğru yük” kartı; program açıklaması, hassas parça etiketi; tek `Yükü başlat` | B akış |
| Yıkama bekleme | 3 dk, uygulama kapalı ilerler, diğer makineler/hızlı işler | Sayaç + hangi yük + ilk boş makine + opsiyonel hızlı bakım; ana CTA bağlama göre | B akış / A sakin mola |
| Kurut | Güneş, gölge, düz serme; askı kapasitesi | Giysi/kumaş + uygun yer görünür; tek `Buraya yerleştir` | A eğitim tonu |
| Katla | Yönlü sürükleme / dokunma alternatifi; raf kapasitesi | Net yön çizgisi, ilerleme, tek sonraki kat; “dokunarak katla” erişilebilir alternatifi | A fiziksel kumaş |
| Teslim | Müşteri, parça kalite/ücret, toplam; ödeme sıfır olabilir | Fiş: %/altın parça satırları; kötü sonuç açıklaması; tek `Yeni sipariş` | A makbuz |
| Leke Kitabı | Liste, kilitli/açık lekeler, detay, tarif | Keşif sayacı, filtre (leke/kumaş), tarif + neden + kaçın; `Tarifi izle` | A ana örnek |
| Bakım Defteri | Kusursuz teslimle açılan kumaş kartları + detay | Kumaş özellikleri, yıka/kurut/kaçın; kart ilerleme | A |
| Tuzaklar | Can/yüzde kaybettiren hatalar | Risk matrisi: etkisi, önleme, “ilk karşılaşmada uyarı” bağlamı | B |
| Temizlik Dolabı | 10 ürün, stok, ürün detayı, raf doldurma | Ürün aileleri, stok/doz, detay: kullanıldığı lekeler + kumaş güvenliği + fiyat/paket | A ana örnek |
| Çamaşır Odası | bakım/yıkama/kurut/katla istasyonları; kapasiteler | 4 istasyonlu operasyon panosu; sadece bir sonraki anlamlı hedef vurgulu | B ana örnek |
| Ekipman | Çekmece, lamba, minder; kiralık makineler; askı/raf yükseltmesi | Etki → maliyet → satın alma; kozmetik ile fonksiyon ayrımı; kira bitişi | B ana örnek |
| Mağaza | altın, can, başlangıç paketi, 10 raf paketi; test satın alma | Ayrı `Kaynaklar`/`Raf doldur` tabları; gerçek para etiketi sağlayıcıdan gelene kadar “test” | B netlik |
| Reklam / satın alma | Test reklamı, onay, başarısız/yüklenemedi, ödül | Açıkça opsiyonel; ödül/limit/iptal sonucu; asla ana bakım CTA’sı ile yarışmaz | ortak |
| Ayarlar | TR/EN, ses, titreşim, bildirim, geliştirici | Bölümlü liste, geri alınabilir toggle, dil taşma denetimi | ortak |
| Bildirim / geri dönüş | Makine boş / can dolu mock bildirimi | Küçük inbox/toast; ilgili istasyona tek derin bağlantı | B |
| DEV | geliştirme sekmesi/araçları | Yayın kabuğundan tamamen ayrı; tasarım panolarında yok | ortak |

## Gerçek katalog: ürün tasarım gereksinimleri

Her ürün kartında **isim, doz, paket fiyatı (oyun altını), işlev, güvenlik ve ilgili tarifler** bulunur. Ürünler “renkli şişe seçimi” değil; isim + ikon + malzeme ipucu ile ayırt edilmelidir.

| Ürün | Paket fiyatı (altın) / doz | Temel görsel rol | Kullanım / güvenlik etiketi |
|---|---:|---|---|
| Limon | 8 / 2 | sarı yarım limon | Pas · yalnız beyaz pamuk |
| Tuz | 10 / 6 | kristal kavanoz | Taze şarap ve pas sıvısını emer |
| Sirke | 15 / 5 | amber şişe | Ter sarısı sonrası durulama |
| Karbonat | 15 / 5 | açık mavi kutu | Çamur/terde macun |
| Talk pudrası | 18 / 5 | pudra tenekesi | Yağı emdir; su önce gelmez |
| Sıvı sabun | 20 / 6 | yeşil pompalı şişe | Kahve/yağ/mürekkep ikinci adımı |
| Tıbbi alkol | 25 / 4 | mavi damlalık | Çim/mürekkep; **ipek/yünde yasak** |
| Safra sabunu | 28 / 6 | sarı kalıp | Çim/çamurda güçlü sabun |
| Gliserin | 30 / 4 | mavi damlalık | Kurumuş kahve/sabit şarap/ipek mürekkebi yumuşatır |
| Oksijenli ağartıcı | 35 / 5 | açık mavi kap | Şarapta ikinci adım |

**Stok kuralı:** ürün uygulanınca 1 doz gider; raf normalde 2, leke çekmecesiyle 3 paket tutar. Bitince günlük en fazla 3 ödüllü destek dozu, sonra mağaza yönlendirmesi gösterilir. Bu kurallar kart, detay, mağaza ve kesinti modalında aynı dille tekrarlanır.

## Leke / kumaş eğitim modeli

- **Lekeler ve varyantlar:** kahve (kurumuş/taze), kırmızı şarap (taze/sabitlenmiş), çim-kot, yağ (pamuk/yün), mürekkep (pamuk/ipek), çamur-kot, ter sarısı-pamuk, pas-pamuk.
- **Kumaşlar:** pamuk, ipek, yün, kot. Hisset’te Sık/Su damlat/Avuçla/Işığa tut arasından en çok iki test; tanınmış kumaş sonraki sefer atlanır.
- **Her bakım sahnesi:** `leke durumu` + `kumaş` + `şimdiki adım` + `ürünün/hareketin neden işe yaradığı` + `kaçın` ile başlar. Yardım kalite düşürmez.
- **Kurutma kartı:** beyaz pamuk → güneşte as; ipek/renkli tişört/kot → gölgede as; yün → düz ser.
- **Yıkama kartı:** hassas parça varsa Hassas; sepetler beyaz → renkli → koyu.

## Modaller ve geçiş ilkeleri

1. Tekrarlı seçim modalı yok: ürün/aksiyon aynı karar yüzeyinde kalır.
2. Yardım, tarif ve risk **contextual sheet**; oyuncunun seçimini örtmez veya sıfırlamaz.
3. Satın alma/reklam sadece stok tıkanınca ve ikincil eylem olarak; ödül/limit/iptal sonucu açıkça görünür.
4. Yıkama tamamlanması, can yenilenmesi, stok/kapasite gibi olaylar toast/inbox olabilir; asla aktif sürükleme veya bakım hareketini bölmez.
5. Yeni leke filminde otomatik başlangıç yalnız bir kez; tekrar oynatma isteğe bağlıdır.

## Onaydan sonraki prototip sırası (uygulama değildir)

1. Seçilen yönün tokenları + kabuk, ardından 390×844 / 320×568 / 768×1024 / 844×390 / 1366×768 gri kutu karşılaştırması.
2. Bakım (Hisset + Formül) ve istasyon panosu: ana kırılganlık çözümünün kanıtı.
3. Dolap/ürün detayı + Leke Kitabı + ekipman/shop; katalog etiketlerinin TR/EN sınaması.
4. Hazırla, ayır, yıka, kurut, katla, teslim ve bütün modal/boş/bitmiş durumlar.
5. Godot uygulaması ancak ayrı onaydan sonra; `Container`/anchor tabanlı, gerçek metinli UI ve sahneden bağımsız logical workbench.

## Kullanılan beceriler / üretim notu

- **`godot-ui`** okundu: önerilen Container/Anchor/AspectRatio yaklaşımı bu nedenle sabit koordinat yerine responsive kabuğu esas alır.
- **`imagegen`** okundu ve kullanıldı: PNG panolar ile iki atmosfer görseli özgün konsept üretimidir. Arka plan ve mobilya/ürün illüstrasyonları konsepttir; oyun asset’i veya gerçek UI değildir.
- Panolar içindeki görsel örnek para/doz/level/etiketler sunum amaçlı olabilir. Bağlayıcı katalog ve mekanik sayıları bu dosyadaki kaynak-tablosudur.
