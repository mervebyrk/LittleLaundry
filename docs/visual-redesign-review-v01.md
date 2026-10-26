# Little Laundry — Görsel tasarım yeniden başlatma / inceleme paketi

**Durum: A-1 yönü ve gösterilen v02 ana ekran görseli kullanıcı tarafından onaylandı; Godot entegrasyonu tamamlandı.**

## Onay kaydı ve uygulama

Kullanıcı önce sıcak atölye yönünü, ardından sohbet içinde gösterilen `home-main-mockup-v02.png` görselini onayladı. Bu onay kapsamında yalnızca ana ekran düzeni `scripts/main.gd` içinde güncellendi.

- Dikey ekranda başlık aşağı alındı, büyütüldü; can / altın / ayarlar göstergelerine daha yüksek dokunma alanı ayrıldı.
- Başlat kartı, onaylanan görseldeki gibi başlık ve geniş yeşil düğme şeklinde dikey kuruldu. Devam edilen siparişlerde durum metni korunur.
- Oda nesnelerinin ölçeği ana ekran yerleşim alanı üzerinden ayarlandı. Mevcut katmanlar, hareket tercihi ve ilerlemeye bağlı navigasyon kilitleri kullanılır.
- Küçük telefonlarda kompakt başlık ve 52 piksel eylem düğmesi, yatay ekranda yan yana oda / görev düzeni korunur. Metinler gerçek Godot kontrolleridir.

### Gerçek Godot görüntüleri

- [390×844 telefon](previews/home-integrated-phone.png)
- [320×568 telefon, İngilizce](previews/home-integrated-small.png)
- [844×390 yatay telefon](previews/home-integrated-landscape.png)
- [768×1024 tablet](previews/home-integrated-tablet.png)

Görüntüler `tools/capture_ui.gd` ile gerçek Godot renderer'ından alınıp incelendi. Mevcut test paketi: **PASS, 37 kontrol**. Paket; ana ekran başlat / devam et davranışını, kilitli ve açılmış navigasyonu, Türkçe / İngilizce metinleri ve 10 ekran boyutunda yerleşimi kapsar. `git diff --check` temizdir.

### Nesne hizası düzeltmesi

- **Kök neden:** Nesnelere slot yüksekliğine göre farklı dikey paylar ekleniyordu. Ayrıca arka plandaki süpürgelik perspektifle eğimli olmasına rağmen yatay bir zemin çizgisi kullanılıyordu. Masanın kaynak resmi ortadan kırpılıyor, genişliğe göre kırpım değişiyordu; bu da eksik ayak ve görünür kesik kenar oluşturuyordu.
- **Düzeltme:** `RoomBackdrop.home_floor_at()` kaynak görselin süpürgelik alt kenarını nesnenin yatay konumunda ölçer ve arka planla aynı cover dönüşümünü uygular. `HomeRoom.prop_floor_y()` bu temas noktasını yerel koordinata çevirir. Bitki, masa, makine, gölgeler ve minder böylece oda perspektifine göre zemine oturur; görev kartının boyutu zemini değiştirmez. Masa tam çizilip makinenin arkasında doğal olarak örtülür, kaynak resmin ortası kesilmez. Kısa yatay ana ekranda alt güvenli alan korunarak dış boşluk azaltıldı; saksı navigasyon arkasında kalmaz.
- **Koruma:** Onaylı görseller, yıkama tamburu, bitki salınımı, azaltılmış hareket ve ilerleme kilitleri korunur. Yeni asset veya sanat yönü eklenmedi.
- **Doğrulama:** Beş ekran boyutunda gerçek Godot görüntüleri ve minderli devam ekranı incelendi. Regresyon kontrolü temas noktalarının başlık/navigasyon arasında kaldığını Türkçe/İngilizce ve 10 boyutlu matris içinde kontrol eder. Son oyun/arayüz paketi: **PASS, 37 kontrol**; `git diff --check` temiz.
- **Tasarım kararı:** Mevcut tasarımla düzeltilebildiği için yeniden tasarım gerekmiyor.

Güncel gerçek Godot görüntüleri: [telefon](previews/home-aligned-phone.png), [küçük telefon](previews/home-aligned-small.png), [yatay telefon](previews/home-aligned-landscape.png), [tablet](previews/home-aligned-tablet.png), [geniş ekran](previews/home-aligned-wide.png), [minderli devam ekranı](previews/home-aligned-equipped.png). Önceki `home-integrated-*` dosyaları karşılaştırma için korunmuştur.

HTML taslak: [Ana ekran mockup v02](previews/home-main-mockup-v02.html). Entegrasyonda esas alınan onaylı görsel PNG'dir; HTML ile görsel arasındaki yerleşim farklarında PNG izlenmiştir.

## İnceleme özeti

