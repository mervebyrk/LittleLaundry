# Sakin Atölye konsept örnekleri

Bu görseller [tasarım yol haritasının](../design-roadmap.md) ve [prompt standardının](../asset-prompt-guide.md) olası sonucunu göstermek için üretilmiş yön örnekleridir. Uygulama ekranı veya nihai oyun asseti değildir; arayüz Godot içinde gerçek kontrollerle kurulacaktır.

## Onaylanan ana sanat referansı

![Onaylanan sıcak çamaşırhane referansı](cozy-atelier-reference-v01.png)

Bu ilk üretim kullanıcı tarafından ana yön ve doğrudan arayüz hedefi olarak seçildi. Sıcak pencere ışığı, yarı gerçekçi ve dokunsal malzemeler, yaşayan bitkiler, havlular, hasır ve ahşap, büyük krem makine ve kâğıt yüzeyli arayüz çalışan ana ekrana taşındı. Üretim sürümü tek bitmap değildir: telefon/yatay oda zeminleri, makine, masa, bitki ve kâğıt UI yüzeyleri ayrı katmanlardır. Görseldeki su ekonomisi sonraki ürün kararı olarak not edilmiştir; henüz canlı ekonomiye eklenmemiştir.

## Yapısal ana ekran çalışması

![Sakin Atölye ana ekran konsepti](calm-workshop-home-v01.png)

**Taşınacak yön:** sade lavanta oda, sıcak ahşap, tek yeşil ana eylem, üç belirgin ikincil alan ve güçlü ilk-bakış hiyerarşisi.

**Uygulamada değişecek:** marka başlığı küçülecek; can, altın ve ayarlar üst bara geri gelecek; oda sahnesi daha fazla negatif alan kazanacak; üretim görselindeki metinler kullanılmayacak.

## Leke çıkarma ekranı

![Leke çıkarma ekran konsepti](stain-care-v01.png)

**Taşınacak yön:** kıyafet ana odak, adımlar doğrudan sahnenin altında, seçenekler tek görev panelinde ve ana eylem en altta.

**Uygulamada değişecek:** gömlek mevcut SVG/oyun katmanından gelecek; ürün kartları gerçek stok ve seçim durumlarını kullanacak; dekor daha düz ve düşük kontrastlı olacak.

## Responsive karşılaştırma

![Telefon ve tablet responsive karşılaştırması](responsive-comparison-v01.png)

Bu örnek responsive kararın özünü gösterir:

- Telefonda sahne ve görev paneli dikey sıralanır.
- Dikey tablette aynı hiyerarşi daha geniş nefes alan tek sütunda korunur.
- Yatay tablette sahne solda, karar paneli sağda yer alır.
- Kontroller büyümek yerine kullanılabilir alanı dengeli paylaşır.

## Değerlendirme

Onaylanan ilk üretim sanat ve atmosfer referansıdır. Diğer üç görsel bilgi hiyerarşisi ve responsive yerleşim çalışmaları olarak korunur. Nihai ekranlar bunları tek bitmap olarak kopyalamak yerine [tasarım sistemi](../design-system.md) bileşenleri ve animasyona ayrılmış katmanlarla uygulanacaktır.

Kullanılan tam promptlar [prompts.md](prompts.md) dosyasındadır.
