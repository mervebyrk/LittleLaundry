# #7 araştırması — yıkama sürerken leke temizliğinden farklı işler

**Tarih:** 3 Kasım 2026  
**Durum:** Araştırma ve öneri; henüz prototip, kullanıcı testi veya oyun değişikliği yok.

İlgili GitHub maddesi: https://github.com/mervebyrk/LittleLaundry/issues/7
Güncel maddeyle uyum: malzemesiz küçük iş başlangıçtan itibaren, makine çalışmasa
veya oyuncunun canı/stoğu olmasa da erişilebilir olmalıdır. Makine bekleme ekranı
bu işe giriş noktalarından yalnız biridir; aksi hâlde stok tıkanmasını çözemez.

## Amaç ve karar sınırları

#7 için amaç, makine çalışırken oyuncuya isteğe bağlı, kısa ve çamaşırhane temasına
uygun bir şey vermektir. Mevcut **Hızlı bakım** işi zaten bilinen lekeyi iki ürün ve
iki hareketle temizler; bu nedenle aşağıdaki adaylar leke reçetesini tekrar etmez.

Bu araştırmanın bağlayıcı ekonomi sınırları:

- Tek para birimi **altın**dır. Altın geliri yalnız işler, isteğe bağlı tamamlanan
  ödüllü reklamlar ve doğrulanmış mağaza satın alımlarıdır.
- Seviye/ekipman/sarf malzemesi yalnız ortak altınla alınır. XP, ikinci para,
  ustalık kapısı veya premium-only görev önerilmez.
- İş almak isteğe bağlıdır; yıkamanın tamamlanmasını engellememelidir. Oyuncu
  işten çıkıp döndüğünde durum aynen korunmalı, işi bırakmak ceza yaratmamalıdır.
- Bu belgede mevcut koddan aktarılan sipariş sayısıyla açılma, doğrudan ürün/can
  satışı ve reklam karşılığı ürün/can yolları eski davranışlardır. Hedef tasarım
  #2/#5/#13'e göre altınla alınan kalıcı erişim ve yalnız altın veren reklam/IAP'dir.

## Mevcut oyunda doğrulanan temel durum

| Konu | Depodaki gerçek davranış / sabit |
|---|---|
| Açılma ve zaman | `side_care`, 2 tamamlanan siparişte açılır (`progression_rules.gd`); yalnız `PHASE_WASH` sırasında ve en az bir makine çalışırken başlatılır (`game_state.gd:606–611`). Normal yük 180 sn, ilk üç sipariş 15/45/90 sn'dir. |
| Mevcut yan iş | Bilinen lekeyi seçer; iki ürün dozu harcar, yanlış seçim ana siparişi/canı etkilemez, bitince `SIDE_CARE_REWARD = 12` altın verir (`game_state.gd:616–724`, `economy_rules.gd:33`). |
| Kapasite | Başlangıçta 2; `max(2, drying_slots + folding_slots - 1)` (`economy_rules.gd:129–132`). Askı 2→6, katlama 1→4. |
| Mevcut katlama | Ana siparişin ayrı katlama aşamasında zaten katlama hareketi ve yanlışta `PENALTY_WRONG_FOLD = 5` vardır. `LaundryFoldCloth` bez parçasını katlama sırasına göre çizer (`fold_cloth.gd`). Bu yüzden "küçük katlama" yeni verb değil, yalnız yeniden kullanım fırsatıdır. |
| Gelir/harcama çıpaları | Kusursuz lekeli parça 30, temiz parça 10 altın; sipariş ortalaması %20 altına düşerse 0 (`STAINED_PIECE_PRICE`, `CLEAN_PIECE_PRICE`, `MIN_PAID_ORDER_PERCENT`). Ürün paketleri 8–35; makine kirası 40/30 dk; istasyon yükseltmeleri 120–700; ekipman 70–250 altın. |
| Para kazanma güvenliği | Ödüllü reklam yalnız tamamlanma callback'inden sonra, satın alma yalnız doğrulanmış işlemden sonra içerik verir (`monetization_service.gd`). Bu işlerin ödülü doğrudan oyun içi iş tamamlama yolundan gelmelidir; yeni bir para veya reklam zorunluluğu eklenmez. |
| Kesinti riski | Bugün açık hızlı bakım işi yıkama bittiğinde kurutmayı bekletir; oyuncu ancak bitirir ya da bırakır. Yeni işlerin **bloklamayan** olması önerilir: “Yıkama hazır”ta iş kartı saklanır ve kurutmaya geçilir. |

