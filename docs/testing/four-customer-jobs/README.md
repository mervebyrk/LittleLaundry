# #14 — Gerçek sonuçlar ve kaynak sınırları

Taban `release/v0.2.0@055aa91`; son üretim/test kaynağı `084d9e6`.
[Çorap/düğme/ütü ilk animasyonları](other-jobs/README.md).
Kullanıcı bu görünümü uygun bulmadı; [araştırma sonrası dikiş/ütü revizyonu](sewing-revision/README.md) önceki adaydır.
[Son oran/işaret sadeleştirmesi](sewing-proportions/README.md) numaralı kutuları kaldırır; görsel kabul beklenir.

Bu branch release/main'e alınmadı. Sonraki belge commitleri üretim kodu değiştirmez.

| Kontrol | Gerçek sonuç | Kaynak/kapsam |
|---|---|---|
| Bütün model regresyonu | 26/26 grup, çıkış0 | `76aa065`, gerçek giysi ve animasyon öncesi; tarihsel kapsam |
| Son dört iş modeli | 19334/0, çıkış0 | `04fab8c`; 40 seed ×3 tur ×4 tür; 480 iş, her adımda JSON/makine bitişi; backend son kaynakla aynı |
| Genel regresyon | PASS37 grup, çıkış0 | Animasyon kodu `ea315a6`; çeviri/kumaş/can/kayıt ve genel UI dahil |
| İlk üç yeni tür native | 978/0,12 durum | `76aa065`; düğme382/4 durum, ütü300/4 durum, o tarihteki sembol paketleme296/4 durum. Sembol kısmı güncel paketleme kabulü değildir |
| Mevcut çorap müşteri teklifleri | 392/0,8 durum | `04fab8c`; 4 boyut ×TR/EN; kabul/red/yeni teklif, diskten devam, gerçek tick |
| Gerçek giysi paketleme | 304/0,4 durum | `04fab8c`; animasyon öncesi TR/EN ×portre/yatay |
| Animasyon kesinti güvenliği | 122/0,5 durum | `ea315a6`: normal, azaltılmış hareket, geri, gerçek makine tick'i, üretim arka plan handler'ı enjeksiyonu |
| Animasyonlu paketleme | 306/0,4 durum | `ea315a6`; TR/EN ×320×568/844×390; her mikro adımda diskten yeni sahne |
| Son hareket/onay karesi | 22/0,1 durum | `b113213`; gerçek konum değişimi ve onay işareti çizim alanı, üç adım/tek ödeme |

Son animasyon/işlem bütünlüğü aynı 5-altın sözleşmesini korur. Modelin doğru adımı
ve varsa son ödülü animasyondan önce atomik snapshot'a girer; tween callback'i
altın vermez. Tween modal içindeki yaşam döngüsü düğümüne bağlıdır. Pencere veya
uygulama kapanınca yeni kaynaklara eski callback gelemez. Azaltılmış harekette
uçan nesne ve sekme yoktur; kısa kapalı paket/onay geçişi vardır.

Bütün native koşular render edilmiş macOS Godot4.6.3/OpenGL ve gerçek InputEvent
fare girdileridir. Manuel test, fiziksel Android/iOS, gerçek mobil OS öldürmesi,
ekran okuyucu veya gönüllü A/B/süre araştırması değildir. Background senaryosu
üretim handler enjeksiyonudur; makine senaryosu gerçek runtime tick'idir.
Native hızları gerçek insan aktif süresi olarak kullanılmaz.

## Başarısız koşular

