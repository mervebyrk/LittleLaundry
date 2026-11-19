# #2 — İlk release bölüm kataloğunun erişilebilirlik sözleşmesi

Issue: https://github.com/mervebyrk/LittleLaundry/issues/2
PR: https://github.com/mervebyrk/LittleLaundry/pull/34
Branch: `issue/2-chapter-release-acceptance`; upstream yok.
Hedef: `release/v0.2.0`. Önceki #2 PR #21 korunur; bu paket devamıdır.
Çalışma tabanı `a6ea814`, önceki açık PR zincirinin sonu #33'tür; release'e erken merge yok.

## Değişiklik

- Altı bölümde sıra/önceki bölüm/tema ve gerekli ekipman/iş türleri açık tanımlandı.
- Her hedefte teslim olayı, teslim aşaması, ana iş türü, adet ve ayrı iş kimliğiyle
  sayım politikası açık. Yeni zorunlu yan iş veya ücretli ekipman eklenmedi.
- Katalog doğrulaması her hedefe mevcut bölümün giysi, tarif ve ürünleriyle
  ulaşılabileceğini denetler. Aynı parçanın tarif/giysi/program/kurutma koşullarını
  birlikte karşılaması gerekir; farklı parçalarla imkânsız birleşimler gizlenmez.
- Bilinmeyen içerik/filtre, boş metin/hedef, bozuk sıra, geçersiz adet, fazla kumaş
  ve ilk release'te desteklenmeyen zorunlu yan iş/ekipman hata olarak raporlanır.
- Erken yıkama olayı hedef sayılmaz ve sonradan aynı kimlikle gerçek teslimi engellemez.
- Kayıt/katalog sürümü ve mevcut hedef kimlikleri değişmedi; önceki sayaçlar korunur.

## Testler

- `test_chapter_catalog_contract.gd`:63 kontrol /0 hata; hatalı katalog örnekleri,
  ilk-release kısıtı, erken olay/son teslim/replay ve JSON uyumluluğu.
- 200 seed/2048 garantili sipariş; gerçek model bakım/teslimiyle altı bölüm;
  308 kayıt/göç kontrolü ve malzeme/ekonomi regresyonları geçti.
- `test_chapter_ui_playthrough.gd`:98 gerçek macOS InputEvent kontrolü /0 hata;
  ilk sipariş, fiş, yeni bölüm, sonraki garantili hedef, disk devamı ve eski kayıt modu.
- Genel regresyonda #17 kaynaklı iki bulgu çıktı; #17 PR #33'te ayrı düzeltildi.
  Bu ilk başarısız genel koşu başarılı diye sayılmadı.

Native otomatik oynanış manuel oyuncu testi değildir. Fiziksel telefon ve birleşmiş
release'in son kabul testi yapılmış sayılmaz. Kanıt: `docs/testing/chapter-release/`.

## Kalanlar

#3 ilk-release bütün akış kabulü, #5/#15/#19 ekonomi/ödül sınırı ve kullanıcı onayıyla
release birleşim testi ayrı kalır. #14'ün üç yeni işi ve zorunlu yan iş hedefleri
sonraki sürüme ertelendi; #2'nin geniş kapsamlı issue'su tüm bağımlılıklar bitmeden
kapatılmaz. Bu PR ilk-release katalog dilimini incelemeye sunar.

Son birleşik çalışma tabanı: 15 model grubu /0 başarısızlık;37 genel regresyon grubu da geçti. Uygulama commit: `82e571c`.
