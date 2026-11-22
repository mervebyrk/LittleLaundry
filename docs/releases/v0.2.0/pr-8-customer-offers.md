# #8 — Makine beklerken kalıcı müşteri teklifi

Issue: https://github.com/mervebyrk/LittleLaundry/issues/8

- Branch: `issue/8-customer-offers`; upstream yok.
- Hedef: `release/v0.2.0`; taban `31e3a3d545b9c3dee63e1a5bde5ecea0b4a7c912`.
- Uygulama/test commit: `c29bc28`; kanıtlar bu paketin belge commitindedir.
- Durum: açık taslak PR; release'e dahil değil. Kullanıcıyla birlikte test bekliyor.

## Davranış

Çorap teklifinde müşteri ve ücret önceden görünür; kabul/red ve açık Yeni teklif
adımı vardır. Ekranı aç/kapatma ve diskten dönüş teklif/iş kimliğini korur.
Kabul tek kayıt sinyalinde gerçek işe bağlanır. Makine bittiğinde yarım iş korunur;
bitmiş iş yeniden ödenmez. Eski aktif iş benimsenir; bilinmeyen kayıt korunur.
TR/EN, kısa ekran ve uzun müşteri adı kontrol edildi. Ana sipariş kuralları ve
çorap ödülü (5 altın) değişmedi.

## Gerçek doğrulama

Kanıt: `docs/testing/customer-offers/`.

- `python3 tools/run_model_regressions.py`: 19/19 grup geçti; teklif modeli 258 kontrol/0 hata.
- Yeni native Godot UI: 320×568, 390×844, 844×390 ve 768×1024, TR/EN.
  392 kontrol/0 hata, sekiz senaryo. Kabul/red, yeniden açma, gerçek eşleme, diskten dönüş ve makine bitişi oynandı.
- Küçük ekran ek kontrolü: 84/0, iki dil; uzun ad ve makine sonrası tamamlanmış iş mesajı.
- Mevcut çorap UI: 72/0; yerleşim 112/0.
- Arka plan/kayıt dönüşü: 591/0, 83 kontrol noktası.
- Gerçek ana sipariş UI akışı: 97 kontrol geçti.

UI testleri render edilmiş arayüze gerçek InputEvent gönderir; otomatik testtir.
Yan iş testleri önceden ayrılmış test sepeti ve test makine süresi kullanır;
ana siparişin tamamının oynandığı iddiası yalnız ayrı primary-order kanıtına aittir.
Fiziksel telefon testi ve kullanıcı kabulü henüz yapılmadı.

İlk denemelerde testin kapanmış sahne Callable'ını çağırması ve boş hedef
kümelerini ham sözlük olarak karşılaştırması düzeltildi. Kayıt sonrası tamsayı
metadata kanonikleştirmesi eklendi; sıra eşitliği 24 devam adımında doğrulandı.
İlk arka plan testinde formula-2 aksiyonu bulunamadı; aynı beklentilerle tekrar
591/0 geçti. Bu ilk başarısızlık ayrıca saklandı; kök neden doğrulanmış değildir.

## Kalanlar / alınma kararı

Bu PR #8'in tamamı değildir; issue kapanmaz. Varyantlı ücretli bakım, ana stok
rezervi, çoklu sipariş kotası, ödülsüz pratik ve #14'teki diğer üç tür ayrı iştir.
Dört tür sıralayıcısının model testi bu türlerin UI/oynanışını sağlamaz.
#15 kapsamında insanla ekonomik denge incelemesi sürer.

Önce kullanıcı mevcut teklifi oynayarak inceler. Sonra açık onayla release'e
alınabilir ve toplu regresyon yapılır. Release/main PR'ı otomatik birleştirilmez;
release manifestine bu çalışma henüz entegre diye yazılmaz.
