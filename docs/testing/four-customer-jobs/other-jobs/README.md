# #14 — Çorap, düğme ve ütü görsel etkileşimleri

25 Kasım 2026. Üretim/test kaynağı `5faae07`; taban `release/v0.2.0@055aa91`.
Bu ek çalışma PR #66 içindedir, henüz release'e entegre değildir.

Çorap seçimi gerçek eş yuvasına taşınır, çift yan yana görünür. Düğme seçiminden
sonra dikiş hedefleri büyük düğmenin üzerinde gösterilir; iğne/iplik hareketi
çizgiyi oluşturur. Ütüde hedefler doğrudan giysinin kırışıklıklarıdır; ütü hareketi
kırışıklığı giderir. Her dokunma hedefi en az48×48; dar yatayda görsel ve seçimler
yan yana, müşteri/ücret başlığı tek satırdır. Azaltılmış harekette uçuş/alet
hareketi yoktur; tamamlanmış eş/dikiş/düz bölge kısa geçişle gösterilir.

Model adımı önce kaydedilir. Görsel katman modal yaşam döngüsüne bağlıdır;
eski callback yeniden ekran açamaz/ödeme yapamaz. Çift dokunma kilitlenir.
Her tamamlanmış iş5 altındır; can, stok, kalite ve ana hedefler değişmez.

## Gerçek test sonuçları

- Dar portre320×568: **504 kontrol/0 hata,6 durum**; paket/düğme/ütü ×TR normal/EN azaltılmış hareket.
- Yatay844×390: **500/0,6 durum**; aynı kapsam. Her mikro adımda gerçek makine bitişi ve diskten yeni sahne devamı; son ödeme yalnız bir kez.
- Diğer iş animasyonu: **256/0,9 durum**; üç türde normal/azaltılmış hareket,
  çift dokunma, gerçek başlangıç/varış çorap sınırları, dikiş/ütü ilerlemesi,
  geri çıkış, gerçek makine tick'i, background handler enjeksiyonu, kayıt/yükleme ve tek ödeme.
- Çorap yerleşimi: **112/0**; dört boyut320×568/390×844/844×390/768×1024 ×TR/EN.
- Paketleme hizalama regresyonu: **768/0,4 durum,12 aktarım**; gerçek karelerde kaynak/varış, merkez yolu, ölçek ve tek ödeme. Kare sayısına bağlı kontrol toplamı önceki761 sonucundan farklıdır.
- Genel regresyon: **PASS37 grup**; bu çalışma sırasında geçti. Son görsel ölçü/yerleşim ayarlarından önceki kaynakta koştu; son native koşular tam `5faae07` kodundadır.

Komutlar: `Godot --path . --script res://tools/test_four_customer_jobs_ui.gd -- --smoke`
ve `--landscape-only`; ardından
`python3 tools/run_ui_regressions.py --output /tmp/ll14-other-motion --tests test_other_job_motion_ui.gd test_recovery_layout_ui.gd test_packing_geometry_ui.gd --timeout 600`.
Ham native loglar ve özetler bu klasördedir. İlk derleme Main içindeki tanımsız
BORDER sabiti nedeniyle başarısızdı; Design.BORDER kullanılarak düzeltildi.
`failed-initial-compile.out` başarı sonuçlarından ayrı korunur.

Bunlar Godot4.6.3/macOS render edilmiş gerçek InputEvent otomatik testleridir.
Manuel kullanıcı kabulü, fiziksel telefon veya gerçek mobil OS öldürmesi değildir.
İnsan aktif süre/net altın-dakika ölçümü yapılmadı. Eski19334/0 model sonucu bu
çalışmada tekrar koşulmadı; model dosyaları değişmedi, önceki kaynak raporda kalır.

## Birlikte inceleme ve kalanlar

`tools/preview_four_customer_jobs.gd -- --next-wash --job=buttons` ayrı QA kaydıyla
açılır. F8 makineyi bitirir, F9 yeni test yıkaması başlatır. Kullanıcının normal
kaydı kullanılmaz; bölüm erişimleri test fikstürüdür. Son kullanıcı görsel kabulü
beklenir. Koşullu zorunlu yan iş hedefi/garantili teklif kapsamı hâlâ uygulanmadı;
mevcut bölüm kataloğu ana teslim hedeflidir. Bu yüzden #14 açık ve PR taslak kalır.
