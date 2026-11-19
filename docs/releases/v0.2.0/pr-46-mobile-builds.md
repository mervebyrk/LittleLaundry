# #46 — Android QA APK ve iOS export hazırlığı

Issue: https://github.com/mervebyrk/LittleLaundry/issues/46
PR: https://github.com/mervebyrk/LittleLaundry/pull/47
Branch: `issue/46-mobile-device-builds`; hedef `release/v0.2.0`.
Taban `f2ad593` / açık PR #45 ve önceki test edilmiş zincire bağımlı.
Kod `f2bf1f4`, portre düzeltmesi/son build kaynağı `80cdbdf`. Upstream yok.

Oyunun Android/iOS export presetleri ve mobil texture importu yoktu.
Android QA için gerçek ARM64 APK üretildi. iOS preseti/şablonu hazırlandı;
Team ID kullanıcıda henüz yok ve bu Mac'te tam Xcode yok. iOS tamamlanmadı.

## Değişiklik ve doğrulama

- Main sahnesi ve üretim varlıkları paketlenir; tools/docs/addons/yerel araçlar ve
  sanat Markdown notları dışarıda. Kaynak dışlama APK içinden doğrulandı.
- Mevcut portre tasarımı için açık orientation=1; mobil ETC2/ASTC importu açık.
  Eksik üretim script UID'leri kaydedildi. `docs/.gdignore` araştırma görsellerinin
  editör tarafından gereksiz importunu önler; araştırma içeriği değiştirilmedi.
- İzole portable Godot4.6.3, SDK ve şablonlar kullanıldı. Genel Godot/SDK ayarları,
  normal oyuncu kaydı ve root'taki kullanıcı değişiklikleri korunur.
- Gerçek APK:77422911 byte, `org.littlelaundry.qa`, code200 /0.2.0-qa,
  ARM64, min API24/target36, portre. İmza v2/v3 ve16KB hizalama geçti.
- Kaynaklar/test harness'leri dışlama, font ve artwork varlığı kontrolü geçti.
- PCK ayrı süreçte `--main-pack` ile render edildi:13/0 gerçek input/açılış ve
  masaüstü yeniden boyutlandırma kontrolü;37 genel regresyon kontrolü geçti.
- Android cihaz sorgusu0 yetkili cihaz gösterdi; kurulum/telefon oynanışı yok.
- iOS exporter gerçek denemede Team ID eksikliğiyle1 döndü. iOS ZIP/IPA yok.
  `mobile_preflight --require both` hazır değil sonucu verir; başarı sayılmaz.
- İlk mobil texture import hatası ve ilk APK'ya giren üç sanat notu düzeltildi;
  ilk başarısız denemeler final başarı sayılmadı.

Komutlar ve cihaz kabul listesi: [mobile-device-testing.md](../../development/mobile-device-testing.md).
Kanıt/SHA256: `docs/testing/mobile-builds/`. Yerel teslim dosyası:
`exports/mobile/LittleLaundry-0.2.0-qa-80cdbdf.apk` (ana checkout, Git dışı).
Bu mağaza yayını veya tamamlanmış Android/iOS fiziksel QA değildir.

## Kalanlar

Her iki gerçek cihazda kabul, iOS Team ID/Xcode/provisioning ve gerçek iOS export'u
bekler. Issue genel kapsamı bitmediği için açık/atanmamış kalır. Bu PR taslak/açık
ve ilgili release'e hedeflidir; kullanıcı onayı olmadan merge yapılmaz.
Onaylı birleşimlerden sonra birleşmiş release regresyonu ayrıca çalıştırılır.
