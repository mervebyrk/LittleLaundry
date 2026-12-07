# İlk iki sipariş için hikâye kitabı görsel pilotu

[Issue #89](https://github.com/mervebyrk/LittleLaundry/issues/89)

- Branch `issue/89-storybook-first-order` → `release/v0.3.0`
- Yerelde görülen release tabanı `436a992`. Geliştirme tabanı #68’in `9bb12ad` commiti, oyun değişiklikleri `5f9d0fd`.
- İnceleme sırası [#113](https://github.com/mervebyrk/LittleLaundry/pull/113) → [#114](https://github.com/mervebyrk/LittleLaundry/pull/114) → #89. Uzak entegrasyon durumu doğrulanamadı.

Atölye, ayrı makine istasyonu, bakım masası, ürün seçimi ve teslim sonucu onaylı çizim stiline uyarlandı. Giysi ve leke hizası korundu. Kahve yumuşatma ve tamponlama kullanır. Çamur tarifinin fırça adımında kıllar kumaşa dönüktür. Stok, doz, altın, can, kalite, süre ve kayıt şeması mevcut kuralları izler. Kozmetik, defter, yan işler ve giysilerin tamamının yeniden çizimi pilot kapsamı dışında.

## 3 Aralık 2026 doğrulaması

Godot 4.6.stable, macOS arm64. Native testler sırayla aşağıdaki komutla çalıştırıldı.

```sh
Godot --path <checkout> --rendering-driver opengl3 --rendering-method gl_compatibility --script res://tools/test_storybook_pilot_ui.gd
Godot --path <checkout> --rendering-driver opengl3 --rendering-method gl_compatibility --script res://tools/test_care_workspace_ui.gd
```

- Pilot 21 kontrol, 0 hata. TR/EN klavye ile ürün seçimi, tek doz, odak halkası ve çamurda fırçalama.
- Sipariş akışı 122 kontrol, 0 hata. İki teslim ve aktif bakımda diskten devam. Güncel logdaki toplam esas alındı.
- `Godot --headless --log-file <log> --path <checkout> --script res://tools/<test>.gd` ile `test_chapter_orders`, `test_chapter_progression`, `test_chapter_delivery` ve `test_save_migration` geçti. 2.048 garantili sipariş ve 308 kayıt kontrolü doğrulandı. Headless loglarda macOS sertifika erişim uyarısı var. İlk headless deneme varsayılan log dizinine erişim hatasıyla durdu ve açık log yoluyla yeniden çalıştırıldı.

[Loglar ve PNG’ler](evidence/issue-89/) otomatik render ve InputEvent akışından alındı. PNG’ler 390×760. Önceki oturumun geniş metin, eylem korumaları, dar ekran, ana ekran ve genel test grupları bu tarihte tekrar koşulmadı. Manuel oynanış, fiziksel telefon testi ve kullanıcı görsel kabulü bekliyor. Dar ürün seçimi ekranında kumaş satırı kaydırma alanının altında kısmen kesiliyor. #89 açık kalır.

## 4 Aralık 2026 pilot devamı

Kullanıcının seçtiği gömlekli PNG esas alındı. Atölye illüstrasyonu ayırma,
yıkama, kurutma ve katlama ekranlarına taşındı. Yıkama yakın açısında ayrı
makinenin ayakları zemin katmanına oturur. Ayırma mevcut giysi/sürükleme
katmanını bağımsız ahşap yüzeyde kullanır. Kurutma rayı, katlama masası ve
ikinci siparişin tişörtü sıcak kontur ve kumaş kıvrımlarıyla uyumlu hale geldi.
Canlı metinli görev ve sonuç kutuları ortak krem kâğıt çerçevesini kullanır. Ürün
seçiminde kumaş bilgisi resimle birlikte kaydırma alanına sığdırıldı.

Uygulama kapsamı `scripts/main.gd`, `scripts/room_backdrop.gd`,
`scripts/station_area.gd`, `scripts/delivery_results_ui.gd`, mevcut kâğıt ve tişört çizimleri ve pilot UI testidir.
Ekonomi, stok/doz, tarif, ödeme, ilerleme ve kayıt sözleşmelerinin model koduna
dokunulmadı. Hareket azaltma tercihi makinenin dekoratif hareketinde kullanılır.
Serif başlık ve çerçeve kalınlığı bu uygulamanın görsel kararlarıdır, son kullanıcı
incelemesi bekler. #67 → #68 → #89 bağımlılık sırası geçerlidir.

Uygulama commiti `cbbf4c7`. Godot 4.7.2 stable, macOS arm64, OpenGL
Compatibility. Ekranlar otomatik render ve InputEvent testlerinden alındı.

- `test_storybook_pilot_ui.gd`: 27 kontrol, 0 hata. TR/EN kumaş satırı, klavye
  odağı, tek doz ve çamur fırçası.
- `test_care_workspace_ui.gd`: 123 kontrol, 0 hata. İki kazanılmış teslim ve
  aktif bakımda kayıttan devam. Sonuç kartının kâğıt değişikliği ardından ayrı
  sonuç testi çalıştırıldı.
- `test_work_large_text_ui.gd`: 1.976 kontrol, 0 hata. TR/EN ve dört pencere
  ölçüsünde 64 görünüm.
- `test_delivery_results_ui.gd`: 525 kontrol, 0 hata. Dört pencere ölçüsü,
  TR/EN, fiş ve sonraki sipariş akışı.
- `test_chapter_orders`, `test_chapter_progression`, `test_chapter_delivery`,
  `test_save_migration`: dört model koşusu geçti. İlk model koşuları 2.048
  garantili siparişi ve 308 kayıt kontrolünü kapsar.

[Güncel Godot ekranları](evidence/issue-89/continuity/) inceleme içindir.
Fiziksel cihaz ve kullanıcı görsel kabulü bekliyor. #89 açık.

## 4 Aralık 2026 yerleşim düzeltmeleri

Kullanıcının ekran işaretlemeleriyle atölyedeki masa sola, çizimli makine sağa
ve bitki arkaya ayrı zemin noktalarına yerleşti. Makine çizimine üst ve yan
yüz eklendi. İşler, Atölye ve Kitap alt sırada tek çerçeveye alındı. Seçili
sekme adaçayı vurgusunu, Bölümler ve Stok düğmeleri mevcut işlevlerini koruyor.

Bakım yüzeyi öne doğru genişleyen ahşap perspektifle çizilir. Eylem sırasında
kamera giysiyi büyütür, ürün seçiminde kumaş satırına yer kalır. Kurutma
askısına zemin ayakları ve mandallar eklendi. Makine ve beklerken bakım
görünümleri ayrı kamera/yüzey kullanır. Ücretli bakım ve ek iş ekranları ortak
kâğıt çerçeveyi kullanır. Paketleme, düğme ve ütü çizimlerinin altına ahşap
tezgâh yerleşir, dokunma noktalarının koordinatları korunur.

Onaylı görsel referans, tarif/ödül/kayıt kuralları ve mevcut hareket sözleşmesi
korundu. Bu düzeltme #89 pilotu içindeki çerçeve ve sahne yerleşimini kapsar.
Dört müşteri işinin ayrı görsel uygulama kabulü #104'te kalır.

Godot 4.7.2 stable ile macOS/OpenGL otomatik doğrulaması:

- Ana sayfa: beş ölçüde TR/EN 352 kontrol. Yatay başlık/prop düzeltmesi
  sonrası 844×390 TR/EN ve 390×740 stretch ile 88 kontrol. Son kamera
  kırpımıyla 844×390 ana sayfada 22 kontrol daha geçti.
- Alt sekmeler: 320×568 ve 844×390 TR/EN gerçek girdilerle 212 kontrol.
- Bakım pilotu: 27 kontrol. Sipariş akışı: 123 kontrol, iki teslim ve
  aktif bakımdan kayıt dönüşü.
- Paketleme, düğme ve ütü: 12 senaryo ve 998 kontrol. Ücretli bakım:
  yedi senaryo ve 305 kontrol. Çorap ek işinde 72 kontrol.
- Beş model koşusu geçti. Sıfır hata görülen kapsam sipariş üretimi,
  makine bitişi, müşteri işleri, ücretli bakım ve kayıt/göçtür.

[Yerleşim ekranları](evidence/issue-89/perspective/) gerçek Godot
pencerelerinden alındı. Fiziksel cihaz ve kullanıcı görsel kabulü açık.

## Yatay ekran ve atölye hareketi

Yatay atölyede çamaşır makinesi öne alındı ve büyütüldü. Duvardaki
iki bez ve mandallar ayrı bir katmandadır. Bez salınımı, hafif ışık
tanecikleri ve bitki hareketi azaltılmış hareket ayarında durur.
Eklenen dekorun dokunma hedefi veya oyun kuralı yoktur.

Alçak yatay pencerede üç sekme ortalanır ve 48 px dokunma sınırını korur.
Görev kutusunun genişliği yatayda üç seçenekli dizilere daha fazla yer
verir. Kurutma düğmeleri büyük yazıda etiketlerine göre yükselir.
Tek makine görünümünde durum ve sayaç yatayda makinenin yanındadır.

Godot 4.7.2, macOS/OpenGL Compatibility ile son doğrulama:

- Ana sayfa ve hareket: 667×375, 844×390 ve 390×844, 81 kontrol.
- Büyük yazı: dört pencere ölçüsünde TR/EN toplam 64 görünüm, 2.002 kontrol.
  Kurutma etiketi ve yatay makine durumu ayrıca kontrol edildi.
- Yatay sekme girdileri: 844×390 TR/EN, 106 kontrol.
- Bu turdaki sipariş regresyonu: 27 pilot ve 121 tam akış kontrolü.
  İki teslim ve aktif bakıma kayıttan dönüş doğrulandı.
- Sipariş üretimi, yıkama bitişi ve kayıt göçü model koşuları geçti.

Tüm sayılan koşular sıfır hatayla tamamlandı. [Godot ekranları](evidence/issue-89/landscape/)
görsel inceleme için hazır. Kullanıcı görsel kabulü ve fiziksel cihaz testi açık.

## Ekran ölçüsüne göre yerleşim

Ortak ölçü hesabı ekranın kullanılabilir genişliği, yüksekliği ve güvenli
kenar boşluklarını kullanır. Görev paneli, sahne, alt sekmeler ve sütun
aralıkları bu ölçülere göre yerleşir. 568×320 gibi kısa yatay ekranlarda
görev çerçevesi sabit kalır ve içeriği kaydırılır. Dokunma hedefleri en az
48 px kalır. Etkileşim sırası, tarif, doz, ödül ve kayıt kuralları korunur.

Godot 4.7.2 macOS/OpenGL otomatik doğrulaması. TR/EN yedi ölçüde 112 büyük
yazı görünümü ve 3.558 kontrol geçti. Kısa yatay ürün adlarının son
düzenlemesinden sonra 568×320 boyutunda 16 görünüm ve 524 kontrol daha geçti.
Gerçek kaydırma girdisi görev panelini hareket ettirdi. Canlı yeniden
boyutlandırmada aynı sipariş ve aşama korundu (13 kontrol). İki siparişin
InputEvent akışı 123, ek ana sayfa matrisi 241 ve genel paket 37 kontrol
grubuyla geçti. Üç model koşusu geçti.

[Telefon ve tablet ekranları](evidence/issue-89/responsive/) render edilmiş
Godot pencerelerinden alındı. Fiziksel cihaz ve güvenli alan testi yapılmadı.

## Varsayılan çözünürlük ve ekran oranı kadrajları

Önceki düzen testlerinin bir kısmı Godot'un tuval ölçüsünü pencereye zorlayarak
varsayılan açılış farkını gizliyordu. Normal ayarda 844×390 pencere
1826×844 tuval olarak okunuyordu. Masaüstünde arayüz artık gerçek pencere
ölçüsünü kullanır. Mobilde ekran yoğunluğu ölçeklenir ve sensör yönü seçer.

Mevcut dikey atölye kadrajı ile yeni geniş telefon ve 4:3 tablet kadrajları
oranlarına göre seçilir. Kamera görüntü oranını korur ve zeminin alt
süpürgelik çizgisini nesne yerleşimi için aynı dönüşümden hesaplar.
Kısa yatay bakım açısında kumaş testi düğmeleri giysinin üstündedir
ve kaydırmadan seçilebilir. [ImageGen kaynakları ve istemler](../../../assets/art/storybook/README.md).

Godot 4.7.2/macOS/OpenGL doğrulaması:

- `test_shipped_layout_ui.gd`: 206 kontrol. Varsayılan tuval ayarıyla altı
  pencere ölçüsü, kadrajın oranı, canlı yeniden boyutlandırma, kumaş testi
  düğmesine gerçek işaretçi girdisi ve aynı siparişin korunması.
- `test_work_large_text_ui.gd`: yedi ölçü, TR/EN 112 görünüm, 3.562 kontrol.
- `test_care_workspace_ui.gd`: 121 kontrol, iki tam sipariş ve kayıttan devam.
- Sipariş, yıkama ve kayıt/göç model koşuları ile 3× ekran yoğunluğu denemesi geçti.

Bütün tamamlanmış koşular sıfır hatalı. İlk büyük yazı koşusu işletim
sisteminin pencere çizimi bekleyişinde durdu. Tekrar koşusu Godot'tan kare
istemek için `RenderingServer.force_draw()` kullandı.
[Varsayılan pencere ekranları](evidence/issue-89/native-window/) yerel
otomatik Godot koşularındandır. Fiziksel cihaz yönü ve güvenli alan testi açık.

## Atölye nesnelerinin ölçeği ve konumu

Makine, masa, saksı, kedi minderi ve asılı bezler sahne alanına göre
ölçeklenir. Ayaklar ve gölgeler arka plandaki aynı zemin çizgisinden
hesaplanır. Makine, masa ve saksı ayrı yatay konumları ve göreli ölçekleri
korur. Asılı bezler kalan duvar açıklığına göre küçülür ve yeterli
açıklık kalmadığında görünmez.

320×568 gibi kısa dikey ekranda duvar kadrajı yukarı alındı. Kenara kadar
uzayan ahşap zemin dışındaki çizimin oranı korundu. Kısa yatayda sipariş
bilgisi eylem paneline taşındı ve nesneler için ayrı alan açıldı.

Godot 4.7.2 macOS/OpenGL. Varsayılan pencerede altı ölçü ve 271 kontrol
geçti. Nesne sınırları, ayrı yerleşimler, göreli ölçek, zemin hizası ve
duvar boşluğu ölçüldü. İki sipariş ve kayıttan dönüş otomatik akışı
122 kontrolle geçti. Yıkama bitişi ve kayıt/göç modelleri geçti.
[Atölye kareleri](evidence/issue-89/prop-placement/) makine, masa ve
bitkinin gerçek ekran yerleşimini gösterir. Fiziksel cihaz kabulü açık.

## Arka plan üstündeki yazıların okunurluğu

Sipariş hedefi, aşama adları, giysi ve makine durumları ile açıkta duran
sayfa başlıkları ve durum yazılarında daha koyu mürekkep ve ince krem
kontur kullanılır. Mevcut metin rengi ailesi, yazı boyutu ve çeviri
korunur. Kâğıt kartların ve düğmelerin içindeki metinler mevcut stili
kullanır.

Godot 4.7.2/macOS/OpenGL açılış testi altı ölçüde 294 kontrolle geçti.
Kontur ile harf rengi arasındaki ölçülen kontrast en az 7:1 ve kâğıt
üstündeki yazılar varsayılan biçiminde. Büyük yazı yerleşimi yedi ölçüde
112 TR/EN görünümde 3.562 kontrolle geçti. Sipariş üretimi ve yıkama bitişi
model testleri geçti. [Render görüntüleri](evidence/issue-89/scene-text/).

## Küçük ekranda kaydırmasız yerleşim

Dar dikeyde bölüm ilerlemesi aşama adlarıyla aynı sıraya alındı. Kısa
yatayda ana ekranın sipariş özeti oda alanına taşındı ve alt menü için yer
açıldı. Kumaş testleri giysinin üstünde, makine durumu makinenin yanında.
Sahne alanı gerektiğinde küçülür ve düğmeler en az 48 piksel kalır.

Küçük ekranda ürün rafı ileri ve geri düğmeleriyle sayfalanır. Seçili
ürün, kendi sayfasına dönene kadar uygulanamaz ve sayfa değiştirmek doz
harcamaz. Birden çok yıkama yükünün ayrıntıları **Yükler** düğmesinden
açılır. Dar ekranda uzun adım açıklamaları ve eksik malzeme özeti **?**
düğmesinde okunur. Uzun fiş ve tarif ayrıntıları kendi kaydırılabilir
panellerini kullanır.

Godot 4.7.2 macOS/OpenGL otomatik testleri, gerçek pencere çizimi ve
`InputEvent` ile çalıştırıldı. Pencere yakalamalarında Godot’tan bir
render karesi istendi. `test_work_large_text_ui.gd`, yüzde 35 büyütülmüş
TR/EN yazıyla yedi ölçüde 112 iş görünümünü ve küçük ana ekranları
3.853 hatasız kontrolle doğruladı. Ürün sayfaları ve eksik stok akışı
aynı koşuda denendi. `test_care_workspace_ui.gd -- --compact` 320×568’de
166 kontrolle iki siparişi tamamladı ve aktif bakımı diskten sürdürdü.
`test_recovery_layout_ui.gd`, 568×320 dahil beş ölçüde 160 kontrolle
çorap işinin kaydırmasız açılışını, eşlemeyi ve işe dönüşü doğruladı.
`test_shipped_layout_ui.gd`, varsayılan tuval ayarıyla açılışı ve aktif
siparişte pencere boyutu değişimini 292 hatasız kontrolle doğruladı.
Sipariş üretimi, yıkama bitişi ve kayıt/göç model testleri geçti.
Fiziksel cihaz ve kullanıcı görsel incelemesi bekliyor.
[Render görüntüleri](evidence/issue-89/compact-work/).