### Mevcut maliyetlerin tam özeti

| Kalem | Kodda tanımlı bedel / içerik |
|---|---|
| Başlangıç | 12 altın; her ürünün bir tam paketi kadar doz (`game_state.gd:49–59, 66, 108–118`). |
| Ürün paketi | Limon 8/2 doz; Tuz 10/6; Sirke 15/5; Karbonat 15/5; Talk 18/5; Sıvı sabun 20/6; Tıbbi alkol 25/4; Safra sabunu 28/6; Gliserin 30/4; Oksijenli ağartıcı 35/5. |
| İstasyon | Askı/kurutma alanı: 120, 220, 360, 520 (2→6); katlama rafı: 180, 360, 700 (1→4). |
| Makine | Her kiralık makine 40 altın / 30 dk; en fazla 60 dk kalan süre. |
| Tek seferlik ekipman | Kedi minderi 70; büyüteçli lamba 220; leke çekmecesi 250. |
| Gerçek para mağazası | `gold_250` = 250 altın; `gold_700` = 700; `starter_bundle` = 300 altın + 5 can; ürün rafı ve can dolumu da var. Yerelleştirilmiş para fiyatı üretimde platform mağazasından gelir; mevcut mock fiyatlar denge verisi değildir. |

## Dış araştırmadan tasarım ilkeleri

