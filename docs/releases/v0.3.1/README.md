# v0.3.1 — Mevcut sipariş akışını netleştirme

Taban: `main@5f814cdec31a091c78f8cf6ab2e8b749be00a198`, v0.3.0 teslimi.
Yeni dallarda upstream kullanılmaz. Bu sürüme ilk planlamada issue birleşimi yoktur.

| Sıra | Issue | Teslim | Durum |
|---|---|---|---|
| 1 | [#91](https://github.com/mervebyrk/LittleLaundry/issues/91) | Tarif süresi ile canlı makine sayacı ayrımı | İlk inceleme paketi |
| 2 | [#93](https://github.com/mervebyrk/LittleLaundry/issues/93) | Hazır yüke dönüş ve yarım yan işin korunması | Planlandı |
| 3 | [#92](https://github.com/mervebyrk/LittleLaundry/issues/92) | Atlanabilir ilk kumaş/ürün ipucu | Planlandı |
| 4 | [#87](https://github.com/mervebyrk/LittleLaundry/issues/87) | Bölüm açılışından garantili sonraki siparişe geçiş | Planlandı |

v0.3.0 ile main'e ulaşan #67, #68 ve #89 için sırasıyla PR #113, #114
ve #115'in kabul kanıtları GitHub maddeleriyle eşleştirilir. Kapsam eksiği
çıkarsa yeni değişiklik için ayrı issue dalı ve inceleme kullanılır.
[#46](https://github.com/mervebyrk/LittleLaundry/issues/46) sabit SHA'dan
Android QA paketi, [#90](https://github.com/mervebyrk/LittleLaundry/issues/90)
ise gerçek cihaz kabulüdür. #86 kullanıcı görsel incelemesi, #7 insan
ölçümü, ona bağlı #15 ve #100 prototip karşılaştırması ayrı yürür.

#108 düşük stok uyarısı tek sipariş rezerviyle başlayabilir. #69 kozmetik
kataloğu ve #101/#102/#104 tasarım yayılımı ayrıca kapsamlanır. Kapasite
zinciri #9 → #71 → #95 → #105 → #107 sırasını izler. Mağaza, sağlayıcı ve
iOS işleri için kendi başlama koşulları geçerlidir.

Issue PR'ları bu release'e ayrı ayrı açılır. Kullanıcı incelemesinden sonra
birleşen commitler burada kaydedilir. Toplu Godot regresyonu ve kayıt
kontrolünden sonra release → main tek PR ile incelenir.
