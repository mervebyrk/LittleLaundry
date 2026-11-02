# Little Laundry: görsel ve animasyon araçları araştırması

**31 Ekim kumaş canlandırması:** Düğmelerin gerçek ön panelleri açması, mendilin cepte başlaması ve katlanıp dönen 3B gömlek için [yeni canlandırma ve araştırma notu](pilot/garment-motion-research.md).

**Kurulum ve pilot güncellemesi:** Bu belge ilk araştırma anının envanteridir. Sonradan yapılan kurulumlar, ücretsiz Poly Haven tercihi, çalışan Godot denemesi ve kalan bağımlılıklar için [güncel kurulum/pilot kılavuzuna](pilot/README.md) bakın.

İnceleme tarihi: 30 Ekim 2026. Bu çalışma kurulum veya üretim yapmadan, proje dosyaları, bağlı araçların durum sorguları ve resmi kaynaklarla hazırlandı. Bilgisayardaki tüm uygulamaların envanteri değildir.

## Projeye göre sonuç

Önerilen üretim hattı: **onaylı konsept → katmanlı resim / Blender varlığı → Godot içinde etkileşimli animasyon → gerçek oyun görüntüsüyle karşılaştırma**.

Hedef sıcak, yaşayan, dokunsal bir 2.5D atölye. Bu yön `design-system.md`, `design-roadmap.md` ve `asset-prompt-guide.md` içinde tanımlı. Onaylı `concepts/cozy-atelier-reference-v01.png` ile mevcut `previews/design-sort.png` incelendi. İkincisi kayıtlı bir önizlemedir; çalışan oyunun güncel görüntüsü olduğu varsayılmadı. Görsel kaliteyi artıracak temel iş, kumaş ve malzeme zenginliğini oyun nesnelerine taşımak ve hareket edecek parçaları ayrı tutmak.

Proje Godot 4.6, Compatibility renderer, 390×844 başlangıç tuvali kullanıyor. Proje kökünde `addons` klasörü ve `project.godot` içinde etkin editör eklentisi kaydı bulunmadı. Codex bağlantıları ile Godot eklentileri farklı katmanlardır.

IDE bağlamında adı geçen `docs/render-v10/index.html`, `docs/design-v08-cozy-motion/index.html`, `docs/design-v08-cozy-motion-rd.md` ve `tools/capture_cozy_motion.gd` diskte bulunamadı. İlk iki dosyanın klasörleri boş. Bu dosyaların içeriği değerlendirmeye dahil edilmedi.

## Mevcut araçları nasıl kullanabiliriz?

| Araç / altyapı | Doğrulanan durum | Bu oyundaki kullanım |
| --- | --- | --- |
| Blender MCP | Canlı bağlantı çalışıyor; Blender 3.6.23, eklenti 1.8; sunucu eklentiyi güncel bildiriyor | Sabun, şişe, sepet ve makineyi tutarlı kamera/ışıkla modellemek; kapak açma ve ürün eğme hareketlerini hazırlamak; alfa PNG veya kare dizisi render etmek |
| Blender sahnesi | `LL_Soap_Review_v01` açık; sabun kökü ve inceleme kameraları var; sahne kaydedilmemiş | Yeni sahne kurmadan önce mevcut sabunu üretim hattının ilk örneği olarak değerlendirmek; kaydetmeden sahne değiştirmemek |
| Blender varlık/üretim sağlayıcıları | Poly Haven, Sketchfab, Poly Pizza ve Tripo/Hunyuan3D/Hyper3D/Meshy kapalı | Temel modelleme, materyal ve animasyon için gerekmezler. Ayrı hizmet açılması ve olası kredi ihtiyacı nedeniyle mevcut imkan diye sunulmamalılar |
| Yerleşik görsel üretimi | Oturumda araç mevcut; bu araştırmada üretim yapılmadı | Boyanmış kumaş kesitleri, oda katmanları, organik leke ve kâğıt dokusu. Referans, kamera, ışık ve alfa kuralları `asset-prompt-guide.md` üzerinden sabitlenmeli |
| Godot hareket kodu | `care_motion.gd`, `care_motion_view.gd`, `fold_cloth.gd` mevcut | Sürükleme, ayırma, katlama, uygulama ve leke solmasını oyun durumuna bağlamak. Yeni sanat bu altyapıya takılmalı |
| Godot ortam kodu | `home_room.gd` ayrı oda, bitki, makine ve masa görsellerini çiziyor | Tüm resmi esnetmek yerine yaprak, tambur ve ışığı ayrı hareket ettirmek. Mevcut kod bitkinin bütününü döndürüyor; sonraki kalite artışı saksıyı sabit tutup yaprakları ayırmak olabilir |
| Hareket sözleşmesi | `assets/art/home/home_scene.motion.json` mevcut | Yeni varlıkların pivot, anchor, ölçek ve döngülerini kaydetmek. Kodda ayrıca sabitler var; JSON'un otomatik uygulandığı varsayılmamalı, değerlerin eşleşmesi kontrol edilmeli |
| Görsel kontrol | `tools/capture_ui.gd`, `tools/capture_motion.gd`, `tools/make_motion_gif.swift` mevcut | Gerçek oyundan önce/sonra görüntüsü; home, rub, sort ve fold hareketlerini kare kare karşılaştırma. Hareket yakalama görüntü verebilen renderer istiyor |
| Playwright | Oturumda araç mevcut | HTML taslaklarını farklı boyutlarda kontrol etmek. Native Godot doğrulamasında mevcut Godot yakalama araçları kullanılmalı |
| HeyGen | Oturumda video araçları mevcut; üretim/hesap kotası denenmedi | Tanıtım, anlatım ve hareket fikri videosu. Çıktıyı doğrudan kontrollü oyun animasyonu veya rig olarak kabul etmemek |

