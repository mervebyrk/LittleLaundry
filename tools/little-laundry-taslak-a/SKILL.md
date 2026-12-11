---
name: little-laundry-taslak-a
description: Little Laundry için onaylı Taslak A dilinde ekran, oyun varlığı veya animasyon üretir ve aynı oyun kaydı üzerinde önceki ve güncel Godot görüntülerini karşılaştırarak projeye uygular. Little Laundry görsel üretimi, stil uyumu veya oyun içi görsel incelemesi istendiğinde kullan.
---

# Little Laundry Taslak A

LittleLaundry deposunun kökünü doğrula. [Onaylı Taslak A referansını](docs/art-direction/v0.3.1/taslak-a/reference.png) gerçek görsel olarak aç ve [üretim sözlüğünü](docs/art-direction/v0.3.1/taslak-a/style-dictionary.md) oku. Bu yollar depo köküne göredir. Sözlük henüz çalışma dalına alınmadıysa #67 dalındaki veya PR’ındaki sürüme bak. Kurulu skill paketinde `references/reference.png` bulunuyorsa bu aynı onaylı görseldir. Onaylı görsel erişilemiyorsa son doğrulanmış oyun karesini kullan ve bu sınırı kaydet. Dosya adına, önceki taslak etiketine ya da hatırlanan bir tarife dayanarak stil seçme.

## Referanstan gerçek ekrana

1. Dokunulacak sahneyi ve normal girişini bul. Aynı sürüm, kayıt veya fixture, sipariş adımı, çözünürlük, dil ve hareket tercihiyle mevcut Godot ekranını kaydet. Onaylı kompozisyonu ve mevcut oyunu ayrı kaynaklar olarak sakla. Sorunu sahnede ölçülebilir hâle getir. Giysi ölçeği, boşluk, siluet, renk rolü, okunabilir metin ve temas noktası gibi değişkenleri seç.
2. Sıcak ahşap iş yüzeyi, ince dokulu krem kâğıt, erik kontur, adaçayı ana eylem ve lavanta seçimi için mevcut üretim bileşenlerini aç. Oyun nesnesi ve tek ana eylem önceliklidir. Şart, fiyat, miktar, durum ve serbest tarif gibi oyuncunun kararına gereken bilgiyi gerçek Godot kontrollerinde tut. Mevcut çeviri anahtarlarını, 48 mantıksal piksel dokunma hedeflerini, klavye odağını ve dar ekrandaki görünürlüğü doğrula.
3. Yeni raster gerekiyorsa `imagegen` ile onaylı görseli ve en yakın mevcut varlığı kaynak ver. İstenen kamera, ölçek, renk ailesi, yüzey dokusu, kontur, ışık ve kullanım amacını belirt. Arka plan, temiz giysi, leke, el ve gereç ayrı varlıklardır. Hareket edecek nesnede saydamlık, temiz kenar ve uygun pivot iste. Yalnız statik konsept gerekiyorsa tam ekran üret. Nihai oynanabilir arayüzü ortak Godot bileşenleriyle kur.
4. Varlıklar için `assets/art/paper_laundry/` ve `scripts/paper_laundry_art.gd`, renk ve süreler için `scripts/design_tokens.gd` ile mevcut ekran ve iş yüzeylerini incele. Araç ve leke aynı yerleşim kaynağından beslenir. Leke, görünür giysi yüzeyine göre yerleştirilir. Farklı kadrajda oran, alfa sınırı ve katlama yönü kontrol edilir. Bileşen yeniden kullanımı mevcut stok, ödeme, kayıt ve ilerleme kurallarıyla uyumlu kalır.
5. Hareketi hazırlık, temas ve sonuç anlarına ayır. Şişe tepsiden kalkar ve ürün ağızdan çıkar. Fırçanın kılları lekeye değer. Ütü tabanı kumaşa basar, geçtiği alan düz kalır. Katlanan giysinin inen katı sonraki hareketin başlangıcı olur. Tarif, canlı sipariş ve ek iş gerektiğinde aynı hareket çizimini paylaşır. Model adımı bir kez işler. Görsel bitişi girdi, harcama veya ödeme kaynağına dönüşmez. Azaltılmış harekette aynı sonuç okunur.
6. Önceki ve güncel kareleri aynı fixture ve kadrajda yan yana aç. Hareketli işlerde eşdeğer hazırlık, temas ve sonuç kareleri veya kısa bir klip al. Referansla gerçek Godot karesini ayrıca karşılaştır. Örtülme, kırpılan metin, gerçekleşmeyen temas veya yanlış ölçek görürsen yerleşimi düzelt ve aynı kareyi yeniden çek. Görsel iddianı gerçekten incelenen kareye dayandır.

## Doğrulama ve teslim

- Godot `tools/capture_ui.gd` ile sabit kadraj, mevcut `tools/test_focused_work_ui.gd -- --compact` ile gerçek ürün, yardım ve doz girdisi alınabilir. Leke konumunda `tools/test_stain_placement.gd`, hazırlıktan teslime kapsamda `tools/test_care_workspace_ui.gd -- --compact` ve ilgili iş regresyonlarını seç. Başlatıcı için README’yi ve yerel Godot kurulumunu kullan.
- Kod geometriyi ve modeli doğrulayabilir. Görsel eşleşmeyi kontrol etmek için ekranları görüntüle. Fixture ile üretilen kareyi, gerçek girdilerle tamamlanmış akışı ve fiziksel cihaz veya insan denemesini ayrı bildir. Sonuçları kapsam, ölçü, dil ve gerçek hata sayısıyla ver.
- Üretilen varlığın onaylı kaynağını ve amacını, kullanılan oyun dosyalarını ve karşılaştırma konumunu ilgili PR paketine yaz. Çalışma karelerine ve ara denemelere geçici bir konum seç. Oyun dosyalarını ve yeniden gereken referansları sürümle. Repo `AGENTS.md` ve mevcut yetkilendirme, dal ve yayımlama adımlarını belirler.
