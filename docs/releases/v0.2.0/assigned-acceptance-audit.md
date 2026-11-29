> 29 Kasım güncellemesi: bu eski denetimin #14 insan kabul engeli #86 içine ayrıldı. #14 kod/regresyonu entegre; #7/#15 teknik hazırlık entegre, insan raporları açık. [Güncel durum](final-integration-20261129.md).

# Atanmış açık işler — 24 Kasım 2026 denetimi

Denetim tabanı: `release/v0.2.0@055aa91`. #14 ilk geliştirme `e322104`; gerçek giysi paketleme `5c7db32`, animasyon `ea315a6`, son hizalama `ab0686b`, diğer iş animasyonları `5faae07`; kullanıcı reddi sonrası dikiş/ütü revizyonu `c02fb52` + `e7d6623`; oran/kutusuz işaret düzenlemesi `084d9e6`.
GitHub açık atamaları: #2, #3, #5, #7, #8, #14, #15, #17, #18, #19.
Bu liste “her açık kutu yapılmamış kod” anlamına gelmez; tarihsel günlükler ve bağımlılıklar ayrı değerlendirilir.

| Issue | Tamamlanmış teknik kapsam | Gerçek kapanış eksiği |
|---|---|---|
| #2 | Altı bölüm, gerçek teslim hedefi, katalog uygunluğu, göç ve harita entegrasyonu | Kayıtlı genel kabul kapısı #44/#46/#1: son kullanım/cihaz ve sürüm kabulü. Bilinen açık bölüm motoru yazılım hatası yok. |
| #3 | Garantili ana sipariş, kilitli içerik filtresi, deterministik sepet ve kayıt devamı | #14 dört türün ortak teklif kabulü/entegrasyonu; var olmayan zorunlu yan iş hedefleri sessizce desteklenmiş sayılmaz. |
| #5 | Tek sepet rezervi, altınla paket, raf kurtarması, paid-care stokta bekleme | Gerçek çoklu ana sipariş rezervi #9, bütün yan iş erişimleri, gerçek sağlayıcı #13 ve uzun dönem denge #15. |
| #7 | Kaynak araştırması, çalışan prototipler ve tekrarlı ekonomi modeli | En az A/B gönüllü gözlemi, gerçek aktif süre/net altın-dakika/tekrar isteği; #14 ve #15 nihai kabulü. Otomatik süreden insan ölçümü üretilemez. |
| #8 | Ücretli gerçek varyant bakımı, ücretsiz pratik, raf kurtarması ve müşteri teklif temeli | #14’ün dört tür ortak kabulü, çoklu ana rezervi ve #7/#15 genel denge kabulü. |
| #14 | Dört tür için bölüm erişimi, kayıtlı torba, kabul/red, iş adımı, duraklatma ve tek ödeme uygulandı | İlk native978/0, son giysi hizalama761/0 ve kesinti126/0 geçti. Yeni portre504/0, yatay500/0, animasyon256/0 ve çorap yerleşimi112/0 geçti. Son kullanıcı görsel değerlendirmesi ve koşullu zorunlu yan iş hedefi/garanti kapsamı açık; henüz release’e alınmadı. Yeni PR açık kalır; kendi başına release’e eklenmez. |
| #15 | Sürümlü teklif, kesirli sarf/net, gerçek cüzdan ve paket model araştırması | Yeni türlerle insan aktif süre/net-dakika, kira/kapasite amortismanı ve reklam/IAP duyarlılık dengesi. Yeni üç tür için kullanıcı onaylı test ücreti 5 altındır; nihai süre dengesi değildir. |
| #17 | Üç sekme, ayrılmış mağaza, altın paket kabuğu ve güvenli geri dönüş | #14 yeni tür sunumunun ortak kabulü; #13 gerçek Altın Al sağlayıcısı ve kaydedilmiş fiziksel kullanım kabulü. |
| #18 | Bakım/Makine/Teslim, gerçek sekiz faz, dokunma ve süreç/kayıt devamı | #14 dört tür yaşam döngüsünün son kabulü, gerçek mobil OS kesintisi ve kullanıcı değerlendirmesi. |
| #19 | Teklif/ödeme/fiş/hedef ve bölüm açılışı sözleşmesi | Yeni tür sonuçlarının son kabulü, ilişkili #13/#15 ve kullanıcı/cihaz kabulü. |

## Bu devamın kapsamı

#14’te paketleme, düğme ve ütü uygulandı. Çorap yalnız çalışan makine sırasında
teklif edilir; diğer üç tür de aynı isteğe bağlı yıkama girişi ve kayıtlı teklif
akışını kullanır. Ana ekrana dört yeni düğme eklenmez. Makinesiz/sıfır kaynak
çıkmazı mevcut raf işi üzerinden çözülür; çorap bu amaçla sürekli açılmaz.

Test ücretleri: dört türün her biri 5 altın. Eski v1 ücret kataloğu değiştirilmedi;
yeni türler v2 katalog kaydıyla doğrulanır. Ana bölüm hedefleri hâlâ yalnız gerçek
ana teslimlerden ilerler. Bu değişiklik yeni zorunlu yan iş hedefi eklemez.

#14’ün geliştirilmesi daha önceki v0.2.0 sınırlı kapsamına kendiliğinden entegre
olduğu anlamına gelmez. PR ayrı incelemede kalır; release/main birleşimi ve sürüm
etiketi bu çalışmanın onayı değildir.

## Dış kabul sınırı

#46 iPhone 11/iOS 18.6.2 testi bu Mac’te ertelenmiştir. Gerçek Android cihaz
kabulü de yapılmış değildir. Yeni yazılım testi bu engelleri kaldırmaz. Gönüllü
araştırma katılımcılarına mesaj göndermek veya onaylarını varsaymak bu işin parçası
değildir. Bu kapılar tamamlanmadan bağlı genel issue’lar tamamlandı diye kapanmaz.
