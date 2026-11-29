# Küçük iş animasyonları — dikiş ve ütü revizyonu

25 Kasım 2026 · #14 / PR #66 · kod `c02fb52` + süreklilik düzeltmesi `e7d6623`.
Kullanıcı önceki animasyonları, özellikle düğme işini anlaşılır/uygun bulmadı.
Bu revizyon için dikişin fiziksel sırası ve mobil geri bildirim ilkeleri incelendi.

## Kaynaklar ve uygulama kararı

- [Buttonology: dört delikli ve ayaklı düğme dikme](https://www.buttonologyinc.com/blogs/guides/how-to-sew-on-a-button): iğne kumaşın arkasından çıkar, bir başka delikten girer; dört delikte çapraz veya iki paralel hat kullanılabilir. Gerçek işte tekrarlar, altta iplik ayağı ve arkada kilitleme vardır.
- [Kowtow: giysi üzerinde düğme onarımı](https://us.kowtowclothing.com/blogs/repair/how-to-sew-a-button): dört delikli düğmede delikler arasında dikiş ve onarımın giysiyle ilişkisi.
- [Apple: Motion](https://developer.apple.com/design/human-interface-guidelines/motion): hareketin eylemle anlamlı ilişkisi, kısa/doğru geri bildirim, hareketi azaltma ve iptal edebilme.

Bunlardan çıkarılan oyun tasarımı bir yorumdur; kaynaklar bu oyunun zamanlamalarını
veya uygulamasını onaylamış değildir. Yeni çizimler özgün kod çizimleridir;
internetten görsel/animasyon kopyalanmadı.

Mobil oyun karşılaştırması için [Sew 3D resmî mağaza sayfası](https://apps.apple.com/us/app/sew-3d/id1614461317)
ve [Apple’ın stitch. tasarım değerlendirmesi](https://developer.apple.com/design/awards/2023/)
de incelendi. Sew 3D dikişi ana eylem olarak sunar; stitch. oyuncunun kendi hızında
ilerlemesini ve düşük görme/hareket hassasiyeti seçeneklerini öne çıkarır.
Buradaki çıkarım: araç/sonuç ilişkisini merkezde göstermek ve hassas refleks
zorunluluğu eklememektir. Oyunlar bu oturumda telefona kurulup oynanmadı;
mağaza/tasarım sayfaları kare kare animasyon doğrulaması değildir.

## Son davranış

Düğme ekranında küçük tişörtün üstüne çok büyük bir daire bindirmek yerine yakın
plan dokulu kumaş/giysi patı, kenar dikişi ve gölgeli dört delikli düğme vardır.
İlk seçim düğmeyi kumaşa yerleştirir. Ardından iki paralel delik çifti dikilir.
Her geçiş: iğnenin çıkışı → gevşek iplikle hareket → deliğe girişi → ipliğin
gerilmesi. Gümüş iğne deliğe girerken kısalarak kumaşın arkasına geçişi anlatır;
iplik kalıcı paralel hat olarak kalır. Son adım kısa bir sabitleme halkasıdır.

Bu erişilebilir oyun sadeleştirmesidir: gerçek dikişte arka yüzdeki kilitleme,
önden görünür kısa halka olarak temsil edilir. Üç oyun adımı tam bir terzilik
öğreticisi veya gerçek dikiş tekrarı sayısı değildir. Hassas sürükleme/refleks
zorunluluğu eklenmedi;48×48 dokunma hedefleri, TR/EN ve azaltılmış hareket korunur.
Dikiş82 salise, ütü65 salise +12 salise sonuç beklemesi tasarım seçimidir.

Ütüde kırışıklık bütün olarak saydamlaşmaz; ütü tabanının geçtiği soldan sağa
bölüm silinir. Taban/kol/gölge ve kısa buhar hareketiyle araç daha okunur olur.
Çorap/paketleme uçuşu bu revizyonda yeniden tasarlanmadı. Ücret, kayıt şeması,
ana hedef, can ve malzeme kuralları değişmedi; tamamlanan iş yine5 altındır.

## Doğrulama ve kabul

`test_sewing_storyboard_ui.gd` gerçek InputEvent ile dikişi başlatır; sunum
tween'lerini duraklatıp0/.22/.48/.72/1 karelerini deterministik olarak çizer.
Bu görüntüler gerçek zamanlı video veya insan akıcılık onayı değildir. Dar portre
ve yatayda fiziksel delikler,48px hedef sınırları ve tek ödeme kontrol edilir.
`test_other_job_motion_ui.gd` normal çalışan tween, azaltılmış hareket, çift girdi,
geri/makine/arka plan ve kayıt sonrası tek ödeme regresyonunu yürütür.

Sonuçlar son test kanıtında kaydedilir. Son görsel kabul kullanıcıyla yapılacaktır;
önceki görünümün otomatik testlerden geçmiş olması kullanıcı kabulü yerine geçmez.
#14 koşullu zorunlu yan hedef/garanti kapsamı ayrıca açık kalır. Release'e birleşim
yapılmadı; PR incelemesi beklenir.

## Oran ve anlaşılabilirlik geri bildirimi — 25 Kasım

Kullanıcı araştırma sonrası hareketi daha iyi buldu; görünüm, oran ve sıradaki
eylemin hâlâ iyileştirilmesini istedi. `47b7362`:

- Delik aralığı ve iğne uzunluğu düğme yarıçapına göre ölçeklenir; yatayda delikler
  kenara yapışmaz, iğne düğmeye oranla çok büyük kalmaz.
- Düğme kumaş alanında dengelenir. Sabitleme halkası düğmenin içinden alınıp altına
  taşınır; kumaşın altındaki boşluk azalır. İlk140px yatay yüzeyde dokunma alanı taşması ve dönüş düğmesi kırpılması görüldü; `084d9e6` ile128px yüzey ve sınırlı dikey yerleşim kullanılır.
- Üç numaralı kutu ve tamamlanan hedeflerin çerçeveleri kaldırılır. Yalnız sıradaki
  gerçek delik çifti ince yeşil halkalar/noktalı bağlantıyla işaretlenir; son adımda
  alttaki halka gösterilir. Hareket sırasında kılavuz gizlenir, iğne/iplik açık kalır.
- Kısa talimatlar “İşaretli deliklere dokun.” / “Halkaya dokun.” olur. Adım sayacı
  mevcut aşamayı1/3–3/3 gösterir. Görünmez48×48 hedefler ve erişilebilir adları
  korunur; renk dışında delik çifti/halkasının konumu ve şekli de ayrım sağlar.
- Kumaş dokusunun kontrastı düşürülür; düğme ve iplik ana odak olarak kalır.

Yeni kaynakta dar portre/yatay ve İngilizce portre testleri ayrıca kaydedilir.
Bu revizyon kullanıcı son kabulü veya release birleşimi anlamına gelmez.
