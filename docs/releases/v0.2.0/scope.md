# İlk release için onaylanan sınır

15 Kasım 2026’da mevcut oynanışı sağlamlaştırma sınırı onaylandı.
20 Kasım 2026’da kullanıcı kalan ilk-release düzeltmelerinin ve branch
birleşimlerinin yapılmasını istedi.23 PR release/v0.2.0’a alındı;
güncel entegrasyon/kabul [README.md](README.md) ve
[integration-report.md](integration-report.md) içinde izlenir.

İçerik: ana siparişlerle altı bölüm, mevcut çorap/raf işleri, tek altın cüzdanı,
sürdürülebilir stok kurtarması, ücretsiz tarif bilgisi, güvenli kayıt ve
sade ana ekran → Bakım/Makine/Teslim akışı. Yeni özellik havuzu büyütülmez.

Bölümler gerçek sipariş/içerik hedefleriyle açılır. Altın, reklam, IAP ve XP
hedefin yerine geçmez. Zorunlu sipariş yalnız şansa bırakılmaz. Düşük bakiye
kalıcı hakları geri almaz; harcanan dozun maliyeti tekrar altından kesilmez.
Tek sepetle ve reklam/IAP kullanmadan mevcut içerik bitirilebilir.

Sonraki sürümde kalan işler:

- #7: gönüllülerle gerçek süre/erişilebilirlik/tekrar isteği araştırması.
- #8/#14: paketleme/düğme/ütü ve dört tür ortak rastgele müşteri teklifi.
- #9: çoklu ana sipariş ve gerçek istasyon/kapasite kuyruğu.
- #10: isteğe bağlı müşteri hedefleri ve ileri ustalık/bonus akışı.
- #11: su sıcaklığı, kase/karışım ve kısmi temizlik.
- #12: yeni giysi/zor kir/file torba içerik bölümleri.
- #13: gerçek altın reklamı/IAP/bildirim sağlayıcıları.
- #5/#15’in çoklu rezerv ve uzun dönem fiyat/süre/net denge kapsamı.

Mevcut çorap yalnız çalışan makine bekleyişindedir. Makine yokken sıfır kaynak
çıkışı ayrı raf işidir. Gelecekteki dört iş bu ilk-release akışının önkoşulu değildir.
Geniş issue’larda kalan kapsamlar açık tutulur; tamamlanmış gibi gösterilmez.

Gerçek Android/iOS kabulü ve ekran okuyucu/güvenli alan kontrolü hâlâ gerekir.
Kullanıcı onaylı release birleşimi, fiziksel cihaz veya mağaza yayını değildir.
Main ayrı PR ile incelenir; bu belgeler main merge/tag onayı sayılmaz.
