# #1 — Onaylanan release birleşimi ve regresyon kaydı

Issue https://github.com/mervebyrk/LittleLaundry/issues/1
Branch `issue/1-release-nov23-integration`, upstream yok.
Base/hedef `release/v0.2.0` / `b5c3a0237150e02927c2162b0956e9c39cf4204c`.
Kullanıcı23 Kasımda önceki işleri release'e birleştirmeyi açıkça onayladı.

Bu PR yalnız manifest, kabul, kapsam, entegrasyon raporu ve gerçek JSON test
kanıtlarını günceller; scripts/tools üretim ve test kodunu değiştirmez.
#51 d990428, #52 b16e3ea, #53 b5c3a02 ile release'e gerçekten alındı.

Birleşik hazırlıkta21 model grubu ve5 native UI grubu1044/0; gerçek release
üzerinde21/21 model ve2 native grup2035/0. Altı bölüm1444/0,10 sipariş,
16 diskten yeni sahne; arka plan591/0,83 kontrol noktası. Bunlar otomatik
masaüstü/InputEvent testleridir; fiziksel telefon/insan ölçümü sayılmaz.

Kaynak ağacı d6fb008→b5c3a02 scripts/tools paritesi doğrulandı. Yeni özellik
branch'lerinin upstream'i yok; main11f8ef8 ve kullanıcı değişiklikleri korunur.
Main merge/tag/yayın yoktur. Önceki189fc01 APK/PCK yeni kaynağın kabulü değildir.

Geniş #8 ve #15 kapanmaz. Yeni eski-varyant düzeltmesi ayrı issue branch'indedir,
release'e alınmış sayılmaz. Ayrıntılar nov23-integration-report.md ve
`docs/testing/release-integration-nov23/` altındadır.
