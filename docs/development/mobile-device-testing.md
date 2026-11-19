# Android ve iOS cihaz testi

## Hazırlanan QA paketi

| Platform | Hazır olan | Henüz yapılmayan |
|---|---|---|
| Android | ARM64 debug APK; imza v2/v3,16KB hizalama, kaynak filtresi ve manifest kontrolü | Telefona kurulum ve fiziksel oynanış; yetkili bağlı cihaz sayısı0 |
| iOS | QA export preseti ve Godot4.6.3 iOS şablonu | Kullanıcıda Team ID henüz yok; bu Mac'te Xcode yok; Xcode projesi/IPA ve cihaz testi üretilmedi |

Bu mağaza sürümü değildir. QA kimliği `org.littlelaundry.qa`, sürüm `0.2.0-qa`
(code200). Android minimum API24, hedef API36, yalnız ARM64. Uygulama390×844
tasarımına uygun portre açılır. Üretim uygulaması kimliği veya mağaza kaydı
oluşturulmadı; release/main'e merge veya sürüm etiketi yapılmadı.

APK ana checkout'ta `exports/mobile/LittleLaundry-0.2.0-qa-80cdbdf.apk` içindedir.
Yanındaki JSON ve `docs/testing/mobile-builds/artifact-manifest.json` kaynak
commitini ve SHA256'yı kaydeder. APK/build/SDK dosyaları Git'e eklenmez.
Mevcut reklam/mağaza adaptörleri QA/test adaptörleridir; gerçek ödeme entegrasyonu
#13'te ayrı kapsam olarak kalır.

## Araçlar ve yeniden üretim

```sh
python3 tools/mobile_preflight.py --devices --require android
python3 tools/mobile_preflight.py --devices --require both
```

İlki mevcut izole araçlarla başarılı; ikincisi iOS hazır değilken1 döner.
`build_ready`, cihaz testinin geçtiği anlamına gelmez. Araç seri numaralarını
rapora yazmaz. `--toolchain`, `--godot` ve `--android-sdk` ile yollar verilebilir.

Bu Mac için izole Godot/SDK ana checkout'un `.local-recovery/mobile-toolchain/`
dizininde kuruldu. Portable Godot'un `editor_data` ayarları kullanılır; normal
Godot editörünün SDK ayarları değiştirilmez. Yeni makinede SDK yolları ve sürüme
uygun export şablonları ayrıca hazırlanmalıdır. JDK21.0.9, platform-tools37.0.3,
Android platform36 ve build-tools35.0.1 kullanıldı. Godot4.6.3 exporter'ın varsayılan
hedefi36'dır;35.0.1 build-tools fallback bilgisi verir, imza/hizalama denetimleri geçti.

```sh
# LL_QA_GODOT: izole Godot çalıştırılabilir dosyasının tam yolu.
"$LL_QA_GODOT" --headless --path . --export-debug "Android QA" build/mobile/LittleLaundry-debug.apk
"$LL_QA_GODOT" --headless --path . --export-pack "Android QA" build/mobile/LittleLaundry.pck
python3 tools/verify_mobile_apk.py build/mobile/LittleLaundry-debug.apk --build-tools /path/to/sdk/build-tools/35.0.1
```

Preset yalnız Main sahnesini ve üretim script/varlıklarını toplar. Araştırma,
test harness'leri, editor addon'ları, Markdown/Python notları ve yerel araç dizini
paket dışıdır; font lisansı gibi üretim varlık metinleri korunur. Mobil ETC2/ASTC
importu açık. İlk exporter bu ayar kapalıyken durdu; ilk APK incelemesinde görülen
üç sanat notu da filtreyle çıkarıldı. Son doğrulama temizdir.

## Gerçek cihaz kabulü — iki platformda da açık

Her satır için cihaz modeli/OS, APK veya build hash'i, yapılan son hareket,
sonuç ve ekran görüntüsü kaydedilir. Yapılmayan satır başarılı işaretlenmez.

- [ ] İlk sipariş: bakım → makine → teslim; gerçek altın bir kez ödenir.
- [ ] Yeni bölüm ve “Bu bölümde açılanlar”; küçük Fiş ve Devam erişilir.
- [ ] Ürün miktar/fiyatı ve kumaş uyarısı; tek alım, stok/altın sınırları.
- [ ] Ücretsiz Kitap/ürün bilgisi; açıklama açmak ilerleme/altın değiştirmez.
- [ ] Makine beklerken mevcut küçük iş; ana işe kayıpsız dönüş.
- [ ] Arka plan, ekran kilidi ve kapat/aç; son iş, doz, altın ve hedef korunur.
- [ ] Portre kilidi, çentik/safe-area, sistem geri hareketi ve gerçek dokunma.
- [ ] Telefonun büyük yazı/erişilebilirlik ve azaltılmış hareket ayarları.

Android'de USB hata ayıklama açık/yetkili cihaz bağlanınca cihaz seçilip
`adb -s <cihaz> install -r <APK>` kullanılabilir. Bu turda bu komut çalıştırılmadı.
Mevcut uygulama verisini silen uninstall/reset adımı otomatik yapılmaz.

iOS için `application/app_store_team_id` gerçek10 karakterli değer gerektirir.
Repoda boş kalır; Apple hesabı/parolası, imzalama anahtarı veya provisioning
profili commit edilmez. Kullanıcı Team ID henüz olmadığını belirtti. Xcode ve
uygun cihaz/provisioning tamamlandıktan sonra export/cihaz kabulüne devam edilir.

## Doğrulamanın sınırı

Son APK denetimi gerçek arşiv/imza/hizalama denetimidir. Export edilmiş PCK,
host projeden ayrı süreçte render edildi: Main açılışı, gerçek pointer ve
masaüstü yeniden boyutlandırmada13 kontrol/0 hata;37 genel kontrol de geçti.
Bu yeniden boyutlandırma, telefonda OS rotasyonu veya fiziksel cihaz testi değildir.
PCK probe `preview_mode` ile masaüstü oyuncu kaydını kullanmaz. Ekranlar ve raporlar
`docs/testing/mobile-builds/` içindedir. iOS export'u Team ID eksikliğiyle1 döndü;
başarı sayılmadı. Genel readiness de iOS hazır olmadığını açık raporlar.

Kaynaklar: [Godot4.6 Android export](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_android.html),
[Godot4.6 iOS export](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_ios.html),
[Godot4.6.3 Android exporter](https://github.com/godotengine/godot/blob/4.6.3-stable/platform/android/export/export_plugin.cpp).