## Ek araçlar: öncelik ve gerekçe

### 1. Figma — tasarım onay süreci için en yararlı ek bağlantı

Katalog sorgusu Figma'yı **kurulu değil, eklenebilir** olarak döndürdü. Öneri iletildi; kurulmadı ve bağlanmadı. Kullanmak için kullanıcının eklentiyi ekleyip hesabını bağlaması gerekir.

Bu projede rolü: telefon/tablet kompozisyonlarını yan yana görmek, onaylı referansla gerçek ekranı karşılaştırmak, renk/boşluk/bileşen kararlarını düzenlenebilir tasarımlarda tutmak. Godot sahnesine doğrudan ve kayıpsız dönüşüm garantisi yok; gerçek Control düzenleri projede uygulanmalı. Hesap planına bağlı özellik ve ücretler ayrıca kontrol edilmeli.

### 2. Material Maker — kumaş ve yüzey çeşitliliği için

Godot tabanlı bağımsız bir doku üretim uygulaması; oyuna takılması gereken bir runtime eklentisi değildir. Pamuk, keten, ahşap ve kâğıt için tekrarlanabilir doku aileleri hazırlamakta kullanılabilir. Çıktıyı PNG olarak alıp boyanmış varlığa kontrollü karıştırmak hedef stile daha uygun olur; ham PBR görünümü doğrudan sanat yönü sayılmamalı.

