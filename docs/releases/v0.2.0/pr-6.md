# PR paketi — #6 kayıt ve göç

Issue: https://github.com/mervebyrk/LittleLaundry/issues/6
Branch: `issue/6-save-migration` → `release/v0.2.0`; upstream yok.
Taban: #22 / `issue/3-order-generation` / `8370f23`.
İnceleme sırası #21 → #22 → bu paket; otomatik release/main merge yok.

Bozuk dosya veya yarım yazım son sağlam kaydı ezmez. v9 snapshot SHA-256 ile denetlenir,
yedek ve atomik rename kullanılır. Gelecek şema/katalog reddedilip dosya korunur.
Ödeme/teslim/hedef tek snapshot; kimlik geçmişi tekrar ödülü engeller. Aktif işin
UUID'si, bakım adımları, yan işin tarif ID'si ve makine bitiş/kira anları korunur.

v7 hakları yeni hedeflerden ayrı taşınır. Eski oyuncu serbest iş veya yeni hedefleri
seçebilir; yeni oyuncu bu istisnayı kullanamaz. Eksik geçmiş başarı veya altın iadesi
uydurulmaz. Bilinmeyen pasif içerikler arşivlenir. Açık sıfırlama yeni alanları ve
yedeği de sıfırlar. Uyarılar ve eski erişim istisnası gerçek UI'da görünür.

Doğrulama (2026-11-07):
- Kayıt/göç: 308 kontrol geçti.
- Görünür Godot penceresinde otomatik oynama: 75 kontrol geçti; yıkamada ve ödeme
  sonrasında diskten yeniden açma, eski oyuncu tercihleri ve kayıt uyarısı dahil.
- Mevcut regresyon: 37 grup geçti.
- Üretici: 200 seed / 2048 sipariş geçti.

Gerçek mağaza/ödeme adaptörleri #13, gelecekteki dört yan iş #14 kapsamındadır.
Bu paket mevcut oyun sistemlerinin kayıt sözleşmesini tamamlar. Ayrıntı:
`docs/development/save-migration.md`.
