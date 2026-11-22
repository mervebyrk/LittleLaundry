# Entegrasyon kayıtları

Güncel #51/#52/#53 birleşimi ve gerçek release regresyonu:
[23 Kasım raporu](nov23-integration-report.md).
Aşağıdaki20 Kasım raporu189fc01 kaynağının tarihsel kanıtıdır.

---

# v0.2.0 release entegrasyonu — 20 Kasım 2026

Kullanıcı kalan ilk-release düzeltmelerini ve branch birleşimlerini açıkça onayladı.
23 geliştirme PR’ı merge commitleriyle `release/v0.2.0` içine alındı.
Üretim/test kaynağı: `189fc01c0c09854a392d3ead13eff68e0b49de0f`.
Yerel release ref’i fast-forward eşitlendi; upstream eklenmedi.
Main `11f8ef8` kaldı; main merge, sürüm etiketi ve mağaza yayını yapılmadı.

## Gerçek birleşimler

| PR | Kaynak uç | Merge commit |
|---|---|---|
| [#21](https://github.com/mervebyrk/LittleLaundry/pull/21) | `125fc10` | `15d82e3` |
| [#22](https://github.com/mervebyrk/LittleLaundry/pull/22) | `8370f23` | `252e5c2` |
| [#23](https://github.com/mervebyrk/LittleLaundry/pull/23) | `5f4061a` | `9555cbd` |
| [#24](https://github.com/mervebyrk/LittleLaundry/pull/24) | `1c1ba35` | `896f5a2` |
| [#25](https://github.com/mervebyrk/LittleLaundry/pull/25) | `54dc784` | `c5e4df5` |
| [#27](https://github.com/mervebyrk/LittleLaundry/pull/27) | `42874ac` | `41d123f` |
| [#28](https://github.com/mervebyrk/LittleLaundry/pull/28) | `5759606` | `03ff30d` |
| [#31](https://github.com/mervebyrk/LittleLaundry/pull/31) | `3efa398` | `151c195` |
| [#32](https://github.com/mervebyrk/LittleLaundry/pull/32) | `766d080` | `6b70cb4` |
| [#33](https://github.com/mervebyrk/LittleLaundry/pull/33) | `a6ea814` | `0851d28` |
| [#34](https://github.com/mervebyrk/LittleLaundry/pull/34) | `874fc8b` | `4ff9685` |
| [#35](https://github.com/mervebyrk/LittleLaundry/pull/35) | `e7bdc38` | `e444d7f` |
| [#36](https://github.com/mervebyrk/LittleLaundry/pull/36) | `eb69e06` | `22b5efe` |
| [#37](https://github.com/mervebyrk/LittleLaundry/pull/37) | `5e2ce1b` | `abe6a5b` |
| [#38](https://github.com/mervebyrk/LittleLaundry/pull/38) | `e1ae496` | `a5c192c` |
| [#39](https://github.com/mervebyrk/LittleLaundry/pull/39) | `338f92b` | `2b6ab71` |
| [#40](https://github.com/mervebyrk/LittleLaundry/pull/40) | `fb60210` | `9106aac` |
| [#41](https://github.com/mervebyrk/LittleLaundry/pull/41) | `46a5161` | `40561e9` |
| [#42](https://github.com/mervebyrk/LittleLaundry/pull/42) | `0bb369f` | `0aeeaf3` |
| [#43](https://github.com/mervebyrk/LittleLaundry/pull/43) | `8df9aff` | `98068c5` |
| [#45](https://github.com/mervebyrk/LittleLaundry/pull/45) | `f2ad593` | `f53223a` |
| [#47](https://github.com/mervebyrk/LittleLaundry/pull/47) | `3fc6a5b` | `f50b345` |
| [#48](https://github.com/mervebyrk/LittleLaundry/pull/48) | `48ebf04` | `189fc01` |

Bütün23 kaynak uç ve merge commit’i189fc01 geçmişindedir. 189fc01 ağacı son
test edilmiş PR #48 ağacıyla birebir aynı: `integrated-ancestry.json`,
`tree-verification.json`. Branch silme/force/squash/rebase yapılmadı.

## Kabul durumu

Birleşmiş release üzerinde18 model/kayıt/ekonomi grubu geçti. 12 native UI grubu da geçti: toplam7997 kontrol,0 hata. Gerçek sonuçlar
`merged-models.json`, `merged-native.json` ve `summary.json` içinde.
Altı bölüm1606/0,11 gerçek InputEvent siparişi,17 diskten yeni sahneye devam;
serbest tekrar18/0. Bu otomatik macOS testidir; insan veya fiziksel telefon değildir.
Ana zincirde animasyon0.1 ölçek ve yıkama1 saniye test hızlandırması var;
stok/altın/kalite/teslim hedefi enjeksiyonu yok. İnsan süresi/altın-dakika ölçülmedi.

## Mobil teslim ve kalan kapılar

Android QA189fc01 gerçekten üretildi;ARM64,imza v2/v3,paket filtresi ve16KB
hizalama geçti. SHA256 `e97352a9e5309bb4c8129020e2aaa3f6ed1769fc1a8b84cbc822edcb2b607f2b`.
Ana checkout yerel dosyası: `exports/mobile/LittleLaundry-0.2.0-qa-189fc01.apk`.
Önceki APK’lar korunur. `device-preflight.json`:0 yetkili Android cihazı;
iOS Team ID ve tam Xcode yok. Gerçek Android/iOS kabulü ve ekran okuyucu/
safe-area/platform yazı ölçeği #46/#20’de açık kalır.

#7–#14 yeni araştırma/iş/sağlayıcı kapsamları ve #15 uzun dönem denge, onaylı
ilk-release sınırını genişletmez. #8/#14 yalnız mevcut çorap/raf bileşenleri
alındı diye tamamlanmış sayılmaz. Geniş issue’lar kalan kapsamlarıyla açık kalır.


## Tekrar çalıştırma ve kapsam

`python3 tools/run_model_regressions.py --output /tmp/ll-release-merged-models --timeout 600`
ve `tools/run_ui_regressions.py` ile `merged-native.json` içindeki12 dosya
sırayla çalıştırıldı (`--timeout 1800`). 
Önceki final-chapter kayıt dizini silinmedi; ayrı tarihli dizine taşınıp bu tur
yeni11 teslim/17 devam kaydı üretildi. Test kayıtları normal oyuncu kaydı değildir.

Bu raporu ekleyen PR yalnız docs/test kanıtları ve paketlenmeyen inceleme aracıdır;
üretim scripts/scenes/assets/project/export ayarlarını değiştirmez. Ana checkout’un
kullanıcıya ait release-workflow.md değişikliği korunur. Geniş issue’lar tam
kapsam/kabul bitmeden kapatılmaz; önceden bitmiş #4/#6/#16/#26/#29/#30 kapalı
ve mervebyrk ataması doğrulandı.

PCK kaynak klasörü overlay’i olmadan `/tmp` altında `--main-pack` ile açıldı:
13 kontrol/0 hata, gerçek Start pointer girdisi, font/art ve yeniden boyutlandırma.
Bu Android/iOS kurulum testi değildir. Kanıt `packed-native.log` ve
`packed-portrait.png`/`packed-landscape.png`; normal oyuncu kaydı kullanılmadı.