- Godot 4.6 projesi; ana sahne `scenes/Main.tscn`, ekran kabuğu ağırlıklı olarak `scripts/main.gd` içinde kodla kuruluyor.
- Mevcut üretim dili iki katmanlı: yeni ev/oda bitmap paketi (`assets/art/home`, `assets/art/ui`) ve oynanış için tutarlı SVG seti (`assets/reference`). Eski bitmap seti `assets/generated` altında arşiv niteliğinde.
- 390×844 varsayılan tuval ve `canvas_items` stretch kullanılıyor; mevcut dokümanlar 320×568–1366×1024 matrisini hedefliyor.
- Nunito, semantik renk tokenları, kâğıt paneller, tek odak nesnesi ve tek yeşil ana eylem zaten tanımlı. Bu yüzden öneri, kuralları değiştiren yeni bir sanat yönü değil; mevcut dili tek bir görsel sistem altında sıkılaştıran bir yeniden başlangıçtır.
- Repo içinde ayrıca indirilen bir plugin/add-on dosyası bulunamadı. Bu aşamada Blender veya Imagegen ile yeni asset ya da bitmap mockup üretilmedi.

## Önerilen yön: “Yaşayan Sakin Atölye — katmanlı kabuk”

### A. Ana ekran (ilk sprint, önerilen)

1. `atelier_room_portrait_v01.png` / `atelier_room_base_v01.png` yalnızca sakin arka oda olarak kalır.
2. Washer, masa, bitki ve opsiyonel kedi minderi ayrı katmanlar olarak mevcut `home_scene.motion.json` sözleşmesiyle yerleştirilir.
3. Başlık ve devam/başla kartı `title_paper_botanical_v02.png` ve `resume_paper_botanical_v02.png` üzerinde gerçek Godot kontrolleri olarak durur; metin bitmap’e gömülmez.
4. Alt navigasyon üç eşit hedefte kalır: Leke Kitabı, Dolap, Oda. Her hedef 48×48 mantıksal dokunma alanı ve kısa kilit açıklaması taşır.
5. Dekor en fazla iki yavaş ortam hareketi kullanır (bitki + makine); ana eylem görünürlüğü korunur.

**Görsel karar:** Oda “oynanacak sahne” değil, giriş atmosferi. Kıyafet ve bakım araçları ana ekranda gösterilmez.

### B. Oyun kabuğu (A onayından sonra)

- Üst bar: geri / kısa başlık / can / altın; içerik üstüne binmeyen tek satır.
- Sahne: tek kıyafet, makine veya sepet; SVG referans seti ana kaynak.
- Alt görev dock’u: görev başlığı, tek cümle yönerge, o adımın kararları ve tek ana eylem.
- Dikeyde sahne üstte–dock altta; yatayda sahne solda–dock sağda. `MarginContainer`, `HBoxContainer`/`VBoxContainer` ve anchor tabanlı yerleşim kullanılacak; sabit ekran koordinatlarına dayalı yeniden çizim yapılmayacak.

### C. Sanat üretim politikası

- Yeni bitmap yalnız atmosfer, kumaş dokusu veya organik efekt için; UI butonu, yazı, sayaç ve öğretici metin bitmap olarak üretilmeyecek.
- Önce mevcut SVG ve katmanlı PNG’lerle gri kutu + kabuk doğrulanacak; ardından eksik asset için tek tek prompt ve küçük inceleme seti sunulacak.
- Blender ancak kullanıcı 3B referans/asset ister ve bağlantı onaylanırsa kullanılacak; bu 2D Godot oyunu için ilk sprintte gerekli değil.

## Uygulama sırası (onaydan sonra)

1. Ana ekran kabuğu ve safe-area yerleşimi.
2. 320×568, 390×844, 768×1024, 844×390 ve 1366×768 görsel karşılaştırma kayıtları.
3. Üst bar + görev dock’u ortak bileşenleri.
4. Sekiz istasyonun aynı kabuğa taşınması.
5. Gerekirse onaylı asset üretimi ve hareket cilası.

Her adımın kapısı: Türkçe/İngilizce taşma kontrolü, 48×48 hedef, tek ana eylem, odak nesnesi kontrastı ve azaltılmış hareket davranışı.

## İlk öneride sunulan kararlar (A-1 onaylandı)

### Görsel yön seçimi

- **A — Önerilen:** mevcut sıcak atölye bitmapleri + SVG oynanış nesneleri + sade kâğıt UI; en düşük risk, en hızlı tutarlılık.
- **B — Daha resimli:** oynanış nesnelerinde de bitmap/gouache katmanları; daha zengin görünür, fakat ölçekleme, alfa temizliği ve mobil kontrast riski artar.

### İlk uygulama kapsamı

- **1 — Önerilen:** yalnız ana ekran kabuğu ve 5 hedef cihazta preview.
- **2:** ana ekran + oyun kabuğu birlikte.

## Sonraki tasarım onayı

Bu ana ekranın uygulaması onay kapsamındadır ve tamamlanmıştır. Diğer oyun ekranlarının yeni görsel tasarımları veya yeni üretilecek assetler ayrıca kullanıcıya gösterilip onay alınmadan uygulanmayacaktır.
