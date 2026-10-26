# Sıvı sabun — ilk 3B tasarım incelemesi

Durum: **Görsel onay bekliyor. Yalnız tek ürün modellendi; diğer modellere ve oyun entegrasyonuna geçilmedi.**

- `soap-review-v01.blend`: düzenlenebilir Blender 3.6 sahnesi. Asıl ürün `LL_Soap_Model_v01`, sunum/ışık/kameralar `LL_Soap_Studio_v01` koleksiyonundadır. İnceleme sahnesi `LL_Soap_Review_v01`.
- `soap-v01.glb`: yalnız model; sunum zemini, kamera ve ışıklar dışa aktarılmaz. 16 mesh + kök nesne, 6 malzeme, görsel texture/PNG içermez. Blender'a yeniden içe aktarma doğrulandı.
- `soap-hero.png`, `soap-front.png`, `soap-back.png`: gerçek Blender Cycles renderları; farklı kamera açıları, aynı gerçek geometri.

Model ölçüsü yaklaşık **10,7 × 5,9 × 22,1 cm**, dip pivotu z=0. Adaçayı yeşili gövde, krem pompa ve kıvrımlı etiket; yapraklar geometri, yazılar Blender kaynağında düzenlenebilir metindir. Görsel inceleme modeli henüz animasyon, LOD veya mobil performans optimizasyonu içermez; onaydan sonra ele alınır.

Mevcut Blender sahnesi silinmedi veya üzerine kaydedilmedi. İnceleme ayrı sahnede oluşturulup yeni dosyaya kopya kaydedildi. Kaynak üretim betiği `tools/build_soap_review.py`, render betiği `tools/render_soap_review.py`.
