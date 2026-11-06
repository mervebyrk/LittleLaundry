# v0.2.0 — Bölüm, sipariş ve kayıt altyapısı

Hedef: `release/v0.2.0`. Süreç: [release-workflow.md](../../development/release-workflow.md).

| Sıra | Issue | Branch | Durum |
|---|---|---|---|
| 1 | #2 Bölüm/hedef | issue/2-chapter-progression | Açık taslak PR; backend test edildi; release’e alınmadı; issue açık |
| 2 | #3 Sipariş üretimi | issue/3-order-generation | Planlandı; #2 release'e alınınca açılacak |
| 3 | #6 Kayıt/göç | issue/6-save-migration | Planlandı; #3 release'e alınınca açılacak |

## Teslim sınırı

Bu release #16 bölüm haritasını veya yeni görselleri tamamlanmış saymaz. #2'nin
backend kataloğu, #3'ün gerçek teslim/üretim bağlantısı ve #6'nın kaydı birlikte
entegre edilmeden yeni ilerleme kullanıcıya hazır ilan edilmez.

## Kontroller

- [x] #2 backend testleri ve açık taslak PR paketi (release’e alınmadı; genel issue kapanmıyor).
- [ ] #3 garantili üretim/delivery entegrasyonu ve testleri.
- [ ] #6 eski kayıt/kesinti/çift olay testleri.
- [ ] Release birleşik gameplay regresyonu.
- [ ] Yeni issue/release branch'lerinde upstream boş.
- [ ] Main'e alınma ve v0.2.0 etiketi (henüz yapılmadı).

Commit/base kimlikleri PR paketlerinde gerçek değerlerle kaydedilir. Remote push,
Taslak PR açık tutulur ve otomatik birleştirilmez. Issue branch’i release’e, release de main’e kullanıcı incelemesi/onayı olmadan alınmaz.
