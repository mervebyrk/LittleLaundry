# İlk release için onaylanan sınır

15 Kasım 2026’da mevcut oynanışı sağlamlaştırma sınırı onaylandı.
20 Kasım 2026’da kullanıcı kalan ilk-release düzeltmelerinin ve branch
birleşimlerinin yapılmasını istedi.23 PR release/v0.2.0’a alındı;
güncel entegrasyon/kabul [README.md](README.md) ve
[integration-report.md](integration-report.md) içinde izlenir.

İçerik: ana siparişlerle altı bölüm, mevcut çorap/raf işleri, tek altın cüzdanı,
sürdürülebilir stok kurtarması, ücretsiz tarif bilgisi, güvenli kayıt ve
sade ana ekran → Bakım/Makine/Teslim akışı. 23 Kasım kullanıcı onayıyla PR #51–#53 de release’e alındı: kalıcı çorap
müşteri teklifi, yönlendirmeli ücretsiz pratik ve doğrudan ücretli varyant bakımı.
Ücretli bakım mevcut tek aktif ana siparişin dozlarını öncelikli ayırır ve
kaynak sipariş kimliğine göre kota tutar. Kullanıcı maliyet/net ve ayrı kabul
ekranını istemedi; arayüz yalnız altını ve yapılacak eylemi gösterir.
Backend ücret G=ceil(doğru tarif maliyeti+5); ikinci para veya XP yoktur.
23 Kasım sonraki kullanıcı onayıyla PR #56 da `3da3437` içinde entegredir:
stok bekleyen bakımdan sınırlı raf kazancı→gerçek paket→aynı müşteri/adıma dönüş.
Diğer açık işler için sonraki kullanıcı onayıyla PR #55 eski varyant devamı ve
PR #58 / #57 tekrarlı ekonomi araştırması da entegredir (771d540). Araştırma
üretim fiyatı değiştirmez; eski kabul edilmiş bakım12-altın sözleşmesini korur.

23 Kasım kullanıcı onayıyla PR #61 `b00b913` içinde entegredir. Canlar30 dakikada
birer birer yenilenir; kapasite5, yeni boş döngünün tam dolumu150 dakikadır.
Ana göstergede kalp sayısı/saat/dolum çizgisi, tam dolumda Dolu vardır.0 canla
bekleme sonrasında ilk canla devam edilebilir; görülen eski fiş yeniden açılmaz.

Bölümler gerçek sipariş/içerik hedefleriyle açılır. Altın, reklam, IAP ve XP
hedefin yerine geçmez. Zorunlu sipariş yalnız şansa bırakılmaz. Düşük bakiye
kalıcı hakları geri almaz; harcanan dozun maliyeti tekrar altından kesilmez.
Tek sepetle ve reklam/IAP kullanmadan mevcut içerik bitirilebilir.

Sonraki sürümde kalan işler:

- #7: gönüllülerle gerçek süre/erişilebilirlik/tekrar isteği araştırması.
- #8/#14: paketleme/düğme/ütü ve dört tür ortak rastgele müşteri teklifi.
- #8: serbest yanlış ürünlü bakım; eski varsayılan-dışı kayıt devamı #55 ile entegredir.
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