Kaynak kod MIT lisanslı. İndirilen topluluk materyallerinin lisansları ayrıca değerlendirilir. Bu bilgisayarda kurulu olup olmadığı doğrulanmadı. [Resmi depo](https://github.com/RodZill4/material-maker)

### 3. Aseprite Wizard — yalnız kare animasyonu üretimi artarsa

Aseprite dosyalarını SpriteFrames, AnimatedSprite ve AnimationPlayer akışına aktarır; etiket ve kare sürelerini taşıyabilir. Köpük patlaması, damla veya kısa çizilmiş efektler düzenli olarak Aseprite'ta hazırlanacaksa faydalıdır. Projenin resimsel stili için Aseprite zorunlu değil; Blender PNG kareleri için de bu eklenti şart değil.

Godot 4 dalı mevcut; eklenti MIT lisanslı. Aseprite uygulaması ayrı edinilir. Godot 4.6 ve hedef export platformları bu projede test edilmedi. [Resmi depo](https://github.com/viniciusgerevini/godot-aseprite-wizard)

### 4. Spine — karmaşık maskot/karakter animasyonu gerekirse

İleride kedinin bakış, kulak, kuyruk ve gövdesi birlikte zengin animasyon alacaksa değerlendirilir. Bugünkü yaprak salınımı ve basit nesne hareketleri için ek üretim sistemi gerektirmiyor. Resmi Godot runtime'ı bulunuyor; GDExtension ve özel motor modülü seçenekleri farklı entegrasyon maliyetleri taşır. Spine lisansı ve runtime koşulları var; belirli Godot sürümü ve mobil export paketi uygulama öncesi doğrulanmalı. [Resmi Godot entegrasyonu](https://esotericsoftware.com/spine-godot), [runtime lisans bilgisi](https://esotericsoftware.com/spine-runtimes)

### 5. Phantom Camera ve Shaker — koşullu, düşük öncelik

Phantom Camera, atölyede kamera gezintileri veya nesneye yakınlaşma başlarsa yararlı olabilir. Mevcut Control ağırlıklı sabit ekran düzeninde ilk ihtiyaç değil. MIT lisanslı; Godot 4 için geliştirilmiş, sürüme göre motor gereksinimi değişiyor. [Resmi depo](https://github.com/ramokz/phantom-camera)

Shaker nesne/kamera sarsıntısı için Godot 4.2+ ve MIT olarak belgeleniyor. Ancak mevcut kodda reddetme hareketi zaten var; sakin atölye dili için tüm ekranı sarsmak yerine nesnenin küçük tepkisi yeterli olabilir. [Resmi depo](https://github.com/Eneskp3441/Shaker)

## Yeni eklenti olmadan değerlendirilmesi gereken Godot özellikleri

- **AnimationPlayer + Tween:** kapak, ürün eğme, düğme basma ve yerleşme hareketleri. Mevcut Tween yaklaşımını koruyup uzun, sanatçı tarafından düzenlenen sekansları AnimationPlayer'a taşımak mümkün.
- **Skeleton2D / Bone2D:** yaprak kümeleri veya basit kedi parçaları için ayrı parçalardan iskeletli hareket. Gerçekçi kumaş katlanması için tek başına yeterli değildir; katman, maske ve mevcut katlama geometrisiyle değerlendirilir. [Godot 4.6 belgesi](https://docs.godotengine.org/en/4.6/classes/class_skeleton2d.html)
- **CPUParticles2D:** az sayıda damla, köpük ve ışık tozu için ilk prototip. Compatibility renderer ve hedef mobil cihazda ölçüm gerekir; GPU seçeneğiyle performans karşılaştırılmadan genel üstünlük varsayılmaz. [Godot 4.6 belgesi](https://docs.godotengine.org/en/4.6/classes/class_cpuparticles2d.html)
- **CanvasItem shader / maske:** yalnız sürtülen bölgede leke azalması, ıslaklık/parlaklık. Önce tek kıyafette küçük prototip; hazır shader'ın lisansı ve kullanılan renderer desteği ayrıca kontrol edilmeli.

## Önerilen ilk uygulama denemesi

1. Mevcut sabun sahnesini temel al: hedef palette mat malzeme, sol üstten sıcak ışık, sabit kamera. Dinlenme, eğilme ve geri yerleşme hareketi hazırla; gerçek alfa ve sabit tuval/pivotla dışa aktar. Öncelikli yol önceden render edilmiş 2D varlık. Gerçek zamanlı 3D gerekiyorsa glTF/GLB seçeneğini ayrıca değerlendir; Blender materyallerinin tamamının aynen taşınacağını varsayma. [Godot 4.6 format belgesi](https://docs.godotengine.org/en/4.6/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html)
2. Tek bir pamuk gömlek için onaylı stile uygun temiz ana görsel üret; lekeyi ayrı tut. Önce bütün kıyafet setini üretmek yerine bir örneği küçük telefon boyutunda onayla.
3. Sabun uygulaması, sürtme ve leke azalmasını mevcut oyun durumu üzerinden bağla. Video oynatmak yerine oyuncunun hareketine tepki veren nesne kullan.
4. Ana ekranda saksı sabitken yaprakları, gövde sabitken tamburu hareket ettir. Ortamda aynı anda en fazla iki dikkat çekici hareket kuralını koru.
5. Gerçek oyunu küçük telefon, varsayılan telefon ve yatay tablette yakala. Kaynakları cihazda ölç; ilk hedef tutarlı görünüm, temiz alfa, doğru hizalama ve okunabilir etkileşim olsun. Azaltılmış hareket durumunu da kontrol et.

Bu pilot başarılıysa aynı kamera, malzeme, pivot ve hareket sözleşmesi diğer ürünlere genişletilir. İlk yatırım önceliği mevcut Blender + görsel üretimi + Godot hattını sağlamlaştırmak; ek bağlantı önceliği Figma; sonraki ihtiyaç doku çeşitliliğiyse Material Maker'dır.

## İncelemenin sınırları

Eklenti veya uygulama kurulmadı; ücretli üretim başlatılmadı; Blender sahnesi ve oyun kodu değiştirilmedi. Önerilen Godot eklentileri bu projede çalıştırılmadı; belgelenmiş yetenekler uygunluk önerisidir, test sonucu değildir. Yerel dosyaları yönlendirilmiş modele gönderecek araştırma çağrısı otomatik onay denetimince veri paylaşımı yetkisi gerekçesiyle reddedildi; araştırma mevcut oturumda yerel okuma ve herkese açık kaynaklarla tamamlandı.
