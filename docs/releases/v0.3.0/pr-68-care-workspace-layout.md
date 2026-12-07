# #68 — Bakım masası ve dar ekran çalışma düzeni

Issue: https://github.com/mervebyrk/LittleLaundry/issues/68
Branch: `issue/68-care-workspace-layout` (upstream yok).
Hedef: `release/v0.3.0`.
Başlangıç: `59b7f06b1efeea52eb5c15ce12c2df275ec68646`.
Uygulama commiti: `6f30176` — bakım düzeni + InputEvent/capture testleri.
Ek kanıt commiti: `docs: record care workspace validation and comparisons (#68)`.
Bağımlılık: açık #67 / PR #113; bu branch onun commitinden açıldı. Önce
#113 incelenip kullanıcı tarafından alınmalı; ardından bu PR'ın release tabanı
güncellenmeli. Hiçbir PR otomatik birleştirilmedi.

## Değişen davranış

Bakımda bölüm ilerlemesi ayrı tam satır yerine durum çubuğunda kısa gösterilir;
tam bölüm/hedef açıklaması erişilebilir adda korunur. Bakım masasındaki giysi
istasyon yüksekliğinin %72'si yerine %88'ini kullanır. Dar ekranda bakım eylemi
154px alan kullanırken ürün seçimi 112px alanı korur; böylece ürün kartları,
giysi, hedef ve ana eylem ilk görünümde birlikte kalır. Bu oranlar test edilen
prototip seçimidir, kullanıcı araştırmasıyla doğrulanmış optimum değildir.

Giysinin altında tek ahşap masa yüzeyi çizilir. Makine bakım masasına eklenmez;
atölye, bakım ve yıkama sahnelerinin mevcut ayrımı korunur. Kumaşı tanıma →
leke bakımı → hazırlık/ayırma → makine → kurutma/katlama → teslim sırası değişmez.
Tarif, stok/doz, altın, can, kalite, üretim süresi ve kayıt şeması değişmez.

Seçilen görsel referans `docs/art-direction/v0.3.0/approved-style/user-selected-reference.png`.
Bu paket düzen altyapısıdır. Referanstaki giysi çizimi, kâğıt dokusu, atölye
çizimleri ve ortak bileşenlerin görsel pilotu #89'dadır; bu teslim o pilotun
bitmiş hali olarak sunulmaz. #91/#92/#93 ve insan karşılaştırması #100 ayrı kalır.

## Doğrulama

- Native Godot 4.6.3, OpenGL3 / gl_compatibility; gerçek InputEvent otomasyonu.
- `test_care_workspace_ui.gd`: 121 kontrol / 0 hata; ilk iki sipariş gerçek
  girdilerle teslim edildi. İlk aktif bakım disk kaydından yeni sahneye yüklendi.
  Test yalnız animasyon ve makine süresini hızlandırır; içerik/hedef/ödül atlamaz.
- Son dar ekran TR/EN: 98 kontrol / 0 hata. Son büyük yazı: 1976 kontrol /
  0 hata / 64 görünüm. Genel native regresyon: 37 grup PASS.
- Önce/sonra ekranları ve gerçek loglar:
  [kanıt dizini](evidence/issue-68/README.md).
- İlk genişletilmiş giysi denemesi dar ekranda ürün adımlarını taşırdı; başarısız
  koşu başarı sayılmadı. Son değişiklik yalnız bakım eyleminde ek yükseklik kullanır.

Testler manuel oyun veya fiziksel telefon kabulü değildir. macOS pencere sınırı
nedeniyle 390×760 talebinin gerçek raster çıktısı 390×755'tir. Diğer ölçülerde de
sanal yerleşim boyutu ve gerçek raster boyutu ayrı kaydedilir.

## Release durumu

#68 incelemeye hazırlanmıştır; #67 entegrasyonu ve kullanıcı incelemesi beklenir.
Issue kapatılmadı ve tamamlandı diye atanmadı. v0.3.0'a entegre edilmiş sayılmaz.
