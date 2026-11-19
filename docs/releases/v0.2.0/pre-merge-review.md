# Güncel durum — 20 Kasım 2026

Kullanıcı onayıyla23 geliştirme PR’ı artık release/v0.2.0 içindedir.
Kaynak189fc01; güncel kayıt [integration-report.md](integration-report.md).
Aşağıdaki18 Kasım tablosu tarihsel birleşim öncesi denetimdir; güncel açık PR
sayısı veya güncel kabul listesi değildir. Main/tag/yayın yapılmadı.

---

# v0.2.0 birleşim öncesi kontrol

18 Kasım 2026 GitHub ve yerel commit denetimi. Bu belge merge veya kullanıcı onayı değildir.

## Açık PR sırası

21 açık PR'ın tamamı `release/v0.2.0` hedeflidir. Denetimde release ucu
`4bdb9e0` idi; hiçbir PR entegre edilmiş sayılmaz. Aşağıdaki her PR'ın denetlenen
ucu, sonraki PR'ın geçmişindedir (20/20 `git merge-base --is-ancestor`).
Son #44 test eki aynı PR #45 üzerinden devam eder; birleşimden önce güncel uçlar
tekrar okunmalıdır.

| PR | Branch | Denetlenen uç |
|---|---|---|
| [#21](https://github.com/mervebyrk/LittleLaundry/pull/21) | issue/2-chapter-progression | 125fc10 |
| [#22](https://github.com/mervebyrk/LittleLaundry/pull/22) | issue/3-order-generation | 8370f23 |
| [#23](https://github.com/mervebyrk/LittleLaundry/pull/23) | issue/6-save-migration | 5f4061a |
| [#24](https://github.com/mervebyrk/LittleLaundry/pull/24) | issue/4-chapter-notebook | 1c1ba35 |
| [#25](https://github.com/mervebyrk/LittleLaundry/pull/25) | issue/16-chapter-map | 54dc784 |
| [#27](https://github.com/mervebyrk/LittleLaundry/pull/27) | issue/5-gold-stock-economy | 42874ac |
| [#28](https://github.com/mervebyrk/LittleLaundry/pull/28) | issue/15-reward-net-calculation | 5759606 |
| [#31](https://github.com/mervebyrk/LittleLaundry/pull/31) | fix/29-comprehensive-regression | 3efa398 |
| [#32](https://github.com/mervebyrk/LittleLaundry/pull/32) | issue/26-mobile-results-layout | 766d080 |
| [#33](https://github.com/mervebyrk/LittleLaundry/pull/33) | issue/17-mobile-home-layout | a6ea814 |
| [#34](https://github.com/mervebyrk/LittleLaundry/pull/34) | issue/2-chapter-release-acceptance | 874fc8b |
| [#35](https://github.com/mervebyrk/LittleLaundry/pull/35) | issue/3-release-order-access | e7bdc38 |
| [#36](https://github.com/mervebyrk/LittleLaundry/pull/36) | issue/5-safe-material-purchases | eb69e06 |
| [#37](https://github.com/mervebyrk/LittleLaundry/pull/37) | issue/15-versioned-reward-quotes | 5e2ce1b |
| [#38](https://github.com/mervebyrk/LittleLaundry/pull/38) | issue/19-visible-reward-contract | e1ae496 |
| [#39](https://github.com/mervebyrk/LittleLaundry/pull/39) | issue/17-three-tab-navigation | 338f92b |
| [#40](https://github.com/mervebyrk/LittleLaundry/pull/40) | issue/18-three-stage-workflow | fb60210 |
| [#41](https://github.com/mervebyrk/LittleLaundry/pull/41) | issue/2-final-release-chain | 46a5161 |
| [#42](https://github.com/mervebyrk/LittleLaundry/pull/42) | issue/19-release-receipt-goals | 0bb369f |
| [#43](https://github.com/mervebyrk/LittleLaundry/pull/43) | issue/18-tap-and-resume | 8df9aff |
| [#45](https://github.com/mervebyrk/LittleLaundry/pull/45) | issue/44-mobile-information-density | 5584f1a |

Bu sıra yalnız bağımlılık sırasıdır. Onaydan sonra geçmişi koruyan birleşim,
yığılmış PR'ların zaten alınan commitlerini tekrar sunmasını önler. Squash/rebase
seçilirse sonraki bağımlı PR'ların tabanı ve farkı yeniden kontrol edilmelidir.
Bu turda merge, rebase, main push veya etiket oluşturulmadı. Issue/release branch'leri
upstream'siz; mevcut main → origin/main takibi korunur.

## Kalan kapılar

- Son görünümün kullanıcı kabulü; “devam” tek başına otomatik merge onayı yapılmadı.
- Tüm ürün/büyük yazı testi #44'te ayrıca izlenir. Otomatik macOS testi telefon testi değildir.
- Kullanıcı Android ve iOS hedeflerini ikisini seçti. #46 ile QA build hazırlığı devam eder.
- Denetim sonrasında #46 Android/iOS presetlerini ekledi ve Android QA APK üretti.
  iOS Team ID/Xcode ve iki gerçek cihaz kabulü açık; IPA/telefon testi yapılmadı.
- Hedef belirlenince cihazda ilk sipariş, bölüm açılışı, ürün alımı, uyarılar,
  makine bekleme/geri dönüş, arka plan/yeniden açma ve ekran güvenli alanı doğrulanmalı.
- Kullanıcı onaylı PR birleşimlerinden sonra birleşmiş release üzerinde bölüm,
  kayıt, altın/stok ve tekrar ödeme regresyonu çalıştırılmalı. Önceki branch testleri
  bu son birleşim testinin yerine geçmez.

İlk release dışı paketleme/düğme/ütü, çoklu sipariş ve gerçek reklam/IAP adaptörleri
bu kontrol listesiyle tamamlandı sayılmaz; mevcut kapsam sınırı korunur.


#46 test build devamı PR #47 açık/taslak, PR #45 sonrasına bağımlıdır. Android yerel QA APK hazır; iOS ve iki fiziksel cihaz kabulü açık. Kaynak `80cdbdf`, paket `pr-46-mobile-builds.md`; release'e entegre edilmedi.
