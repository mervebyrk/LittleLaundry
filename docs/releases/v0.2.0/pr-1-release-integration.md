# #1 — v0.2.0 birleşim ve kabul raporu

Issue: https://github.com/mervebyrk/LittleLaundry/issues/1
Branch `issue/1-release-integration` → `release/v0.2.0`; upstream yok.
Taban/test kaynağı `189fc01`: önceki23 PR artık gerçekten release içindedir.
Kullanıcı20 Kasım2026’da birleşimleri açıkça onayladı; merge commitleri korundu.

Bu paket güncel manifest/kapsam/kabul belgeleri, gerçek JSON/log/screenshot
kanıtları ve ayrı kayıt kullanan inceleme girişini ekler. Üretim oyun kodu,
ödül/ürün/kayıt şeması veya export ayarları değiştirilmez.

Birleşim sonrası18 model grubu,12 native InputEvent/UI grubu7997 kontrol/0 hata;
altı bölüm11 sipariş/17 diskten devam; bağımsız PCK13/0.
Android QA189fc01 üretildi, imza/ARM64/içerik/16KB hizalama geçti.
Kaynak ağaç ve23 PR’ın ancestry denetimi `docs/testing/release-integration/`.
Tam kayıt [integration-report.md](integration-report.md). Otomatik test fiziksel
telefon/insan araştırması değildir; hızlandırılmış test süreleri raporda açıktır.

Gerçek Android/iOS kabulü, iOS Team ID/Xcode ve genel ekran okuyucu/safe-area
kontrolü bekler. Sonraki sürüm özellikleri eklenmedi; geniş issue’lar kapanmaz.
Main için ayrı taslak PR hazırlanır; main merge/tag/yayın bu pakette yoktur.
Normal oyuncu kaydı ve ana checkout’taki kullanıcı değişiklikleri korunur.

İnceleme: `Godot --path . --script tools/preview_integrated_release.gd`;
ayrı kayıt `/tmp/little-laundry-release-020-review/progress.json`.