- *Unpacking*'in resmi sitesi, ev eşyalarını yerleştirme/asma gibi sıradan ev
  eylemlerini meditatif, zamansız ve cezasız oynanışa dönüştürüyor; ayrıca sürükleme
  veya basılı tutmayı zorunlu kılmıyor, tek elle kontrol ve “her yere koy” seçeneği
  sunuyor. Bu, kısa bakım işlerinde sonuç baskısı yerine tatmin edici yerleştirme ve
  alternatif tamamlama önerisinin dayanağıdır. [Resmî site](https://www.unpackinggame.com/)
- Nintendo'nun resmî mağaza açıklaması *A Little to the Left*'i ev eşyalarını
  sıralama, istifleme ve düzenleme oyunu olarak sunuyor. Sıralama/eşleştirme bu
  nedenle tema dışına çıkmadan leke temizliğinden net biçimde ayrılır.
  [Nintendo mağaza sayfası](https://www.nintendo.com/us/store/products/a-little-to-the-left-switch/)
- Apple'ın oyun HIG'i, doğrudan nesne etkileşimini sanal düğmeye tercih etmeyi,
  önemli kontrollerde iOS için 44×44 pt hedefini, rengi tek başına bilgi taşımak için
  kullanmamayı ve kişiselleştirilebilir etkileşimler sunmayı önerir.
  [Apple — Designing for games](https://developer.apple.com/design/human-interface-guidelines/designing-for-games),
  [Game controls](https://developer.apple.com/design/human-interface-guidelines/game-controls)
- Android erişilebilirlik rehberi etkileşimli alan için en az 48×48 dp önerir ve
  her UI öğesinin amacını tanımlamayı ister. Bu yüzden küçük çorap/buton nesnesinin
  görünür çizimi küçük olsa bile dokunma alanı büyük olmalıdır.
  [Android — Make apps more accessible](https://developer.android.com/guide/topics/ui/accessibility/apps)

## Aday işler

Tüm ödüller **hipotezdir**; mevcut ekonomide uygulanmış değer değildir. “Net”,
önerilen ilk sürümde sarf malzemesi tutulmadığı için brüt ödülle aynıdır. İplik/düğme
gibi görseller stok veya ikinci para değildir; ileride gerçek sarf yapılacaksa ortak
altınla alınmalı ve ayrı ekonomi testi yapılmalıdır.

| İş | Tema ve dokunsal döngü | Önerilen işleyiş / kesinti | Malzeme; net altın hipotezi | Tekrar derinliği ve erişilebilirlik | Kapsam |
|---|---|---|---|---|---|
| **Çorap eşleme** | Kurumuş tek çorapları desen/renk/uzunlukla eşleştir; iki büyük kartı dokun, çift sepete “çıt” diye iner. | 3 çift; eşleşen çift kalır, yanlış seçim nötr geri bildirim verir. Kart/sunum durumu kaydedilir; her anda çıkılabilir. | Yok; **+6**. | Desen + siluet + kısa etiket ile üç ayrı ipucu; yalnız renge dayanmaz. 44 pt / 48 dp hedefi, dokun-dokun alternatifi; zaman limiti yok. Varyasyon: 2–4 çift, benzer desenler. | **Düşük.** Yeni küçük görev verisi/UI; mevcut envanter ya da leke sistemi yok. |
| **Teslim paketi / dolap yerleştirme** | Temiz kıyafeti müşteri etiketi olan pakete ya da raf gözüne koy; kartı hedefe dokunarak yerleştir. | 3–5 parça, müşteri simgesi + isim/tekstür hedefi. Yıkama bitince kart saklanır; kurutma/katlama akışı devam eder, sonra “devam et”ten açılır. | Yok; **+8**. | Paket düzeni, hedef konumu ve müşteri notu ile varyasyon. Renk dışı ikon+metin; sürükleme yerine seç→hedefe dokun; “otomatik yerleştir” erişilebilirlik seçeneği ödülü azaltmadan çalışmalı. | **Orta.** Kalıcı/yarım iş verisi, hedef UI ve ayrı durum makinesi gerekir. |
| **Düğme dikme** | Düşen düğmeyi uygun düğme kartıyla eşleştir, 3–4 büyük delik noktasına sırayla dokunarak iplik yolunu tamamla. | Hata cezasızdır; seçili düğme/ilerleme kaydedilir. “Bitir sonra” yerine yıkama bittiğinde arka plana alınır. | İlk sürümde yok; **+8**. (İplik stoğu eklenmez.) | Kumaş, düğme şekli ve 2/4 delik rotalarıyla varyasyon. Sürekli sürükleme şart değil; tek dokunuş, yüksek kontrast yol ve “sıradaki nokta” işareti. | **Orta.** Yeni çizim/animasyon ve iş durumu; ekonomi bağımlılığı yok. |
| **Ütüleme / presleme** | Kıyafetteki 3 kırışık alanı dokunup kısa pres darbesi uygula; pürüzsüzleşme ve hafif titreşim. | Her alan tamamlanınca biter; alan seti/progress kaydedilir. Hız/çizgi hassasiyeti istenmez. | Yok; **+6**. | Giysi bölgeleri ve kırışık dizilimleri çeşitlenir. Büyük alanlar, hareket azaltma seçeneğinde dokunarak pres; ses/titreşim tek geri bildirim olmaz. | **Orta.** Bölgesel maske/efekt gerektirir; yanlış uygulanırsa ana bakım “yanlış hareket”ine çok benzeyebilir. |
| **Mini katlama** | Havlu/bez/çocuk giysisini mevcut katlama görseliyle iki geniş kapaktan katla. | Sıra ve ilerleme kaydedilir; cezasız bırakılabilir. | Yok; **+6**. | Boyut, kat türü ve desen değişir. Her kapak büyük olmalı; sürükleme değil seçilmiş “sol/sağ/aşağı” kontrolü. | **Düşük ama düşük yenilik.** `LaundryFoldCloth` yeniden kullanılır; ana katlama aşamasını tekrarladığı için öncelik düşük. |

## Öncelikli kısa liste

1. **Çorap eşleme — ilk prototip önerisi.** Leke ürün/hareket döngüsünden en net
   ayrışma, en düşük teknik/ekonomi riski ve rahatlatıcı bir “pair-and-place” sonucu.
2. **Teslim paketi — ikinci prototip önerisi.** Çamaşırhanenin müşteri/teslim temasını
   güçlendirir; ana sipariş katlamasına kopya değildir. Kesintisiz devam için küçük
   bir kalıcı iş modeli gerektiğinden çoraptan sonra denenmelidir.
3. **Düğme dikme — üçüncü aday.** Dokunsal tatmini yüksek, fakat yeni rota çizimi ve
   erişilebilir alternatif tasarımı ister.

Mini katlama yalnız üretim hızını doğrulamak için yedek adaydır; mevcut ana katlama
mekaniğini “beklerken” tekrar ettiği için #7'nin farklılık hedefini tek başına
karşılamaz. Ütüleme de leke hareketiyle karışma riski nedeniyle kısa listede değildir.

## Prototip planı (uygulama değil)

### P1 — Çorap eşleme

1. 3 çiftlik sabit bir veri seti kur: her çift için `id`, desen, siluet, erişilebilir
   metin ve iki kart durumu (`available/selected/paired`).
2. Makine bekleme ekranından veya genel küçük işler girişinden isteğe bağlı aç;
   makine çalışması, can, stok veya reklam hakkı gerektirme. 2 seçim sonrası eşleşme doğrulansın.
   Yanlış eşleşme yalnız görsel/sesli nötr geri bildirim versin, can/kalite/doz
   harcamasın.
3. Açık işi kayda yaz; yıkama bittiğinde kartı gizle ama silme. Kurutma/kısa akış
   işini durdurmasın. Sonradan çamaşır odasından sürdürme veya bırakma sun.
4. Tamamlanınca hipotez ödülü **+6 altın**ı işin tek yetkili tamamlama noktasından
   ver; reklam veya premium kapısı ekleme.
5. Ölçülecek prototip soruları: oyuncu ilk eşleşmeyi açıklamasız anlıyor mu; yanlış
   kartın geri bildirimi suçlayıcı mı; 3 çift 180 sn beklemede uzun mu; otomatik
   yerleştirme alternatifinde görev anlaşılır mı? Bunlar henüz test sonucu değildir.

### P2 — Teslim paketi

1. 3 temiz giysi, 3 paket hedefi ve müşteri etiketiyle sabit senaryo kur; kart seç →
   hedefe dokun etkileşimi kullan.
2. Her parça için hedef/yerleştirilme durumunu kaydet. Yıkama biterse iş `paused`
   olur; ana akışa geçişe engel olmaz.
3. Yanlış hedefi cezasız geri çevir; paket etiketi metin+ikon+desen taşısın.
4. Tüm parçalar tamamlandığında **+8 altın** hipotezini ver. Sarf malzemesi, XP ve
   ikinci para ekleme.
5. Ölçülecek prototip soruları: paket hedefi ilk bakışta ayırt ediliyor mu; işi
   yarıda bırakıp dönmek anlaşılır mı; +8, mevcut +12 doz-harcamalı hızlı bakımın
   yanında değerli ama baskın olmayan bir seçenek mi?

## Ekonomi hipotezleri ve test sınırı

Bu değerler denge iddiası değildir. Mevcut yan iş **+12 altın** verir ve iki ürün
dozu harcar; ürün paketi maliyeti 8–35 altın, makine kirası 40 altın, ilk kapasite
yükseltmeleri 120/180 altındır. Sarfsız işler için +6/+8 yalnız karşılaştırılacak
prototip değerleridir; mevcut leke işinden daha düşük net gelir sağladıkları
varsayılamaz. Doğru kullanımda güncel doz yenileme maliyeti şöyledir:

| Mevcut bakım işi | Doz maliyeti hesabı | Net altın (12 − maliyet) |
|---|---|---:|
| Kurumuş kahve | Gliserin 30/4 + sıvı sabun 20/6 | 1,17 |
| Çim | Alkol 25/4 + safra sabunu 28/6 | 1,08 |
| Pamukta yağ | Talk 18/5 + sıvı sabun 20/6 | 5,07 |

Bu hesap stok yenilemenin kesirli maliyetidir; kasadan çıkan paket bedeli farklıdır
ve yanlış denemeler dahil değildir. Örneğin 15–30 sn'de +6 altın veren sarfsız
çorap işi, 20–45 sn'de mevcut kahveyi temizlemekten daha yüksek net altın/dakika
üretebilir. Bu nedenle mevcut +12 bakım ödülü ile yeni ödüller birlikte yeniden
ayarlanmadan üretime alınmamalıdır; bakım türüne bağlı maliyet + işçilik karşılığı
brüt ödül modeli de prototipte karşılaştırılmalıdır.

Kurtarma hipotezi: +6 altınlık işte 8–35 altınlık bir ürün paketine 2–6 tamamlamada
ulaşılır (önerilen 15–30 sn süreyle 30–180 sn aktif iş; gerçek süre ölçülmedi).
Ana sipariş için birden fazla paket gerekiyorsa bedeller toplanır; bu değerler tam
bir tarifi kurtarma süresi değildir. Ödülsüz pratik altın açığını kapatmaz.

Gerçek denge için prototipten sonra en az şu gözlemler gerekir:

- görev alma/tamamlama/bırakma oranı ve ortalama süre;
- sipariş başı yan gelir ile ana sipariş geliri karşılaştırması;
- makine kiralama ve ürün paketi satın alımına etkisi;
- erişilebilir alternatifin başarı ve bırakma oranı.

Bu belge kullanıcı testi yapılmış, denge doğrulanmış veya prototip uygulanmış gibi
bir iddia içermez.

## #7 için önerilen sonraki karar

Önce P1 çorap eşleme için kısa, bloklamayan ve sarfsız bir dikey prototip; ardından
aynı kesinti/geri-dönüş altyapısı P2 teslim paketinde denenmelidir. Prototip ve
kullanıcı gözlemi olmadan ödül/kapasite sabitleri değiştirilmemeli, issue kapatılmamalıdır.
