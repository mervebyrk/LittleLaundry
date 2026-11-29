# v0.2.0 — Güncel release adayı

29 Kasım 2026: Kullanıcı onayıyla #65, #66, #110 ve #111 release/v0.2.0'a
alındı. Birleşmiş kaynak `cd12797941a6babaff4918740ef10f003351e665`;
son regresyon kaynağı `9b1944d44189b9ae7eed4359df0d58b69d44a2c3`.
[Gerçek merge SHA'ları, testler ve sınırlar](final-integration-20261129.md).

| Issue | Release'e alınan teslim | PR | Durum |
|---|---|---|---|
| #63 | Yanlış ürün/kurutma can rehberi | #65 | Entegre |
| #14 | Çorap/paketleme/düğme/ütü, kayıtlı uygun teklif, askı ve tek5-altın ödeme | #66 | Kod/regresyon tamam ve entegre |
| #7 | Normal M, eşit fixture A/B protokolü, boş form/CSV/stok sayfası, izole başlatıcı | #110 | Teknik hazırlık entegre; insan raporu açık |
| #15 | Gerçek gözlem CSV doğrulama ve Decimal net gelir analizi | #111 | Araç entegre; insan verisi/denge kararı açık |

Son birleşimde25/25 model, native genel37 grup, dört müşteri işi ve M/A/B kit
kontrolleri geçti; analiz23/23 sentetik test geçti. Kesin native sayılar
[sonuç manifestinde](../../testing/release-final-20261129/source-manifest.json).
Ön birleşim altı bölüm1453/0,10 sipariş/16 kayıttan dönüş geçti; birleşmiş oyun
kaynağıyla aynıdır. Önceki testler yeni çalıştırılmış gibi sayılmadı.

#14 görsel insan kabulü #86'da, zorunlu yan hedef #70'te kalır. #7/#15 için henüz
5–8 gönüllü ölçümü yoktur. [Form/protokol](../../research/baseline-study-v1/README.md)
ve [analiz kullanımı](../../research/baseline-study-v1/analysis.md) hazırdır.
Fiziksel telefon/ekran okuyucu/güvenli alan ve mağaza kabulü yapılmadı.
Eski189fc01 APK bu sürümün yeni kodunu içermez; yeni mobil build üretilmedi.

Önceden entegre altyapı: altı bölüm/hedef/garantili sipariş, güvenli kayıt/göç,
tek altın/ürün stoğu, ücretsiz defter/pratik, ücretli bakım ve raf kurtarması,
sonuç/fiş, sade mobil gezinme ve30-dakikada tek-can sistemi.
[20 Kasım](integration-report.md), [23 Kasım diğer işler](remaining-integration-report.md),
[can](life-integration-report.md), [stok kurtarması](stock-recovery-integration-report.md).
[Önceki manifestin tarihsel metni](README-before-final-integration-20261129.md).

Main11f8ef8, kullanıcının yerel değişiklikleri ve origin/main takibi korundu.
Yeni issue/release branch'lerinde upstream yok. Main PR #50 taslak ve çakışmalı;
main'e birleştirme, sürüm etiketi ve yayın yapılmadı.
[Ürün sınırı](scope.md), [bağlayıcı süreç](../../development/release-workflow.md).