`failed-runs/` final başarıdan ayrıdır. İlk sürücü silinmiş sahnenin Callable'ını
çağırdı; testin yeni sahnesindeki callback ile düzeltildi. Kayıt sonrası eski
HomeStart görünümü yeniden çizilmiyordu; sürücü güncel görünümü kuruyor.
Yatayda İşe dön gerçekten ekran altında kalıyordu; kompakt görsel/seçimler yan
yana alındı. macOS occluded pencerede frame_post_draw beklemesini durduruyordu;
QA yardımcısı uygulamayı etkinleştirip güncel kontrolü çözüyor. Uzayan bekleme
120 saniyelik test makinesini gerçekten bitirdiğinden fikstür900 saniyeye alındı;
üretim yıkama süreleri değişmedi. Bitiş kontrolleri hâlâ açıkça zamanı bitirip
gerçek timer/phase geçişini bekliyor. Sabit2.5 saniyeye ek sınırlı runtime
beklemesi vardır; modeli doğrudan dry aşamasına geçirerek başarı üretilmez.
Son mevcut teklif ve animasyonlu paketleme koşuları hatasızdır. Eski başarısız
veya iptal edilmiş koşular başarıya dahil edilmez.

## Birlikte inceleme

`tools/preview_four_customer_jobs.gd -- --next-wash --packing-first` ayrı
`/tmp/little-laundry-four-jobs-review/progress.json` dosyasını kullanır. İlk üç
bölüm QA erişimi açıkça verilmiştir; kazanılmış insan ilerlemesi değildir. F8
makineyi bitirir, F9 yeni test yıkaması başlatır. Kabul edilmiş iş silinmez;
paketleme ilk gösterim için yalnız gerçek decline/next yöntemleri kullanılır.
Normal oyuncu kaydı değiştirilmez. `observations.json` yalnız bu QA ortamında
model tamamlanma olayına kadar görünür süre için yerel bir proxy kaydeder;
animasyonun görsel bitişi veya insan aktif eforu ölçümü değildir. Hiçbir insan
kabulü otomatik sonuçtan türetilmez. Kullanıcı ilk uçuşta hizalama hatası bildirdi; o görsel kabul edilmedi. Son hizalama incelemesi açık.

## Kullanıcı uçuş hatası — son düzeltme

Kaynak `ab0686b`: iki somut görsel hata düzeltildi. Önceki animasyon Control’ün
bütün dikdörtgenini paket dikdörtgenine taşıyordu; gerçekte çizilen giysi alanları
farklı boyutta ve farklı dikey merkezdeydi. Global konum ve pivot ölçeğinin
birlikte tween edilmesi de origin kaydırıyordu. İlk durum/kayıt testleri bu
görsel hizalama hatasını yakalamamıştı; o sonuçlar görsel kabul yerine geçmez.

Şimdi tek Node2D taşıyıcısı, sabit80×80 giysi çizim alanını taşır. Kaynak ve hedef
renderer gerçek giysi çerçevelerini verir; merkez/ölçek aynı easing değeriyle
ortak koordinat uzayında güncellenir. Paket içeriğine geçişte aynı çizim alanı
korunur. Sonuçlar:

- `test_packing_geometry_ui.gd`: **761 kontrol/0 hata,4 durum,12 aktarım**. TR/EN,
  320×568/844×390; her üç giysi/hedef. Gerçek karelerde başlangıç/varış merkezi ve
  boyutu1 piksel toleransla eşleşir; yol dışı sapma, ters hareket/taşma ve ölçek
  tutarlılığı denetlenir. Her aktarımın merkez/boyut örnekleri trajectories.json.
- Aynı son kaynakta `test_packing_animation_ui.gd`: **126/0,5 durum**; normal,
  azaltılmış hareket, geri, gerçek makine tick’i ve background handler enjeksiyonu.
- Son hizalama düzeltmesi backend/GameState, görev/ücret kataloğu veya kayıt
  şemasını değiştirmez. Önceki19334 model ve kaynaklı diğer sonuçlar kendi
  tablolarında kalır; bu yeni sayılarla tek committe hepsi yeniden koşuldu denmez.

`native-alignment-summary.json`, iki ham log ve aligned-flight.png son düzeltme
kanıtıdır. Önceki hareket/animasyon sayıları tarihsel kontrol kapsamıdır; kullanıcı
reddedilen ilk uçuşun onaylandığı anlamına gelmez.
