# Sıvı sabun — form revizyonu v02

**Durum: Kullanıcı tarafından görsel olarak onaylandı. Oyun entegrasyonu kapsam dışıdır.**

- `soap-review-v02.blend`: ayrı ve düzenlenebilir Blender 3.6 inceleme dosyası. İnceleme sahnesi `LL_Soap_Review_v02`, ürün koleksiyonu `LL_Soap_Model_v02`.
- `soap-hero.png`, `soap-front.png`, `soap-back.png`: aynı gerçek 3B modelin Blender Cycles kamera renderları.
- `review-notes.md`: referanslar ve tasarım kararları.

Gövde önceki uzun silindir yerine geniş, düz tabanlı ve yumuşak omuzlu bir profil üzerinden modellendi. Kalın cam kabuk, iç dolgu, kısa boyun, katmanlı krem pompa, kıvrımlı ağızlık ve yüzeye sarılmış etiket ayrı geometrilerdir. Etiket yazıları yüzeye uydurulmuş mesh, yapraklar kabartma geometridir; model bir görsel düzlem değildir.

v01 dosyaları korunmuştur. v02 bağımsız arka plan Blender oturumunda üretilmiştir; kullanıcının açık Blender belgesi değiştirilmemiştir. Kaynak betikler `tools/build_soap_review_v02.py` ve `tools/render_soap_review_v02.py`.

Bu bir form/malzeme inceleme modelidir; animasyon ve mobil oyun optimizasyonu henüz yapılmamıştır.
