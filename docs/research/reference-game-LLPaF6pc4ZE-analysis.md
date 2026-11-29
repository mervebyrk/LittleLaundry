# Magic Sort incelemesi ve Little Laundry için sade mobil oyun iskeleti

**Tarih:** 5 Kasım 2026 (Europe/Istanbul)  
**Referans:** [Magic Sort Game Gameplay Level 1–20](https://www.youtube.com/watch?v=LLPaF6pc4ZE)  
**Oyun:** Magic Sort! — Grand Games A.Ş.  
**Durum:** Video kare incelemesi, resmî kaynak araştırması ve mevcut proje denetimi tamamlandı. Üretim kodu, mağaza veya GitHub issue'ları değiştirilmedi; prototip/oyuncu testi yapılmadı.

## 1. Ana bulgu ve öneri

Referans bir çamaşırhane/idle yönetim oyunu değil, **tek temel etkileşimi tekrar eden bir renk sıralama bulmacasıdır**. Little Laundry'ye taşınması gereken, şişe mekaniği veya bütün monetizasyon katmanları değil, şu sunum düzenidir:

**Bir açık hedef → küçük ve anlaşılır eylem → nesnenin anında tepkisi → belirgin tamamlama → görünür ödül → sıradaki iş.**

Bizim önerilen döngümüz:

**Müşteri işini gör → gerekli sipariş içeriğini tamamla → bölüm hedefini ilerlet ve altını al → bölüm aç → malzeme/ekipmanı altınla geliştir.**

- Oyuncuya görünen tek para **altın**; gelir iş, tamamlanan isteğe bağlı reklam veya doğrulanmış altın paketinden gelir.
- Satın alınan içerik/ekipman erişimi kalıcıdır. **Tüketilen temizlik ürünü aynı altınla yeniden alınabilir**; tek para kuralı bütün harcamaların kalıcı olması demek değildir.
- Mevcut uzun sipariş akışı ilk oturumda **Bakım → Makine → Teslim** şeklinde üç anlaşılır grupta sunulabilir; sekiz gerçek faz hemen silinmez. Kısa iş şablonları ve tam sepetin ileri içerik olması ayrıca prototip önerisidir.
- Ana seviyede **İşler · Atölye · Kitap**. İlk eylem tek bir **Siparişe devam et** veya **İşi al** düğmesidir. #14 kararı uyarınca dört ek işten **tek rastgele müşteri talebi** sunulur; zorunlu üç kart seçimi eklenmez.
- Bölümler tanımlı sipariş/içerik hedefleriyle açılır. “2/3 hedef” sayacı yalnız ilerleme bilgisidir; XP veya ikinci para değildir. Altınla bölüm satın alınmaz, reklam/IAP sipariş hedefi yerine geçmez.

## 2. Yöntem, erişim ve sınırlar

### 2.1 yt-dlp ile başarılı erişim

Alt çalışma ortamındaki PyInstaller sandbox/semaphore hatasından sonra ana oturumda izinli komutla erişim sağlandı:

```sh
~/.local/bin/yt-dlp --dump-single-json --skip-download --no-playlist \
  'https://www.youtube.com/watch?v=LLPaF6pc4ZE' \
  > /tmp/littlelaundry-reference-video-info.json

~/.local/bin/yt-dlp --load-info-json /tmp/littlelaundry-reference-video-info.json \
  -f 136 --no-playlist -o /tmp/littlelaundry-reference-video.mp4
```

Metadata: başlık **Magic Sort Game Gameplay Level 1-20**, kanal **Drawing Tutorial With Nei**, yükleme **7 Eylül 2025**, süre **923 saniye (15:23)**. Açıklama Grand Games'i ve Magic Sort'u belirtiyor; başlık/oyun görselleri ve resmî kayıtlar aynı kimliği destekliyor. Metadata'da manuel/otomatik altyazı yok.

720p, video-only MP4 yaklaşık 59,57 MiB olarak indirildi. Sesli anlatım incelenmedi. `ffmpeg` ile 20 saniye aralıklı genel kontak sayfası ve geçişlerde 16 ek kare çıkarılıp görsel incelendi. Bu, her kareyi gerçek zamanlı izleme veya oyunu bizzat oynama iddiası değildir.

Geçici kanıtlar:

- `/tmp/littlelaundry-reference-video-info.json`
- `/tmp/littlelaundry-reference-video.mp4`
- `/tmp/littlelaundry-reference-frames/contact.png`
- `/tmp/littlelaundry-reference-frames/t0570.png` gibi zaman damgalı kareler.

Bu dosyalar depoya eklenmedi; geçici klasör silinirse videodaki zaman bağlantılarıyla tekrar üretilebilir.

### 2.2 Kanıt sınıfları

- **[V]** Verilen videonun indirilen karelerinde gerçekten görülen.
- **[M]** Resmî mağaza/geliştirici açıklamasında bulunan; video sürümünde bulunduğu ayrıca kanıtlanmış sayılmaz.
- **[R]** Little Laundry'nin mevcut kodu, belgesi veya önizlemesinde bulunan.
- **[Ö]** Bizim oyuna öneri; uygulanmış/test edilmiş özellik değildir.
- **[?]** Görüntü veya resmî kayıtla doğrulanamayan.

Video 2025 tarihli; 2026 mağaza sürümü farklı olabilir. Büyük Level başlıkları, sağ üst yüz logosu ve bulanık yan alanlar video üreticisi düzenlemesi olabilir; bunlar yerel HUD tasarımı sayılmaz. Video ana oyun alanını kırptığından mağazanın yerleşimini veya tüm üst/alt düğmeleri doğrulamaz.

### 2.3 Proje denetimi

Depoda uygulanabilir `AGENTS.md` bulunmadı. `game_state`, `economy_rules`, `progression_rules`, `order_generator`, `save_data`, `monetization_service`, `main.gd`; oyun kuralları/ekonomi/tasarım belgeleri ve `home-home-unlocked`, `design-store`, `design-room`, `design-care-detail` önizlemeleri incelendi. Görsel bulgular bu önizlemelere aittir; çalışan uygulamanın güncel cihaz görüntüsü sayılmaz. IDE'de açık görünen `CareArtPilot.tscn`, `render-v10` ve `design-v08` içerikleri bu checkout'ta mevcut görünmediği için bunlar değerlendirilmiş gibi sunulmaz.

## 3. Video kanıt matrisi

| Zaman / kaynak | Görülen | Desteklediği sonuç | Sınır |
|---|---|---|---|
| [00:05](https://www.youtube.com/watch?v=LLPaF6pc4ZE&t=5s) | Az sayıda şişe, iki ana renk, aynı renge dökme talimatı | İlk hedef dar ve nesnenin üzerinde anlaşılır | Talimatın video editörü mü oyun mu olduğu kesin değil |
| Genel 20 sn örnekleme | Seçili şişenin kalkması/eğilmesi, diğerine dökülmesi | Tekrarlanan seç → hedefle → aktar etkileşimi | Kesin animasyon/input süreleri ölçülmedi |
| [05:40](https://www.youtube.com/watch?v=LLPaF6pc4ZE&t=340s) | Çok renkli şişeler, gizli `?` katmanlar, tek renkte dolmuş şişelerde altın kapak | Aynı eylem yeni içerikle zorlaşıyor; tamamlanan nesne görsel olarak ayrışıyor | Altın kapak para ödülü değildir |
| [05:50](https://www.youtube.com/watch?v=LLPaF6pc4ZE&t=350s) | Kediler ve kazan içeren tam ekran çizim | Tema/karakterle bölümler arasında görsel çeşitlilik | Oynanabilir dekorasyon veya onarım sistemi kanıtı değil |
| [09:30](https://www.youtube.com/watch?v=LLPaF6pc4ZE&t=570s) | “Journey Rewards”, sonsuz kalp ve `30m` | Bu anda 30 dk sınırsız can ödülü sunuluyor | Hangi eşik/olayın ödülü ve düzenli bölüm altını bilinmiyor |
| [09:40](https://www.youtube.com/watch?v=LLPaF6pc4ZE&t=580s) ve [10:20](https://www.youtube.com/watch?v=LLPaF6pc4ZE&t=620s) | Daha fazla şişe ve saklı katman; aynı dökme eylemi | Yeni menü öğrenmeden yeni bulmaca bağlamı | Kesin level etiketi oyundan bağımsız edit olabilir |
| [10:10](https://www.youtube.com/watch?v=LLPaF6pc4ZE&t=610s) | Büyük M/kazan geçişi | Büyük ara animasyon var | Coin, booster, reklam veya görev ödülü olduğu belirlenmedi |
| [13:30](https://www.youtube.com/watch?v=LLPaF6pc4ZE&t=810s), [14:30](https://www.youtube.com/watch?v=LLPaF6pc4ZE&t=870s) | Magic Sort logosu/konfeti | Belirgin tamamlanma/geçiş vurgusu | Her tamamlamanın aynı ödülü verdiğini göstermez |
| [15:00](https://www.youtube.com/watch?v=LLPaF6pc4ZE&t=900s) | Farklı şişe dizilimi, dökme/sıralama ve kapak geri bildirimi | İleride de ana fiil korunuyor | Özel şişe kuralları ve yardım fiyatı çıkarılamaz |

**Doğrulanmayanlar:** Standart bölüm başı coin miktarı, mağaza düğmelerinin yerleşimi, reklam sıklığı/ödülü, booster fiyatları, tüm kaybetme koşulları, sunucu/oyun motoru/SDK listesi. Video açıklamasındaki pazarlama metni izlenmiş oyun içi kanıtla karıştırılmadı.

## 4. Magic Sort'un çalışma, ödül ve tasarım iskeleti

### 4.1 Çekirdek mantık

**[V/M]** Şişeyi seçip başka şişeye dökerek renkleri ayırma. Üst renk uyumu ve boş kapasite temel karar kısıtları; hedef her dolu şişenin tek renge gelmesidir. Aynı az sayıda fiil her bulmacada tekrar eder. Bu nedenle zorluk artışı yeni arayüz yükünden çok renk/şişe düzeni ve gizli bilgi üzerinden gelir.

**[Ö] Little Laundry karşılığı:** İş türü değişse bile “nesneyi seç → ilgili yere uygula → sonucunu gör” grameri korunmalı. Çorap eşleme, paketleme, düğme ve ütü aynı müşteri kartı/çalışma/sonuç kabuğunu paylaşmalı. Her iş için ayrı menü veya para sistemi yapılmamalı.

### 4.2 Kazanma ve ilerleme

**[V]** Düzensiz çok renkli durumdan düzenli tek renkli duruma geçiş, kapak ve parçacık geri bildirimiyle görünür. **[Ö]** Bizde lekenin solması, eşleşmiş çorap çiftinin ayrılması, paketin kapanması veya kırışığın düzelmesi ilerlemeyi taşımalı. Yalnız metinde “başarılı” yazması yeterli değil.

Sipariş tamamlanınca hedef katkısı ve altın fişi gösterilir. Son zorunlu hedef bitince sonraki bölüm ve onun kumaş/tarif/ürün satın alma erişimi açılır; altın bedeli kesilmez. Ürün paketleri ve ekipman altınla edinilir. Açılmış bölüm ve edinilmiş kalıcı hak bakiye azalınca kaybolmaz.

### 4.3 Ödül katmanları

- **Anlık geri bildirim [V]:** Dökme, dolma ve tamamlanan şişenin ayrışması. Bu bir para ödülü değil, eylemin doğrulandığı hissidir.
- **İş sonu [Ö]:** Bizde önceden gösterilen taban altın + açıklanmış müşteri bonusu. Ödeme tek iş kimliğiyle bir kez.
- **Dönüm noktası [V]:** 09:30'da 30 dk sınırsız can görünür. **Bizim karşılığımız [Ö]:** Tamamlanan müşteri işi/istek seti için açıklanmış ek altın olabilir; ayrı bilet/XP/harcanan yıldız eklenmez. Bu ilk sürüm için zorunlu yeni sistem değildir.
- **Mağaza [M]:** Coin paketleri ve isimlendirilmiş paketler bulunur (§5). Paket içeriği görülmediği için güçlendirici miktarı uydurulmaz.

### 4.4 Yardımcı özellikler ve teknik eklentiler

Resmî açıklamada geri alma/karıştırma ve tematik güçlendiriciler yer alır. **Little Laundry için** mevcut ücretsiz tarif ipucu/demosu korunur; lamba ve leke çekmecesi gibi altınla alınan ekipmanlar bağlamsal yardımcı olabilir. İlk sürüme yalnız monetizasyon için çok sayıda yeni yardım düğmesi eklenmemeli.

Videodan kullanılan Unity/Godot sürümü, reklam sağlayıcısı, analitik, ödeme veya live-ops SDK'sı belirlenemez. Bizdeki mock servislerin gerçek platform adaptörlerine dönüşmesi #13 işidir; referansın bilinmeyen SDK listesi kopyalanmaz.

### 4.5 Görsel düzen

**[V]** Koyu/sakin zemin üzerinde parlak, açık siluetli şişeler oyun nesnesini öne çıkarıyor; tamamlanmış ve işlenebilir nesneler farklılaşıyor. Renk tek başına bilgi taşıdığı için bunu aynen kopyalamak erişilebilirlik açısından yeterli değil.

**[Ö]** Bizde sıcak/pastel çamaşırhane stili korunmalı: fon daha düşük kontrast, giysi ve hedef daha net; bir ana eylem; her durum için ikon/desen/metin. Referansın neon paleti ve kedili çizimlerini kopyalamak gerekmez. Üst HUD/alt navigasyon video kırpması nedeniyle gözlenemedi; aşağıdaki ekran mimarisi bize ait tasarım önerisidir.

## 5. Resmî kaynaklarla mağaza ve özellik doğrulaması

- **App Store [M]:** Grand Games, geri alma/karıştırma ve yardımcı araçları tarif ediyor. ABD listesinde 1000 coin $1.99, 5000 coin $7.99, 10000 coin $14.99; Starter/Apprentice/Magician/Sorcerer ve başka paket adları var. İçerik miktarları açıklanmıyor. Araştırma görünümünde sürüm 34.25; videodaki sürüm bilinmiyor. Bunlar ABD/tarih bilgisi, Türkiye fiyatı veya bizim fiyat önerimiz değildir. [Resmî kayıt](https://apps.apple.com/us/app/magic-sort/id6499209744)
- **Google Play [M]:** Grand Games kaydı reklam ve uygulama içi alım içeriyor; aynı sıralama mantığını ve yardımcı araçları anlatıyor. [Resmî kayıt](https://play.google.com/store/apps/details?id=com.grandgames.magicsort&hl=en)

Bu açıklamalar dükkânın gerçek ekran sırasını, reklam zorunluluğunu, paket kârlılığını veya düzenli iş başı altını doğrulamaz. Kullanıcı yorumları özellik kanıtı yerine kullanılmadı. Referanstaki tam mağazayı tersine çıkarmak için daha geniş ekran kaydı/cihaz testi gerekir; bu sınırlama ana döngü ve tasarım önerilerini engellemez.


## 6. LittleLaundry mevcut durum denetimi

### 6.1 Çalışan ana döngü

**[R]** Mevcut oyun sekiz durumlu tek sipariş zinciridir:

1. Yeni kumaşı en fazla iki dokunsal testle tanı (`feel`).
2. Lekeye ürün → hareket → ürün → hareket formülünü uygula (`formula`).
3. Cepleri/kapamayı/etiketi hazırlayıp ters çevir (`prepare`).
4. Parçaları beyaz/renkli/koyu ayır (`sort`).
5. Yükleri sırayla ve doğru programda yıka (`wash`).
6. Kumaşa göre kurut (`dry`).
7. Yönlü hareketle katla (`fold`).
8. Parça bazlı fişi ve ödemeyi al (`delivery`).

Kaynak: [`game_state.gd:15–24`](../../scripts/game_state.gd#L15-L24),
[`game-rules.md:11–28`](../game-rules.md#L11-L28).

Bu döngü eğitimsel ve dokunsal açıdan zengindir; ancak 5–6 parçalı siparişte aynı
istasyonların bütün parçalar için tekrar edilmesi mobil “hemen bir iş yapıp çık” beklentisi
için yüksek taahhüt yaratır. Kayıt sistemi ortada çıkışı desteklese de oyuncuya sunulan
zihinsel model hâlâ “sekiz aşamayı bitir”dir.

### 6.2 Mevcut ödül ve kalite hesabı

**[R]** Her parça %100 başlar. Lekeli parça tam değeri 30, temiz parça 10 altın’dur;
ödeme `parça fiyatı × bakım yüzdesi` biçiminde yuvarlanır. Sipariş ortalaması %20 altındaysa
tüm ödeme 0 olur. Yanlış işlemler yüzde düşürür; bazı hatalar can da götürür. Teslimde
`last_payment` bakiyeye eklenir. Kaynak:
[`economy_rules.gd:12–26,94–114`](../../scripts/economy_rules.gd#L12-L26),
[`game_state.gd:755–820`](../../scripts/game_state.gd#L755-L820).

**[R]** Mevcut hızlı bakım yan işi iki ürün dozu harcar ve sabit `12` altın verir.
Kaynak: [`economy_rules.gd:29–34`](../../scripts/economy_rules.gd#L29-L34),
[`game_state.gd:606–732`](../../scripts/game_state.gd#L606-L732).

**Boşluk:** Oyuncu iş kartını kabul ederken beklenen taban ödülü ve hangi davranışın
bonusu değiştireceğini tek yerde görmez. Hesap parça kalitesi, can ve stokla iç içedir.
#15 için tek bir “ödül makbuzu” sözleşmesi gerekir.

### 6.3 Mevcut ilerleme

**[R]** Aşamalar tamamlanan sipariş sayısıyla görünmez biçimde belirlenir: `0, 1, 2, 3,
8, 15`. Parça sayısı `1 → 3 → 5 → 5 → 5 → 6`, lekeli parça sayısı geç oyunda `2–3`
olur. Dolap 1, oda/yan bakım 2, teklif/mağaza 3 siparişte otomatik açılır.
Kaynak: [`progression_rules.gd:6–84`](../../scripts/progression_rules.gd#L6-L84).

**Boşluk:** Ham toplam sipariş sayısı hangi içeriğin öğrenildiğini söylemez. Güncel hedef, görünür bölüm checklistidir: hangi tarif/giysi/sepet siparişi tamamlandı, ne kaldı ve sonraki bölüm ne açıyor? Genel completed_orders yerine #2 içerik filtresi olan hedefler kullanılır; altın ekonomik kaynaktır, bölüm açma koşulu değildir.

### 6.4 Mevcut harcama ve mağaza

**[R] Kalıcı altın harcamaları:** kurutma/katlama kapasitesi ve üç ekipman
(`stain_drawer`, `magnifier_lamp`, `cat_cushion`).

**[R] Tekrarlı altın harcamaları:** on temizlik ürününün doz paketi ve iki makine için
`40 altın / 30 dakika` kira. Kaynak:
[`economy_rules.gd:36–66`](../../scripts/economy_rules.gd#L36-L66),
[`game_state.gd:828–849,915–993`](../../scripts/game_state.gd#L828-L849).

**[R] Gerçek para ürünleri:** iki altın paketi yanında doğrudan can doldurma, can içeren
başlangıç paketi ve her temizlik ürününün rafını doldurma ürünleri tanımlı. Kaynak:
[`economy_rules.gd:68–85`](../../scripts/economy_rules.gd#L68-L85),
[`monetization_service.gd:22–38`](../../scripts/monetization_service.gd#L22-L38).

**[R] Reklam ödülleri:** `life_refill` doğrudan +1 can; `product_refill:*` doğrudan
+1 doz verir. Yalnız tamamlanan callback ödül verir; bu güvenli callback ilkesi korunmaya
değerdir. Kaynak:
[`game_state.gd:995–1076`](../../scripts/game_state.gd#L995-L1076),
[`monetization_service.gd:70–88`](../../scripts/monetization_service.gd#L70-L88).

**Kesin hedef farkları ve ayrıca değerlendirilecek sadeleştirmeler:**

- IAP yalnız altın paketi olmalı; can/raf/başlangıç paketi kaldırılmalı.
- Reklam yalnız altın vermeli; can veya ürün dozu vermemeli.
- İçerik/ekipman açılımları kalıcı olmalı. Ürün dozları aynı altınla yeniden alınabilir;
  tüketim tek para hedefiyle çelişmez. Makine kiralama ise süre/mülkiyet yükünü artırır;
  kalıcı ikinci makine satın alımıyla karşılaştırılacak prototip önerisidir, onaylanmış kaldırma kararı değildir.
- `coins` teknik adı ile UI’daki “altın/altın” adı tek sözlükte birleştirilmeli; kayıt göçü
  güvenli yapılmalı.

### 6.5 Mevcut navigasyon ve ekran hiyerarşisi

**[R]** Görünümler: Ana, Sipariş, Leke Kitabı, Temizlik Dolabı, Çamaşır Odası, Mağaza,
Ayarlar ve debug geliştirici alanı. Ana ekranda üç küçük bağlantı (Kitap, Dolap, Oda),
ayrı Mağaza eylemi ve sipariş CTA’sı vardır. Oyun içindeki sekiz faz ayrıca kendi başlık
ve yol göstergesine sahiptir. Kaynak:
[`main.gd:74–102`](../../scripts/main.gd#L74-L102),
[`main.gd:532–621`](../../scripts/main.gd#L532-L621).

Önizleme gözlemleri:

- [`home-home-unlocked.png`](../previews/home-home-unlocked.png): üstte can + altın + ayarlar; ortada büyük atölye; altta
  “Devam et”, ayrıca “Mağaza” ve üç meta bağlantı. Aynı ekranda birincil rota dışındaki
  dört hedef görünür.
- [`design-store.png`](../previews/design-store.png): iki sütunda çok sayıda temizlik ürünü ve gerçek para düğmesi;
  “neden almalıyım?” ve kalıcı/geçici ayrımı liste üzerinde zayıf.
- [`design-room.png`](../previews/design-room.png): makine kiraları ile kalıcı istasyon açılımları aynı odada; aynı
  altın simgesi farklı mülkiyet beklentileri yaratıyor.
- [`design-care-detail.png`](../previews/design-care-detail.png): üç sekme, filtre ve bilgi kartı; koleksiyon için uygun ama
  ilk mobil oturumun ana rotasına ağır.

**Boşluk:** Güzel oda kompozisyonu korunabilir, fakat navigasyon “devam et + mağaza + üç
meta hedef + sekiz faz” olarak iki ayrı derinlik modeli taşıyor. Basit ürün üç kalıcı
hedefle çalışmalı: **İşler**, **Atölye**, **Kitap**. Mağaza Atölye içinde iki açık bölüme
ayrılmalı: altınla Geliştir, altınla Ürünler ve gerçek parayla Altın Al. Kalıcı erişim ile tüketilen dozun farkı her kartta görünmeli.

### 6.6 Kayıt ve kesintiye dayanıklılık

**[R]** `SAVE_VERSION = 7`; açık sipariş, faz, parça kaliteleri, testler, stok, can,
makine kuyruğu/kiraları, ekipman, yan iş ve işlenmiş işlemler JSON’a yazılır.
Kaynak: [`save_data.gd:6–67`](../../scripts/save_data.gd#L6-L67).

Bu güçlü temel korunmalıdır. Ancak hedef ekonomi için yeni kayıt sürümü gerekir:

- mevcut `coins` bakiyesini koruma; teknik alanın adını değiştirmek zorunlu ürün işi değildir;
- eski kalıcı ekipmanların korunması;
- mevcut stok, aktif kira ve geçmiş doğrudan ürün/can satın alma haklarının korunması;
  yalnız gerçekten kaldırılan alanlar sürümlü ve belgeli dönüştürülür;
- tamamlanmış işlem kimliklerinin korunması; aynı IAP’yi ikinci kez vermeme;
- aktif eski sekiz fazlı siparişi bütün adım/doz/kalite state’iyle sürdürme; yeni kısa iş modeli varsa eski işi sessizce silmeme.

## 7. Tasarım boşluğu özeti

| Alan | Bugün | Hedef | Boşluk / risk |
|---|---|---|---|
| Zihinsel model | Sekiz aşamalı tam sipariş + kalite + can + stok + oda + koleksiyon | Kısa iş → altın → kalıcı açılım | İlk oturumda çok fazla kural |
| Para | UI’da altın; kodda `coins` | Tek ad ve tek bakiye: altın | Terminoloji ve göç borcu |
| Kazanım | Sipariş, yan iş; reklam can/doz; IAP çeşitli içerik | İş + tamamlanmış ödüllü reklam + doğrulanmış altın paketi | Monetizasyon sözleşmesi hedefle çelişiyor |
| Harcama | Kalıcı yükseltme + ürün paketi + süreli kira | Kalıcı erişim ve tüketilen ürün açıkça etiketli, hepsi altın | Mülkiyet/sarf/süre farkı yeterince belirgin değil |
| İlerleme | Ham sipariş sayısı aşaması ve otomatik kilit açma | Tanımlı sipariş/içerik hedefi → bölüm | Oyuncu hangi içeriğin kaldığını göremiyor |
| İş sunumu | Aktif sipariş otomatik oluşur | Tek açık ana iş ve tek rastgele ek müşteri talebi (#14) | Ödül ve iş boyu baştan görünmüyor |
| Ödül sunumu | Teslim sonunda parça yüzdesi/fiş | Kabulde tahmin, sonuçta açık hesap | #15 merkezi hesap gerektiriyor |
| Navigasyon | Ana + sipariş + kitap + dolap + oda + mağaza | İşler / Atölye / Kitap | Ekran ve kavram tekrarı |
| Yan işler | Yalnız yıkama sırasında hızlı leke, stok harcar | Her an erişilen kısa, bloklamayan müşteri işleri | #7/#8/#14 veri ve kayıt modeli eksik |
| İçerik | Derin leke/kumaş bilgisi, 8 faz | Modüler iş türleri, içerik yavaş açılır | Zenginlik silinmeden katmanlanmalı |
| Erişilebilirlik | 48 px hedef ve alternatif dokunma birçok yerde mevcut | Tüm işlerde tap alternatifi, renk dışı ipucu | Yeni işler aynı standardı paylaşmalı |

## 8. Önerilen sade mobil ürün iskeleti

### 8.1 Kuzey yıldızı

Oyuncu uygulamayı açtığında üç saniye içinde şunları bilmelidir:

1. Şimdi hangi kısa işi yapabilirim?
2. Bitirince kaç altın kazanacağım?
3. Bölümümde hangi sipariş hedefi kaldı; hangi ekipman/malzeme için kaç altın gerekiyor?

Bu, mevcut tasarım yol haritasındaki “durum → odak nesnesi → tek sonraki karar” ve tek
yeşil ana eylem ilkesiyle uyumludur.

### 8.2 Oturum ve ana döngü

**Önerilen ilk hipotez; süreler kullanıcı testi değildir:**

1. **İşler:** Tek ana iş kartı ve uygun olduğunda tek rastgele ek müşteri talebi görünür (#14). Kart: müşteri/iş adı, 1–3 işlem ikonu, tahmini aktif süre bandı, taban altın ve varsa açık bonus koşulu. Kabul/red ile ilerlenir; üç iş seçme menüsü zorunlu değildir.
2. **İş detayı:** “Yapılacaklar”, “Ödül hesabı” ve tek “İşi al” düğmesi.
3. **Çalışma:** Her ekranda yalnız bir nesne, bir yönerge ve gerekli seçenekler. Uzun iş
   ayrı kaydedilen mikro adımlara bölünür.
4. **Sonuç:** `Taban + açık bonus = toplam altın`; bakiye artış animasyonu; “Yeni iş” ana
   eylemi, “Atölyeye bak” ikincil eylemi.
5. **Bölüm ve geliştirme:** Hedefleri tamamlayınca sonraki bölüm açılır; oyuncu o bölümün malzeme ve ekipmanını altınla edinir. Kalıcı kapasite alımı ayrı ekonomik işlemdir.

Hedef aktif oturum ilk üç işte yaklaşık 45–90 saniye, sonraki karma işler için 90–180
saniye olarak prototiplenebilir. Bu değerler ölçülmeden denge sabiti yapılmamalıdır.

### 8.3 Ekran hiyerarşisi

```text
Uygulama
├── İşler (varsayılan)
│   ├── İş panosu
│   ├── İş detayı
│   ├── Çalışma ekranı
│   └── Sonuç / altın makbuzu
├── Atölye
│   ├── Geliştir (açık bölümün altınla ekipman/kapasitesi)
│   ├── Ürünler (altınla doz paketleri)
│   └── Altın Al (doğrulanmış IAP)
├── Kitap
│   ├── Öğrenilen bakım bilgileri
│   └── İş/malzeme açıklamaları
└── Ayarlar
```

**Alt navigasyon:** yalnız ana seviyede `İşler · Atölye · Kitap`. Çalışma sırasında
gizlenir; üstte geri/çık ve altın görünür. Çıkış işi kaydeder, ceza vermez.

**Üst bar:** altın, sessiz durum/bildirim simgesi ve ayarlar. Can korunacaksa altın ile
yan yana satın alınabilir kaynak gibi gösterilmemeli; önerilen MVP’de can/enerji kapısı
hiç kullanılmamalıdır.

### 8.4 İş kartı sözleşmesi

Her iş tanımı aynı alanları kullanır:

```text
id
customer_id
job_type
step_ids[]
difficulty_tag
base_gold
bonus_rules[]
unlock_id
estimated_active_band
seed
state (offered/active/paused/completed/claimed)
```

Kartta görünmesi gerekenler:

- ayırt edici iş adı ve görseli;
- `2 adım · kısa` gibi süre/karmaşıklık etiketi;
- `+N altın`;
- kilitliyse tek neden: `Ütü Masası gerekli · 120 altın`;
- renk dışı iş ikonu ve metin.

Kartta görünmemesi gerekenler: XP, yıldız para, bilet, gizli ödül çarpanı veya çalışma alanını kaplayan reklam CTA’sı. Sarf gerekiyorsa doz ve tahmini net kazanç açıklanır; malzemesiz işte gereksiz stok bilgisi gösterilmez.

### 8.5 İş aileleri ve mevcut içeriğin yeniden kullanımı

| İş ailesi | İlk sürüm adımları | Mevcut yeniden kullanım | Not |
|---|---|---|---|
| Leke bakımı | Ürünü seç → hareketi yap → teslim | `stain_catalog`, `care_hints`, care motion | Tam 4 adım formül yalnız ileri işlerde |
| Sepet bakımı | Ayır → programı seç → sonucu al | sort/wash kuralları | İlk sürüm 1 sepet, 1 karar |
| Çorap eşleme (#14) | Kart seç → eşini seç → sepete koy | Yeni ortak mini-job shell | Sarfsız, zaman limitsiz |
| Paketleme (#14) | Giysi seç → müşteri paketine koy | Müşteri/teslim görselleri | Renk + ikon + ad birlikte |
| Düğme dikme (#14) | Düğme seç → 3–4 deliği sırala | Yeni rota çizimi | Sürükleme zorunlu değil |
| Ütüleme (#14) | 2–3 kırışık bölgesine pres uygula | Care motion/maske ilkeleri | Hız hassasiyeti yok |
| Katlama | 1–2 yönlü kat → rafa koy | `fold_cloth.gd` | Ayrı iş olarak kısa tutulur |

Mevcut sekiz faz çöpe atılmaz; “tam sepet” ileri iş şablonu olarak modüler adımlardan
kurulur. MVP’nin varsayılan işi olmaktan çıkar.

## 9. yalnız altınla ekonomi ve ilerleme eşlemesi

### 9.1 Tek yetkili bakiye

Tek servis bütün altın hareketlerini yazar:

```text
grant_gold(source_type, source_id, amount, idempotency_key)
spend_gold(unlock_id, price)
```

Her hareket yerel ledger girdisi üretir:

```text
timestamp, delta, balance_after, source_type, source_id, idempotency_key
```

Bu ledger ikinci para değildir; bakiyenin denetlenebilir işlem kaydıdır. İş ödülü, reklam
callback’i ve doğrulanmış mağaza işlemi UI’dan doğrudan `gold +=` yapmaz.

### 9.2 İzin verilen kazanım kaynakları

| Kaynak | Koşul | Tekrara karşı koruma |
|---|---|---|
| İş | İş `completed` olur ve ödül tek kez claim edilir | `job_instance_id` |
| Ödüllü reklam | Oyuncu isteyerek başlatır ve sağlayıcı completion callback’i gelir | `ad_reward_id`/placement cooldown |
| altın paketi | Platform işlemi doğrulanır | `transaction_id` |

Reklam yarıda kapanırsa mevcut güvenli davranış korunur: ödül yok. Reklam başarısız/yoksa
oyun veya iş bloke olmaz.

### 9.3 İzin verilen harcama

İki açık harcama sınıfı vardır. Kalıcı `unlock_id`:

- açık bölümün ekipmanı/kapasitesi;
- ek iş kartı yuvası;
- yeni istasyon/araç;
- kalıcı kapasite artışı;
- bölüm erişiminden bağımsız dekor/işlevsel atölye iyileştirmesi. Bölüm ve tarif erişimi satın alınmaz; ilgili sipariş hedefleriyle açılır.

Satın alma sonucunda `owned_unlocks` içine kimlik yazılır. Aynı kilit ikinci kez satılmaz.
Görsel dekor eklenirse işlevsel ilerlemeyi bloke etmemeli ve ayrı para kullanmamalıdır.

Tüketilen ürün paketleri aynı altınla alınır; doz, paket fiyatı ve eldeki stok görünür. Bu alım `owned_unlocks` yerine stok hareketidir. Kalıcı erişim düşmez. Süreli kirayı kalıcı makineye dönüştürmek yalnız sadeleştirme hipotezidir; mevcut haklar korunur.

### 9.4 Ödül hesabı (#15)

Önerilen okunabilir formül:

```text
toplam_gold = base_gold + declared_bonus_gold
```

Bu sade sunum, yan iş/kısa iş için örnektir; ana siparişte mevcut kaliteye bağlı ödeme ayrıca gösterilir. İlk sürüm bonusları en fazla iki adet ve iş alınmadan önce görünür olmalıdır. Örnek:

- `Taban: 8 altın`
- `Dikkatli bakım: +2 altın` — yanlış deneme olmadan bitir
- `İlk tamamlama: +3 altın` — yalnız ilk kez

Gizli hız çarpanı, reklam çarpanı, rastgele jackpot ve sonradan görünen kesinti yoktur.
Mevcut ana siparişin kaliteye bağlı ödeme hesabı otomatik kaldırılmaz; kartta olası azalma ve fişte neden açıklanır. Gerçek sarfta net gelir = ödeme − yenileme maliyeti; #15 hem bu hesabı hem paket nakit ihtiyacını karşılaştırır. Kazanılmış altın bakiyeden ayrıca geri alınmaz. Sayılar denge kararı değil sunum örneğidir.

### 9.5 Sipariş içeriğiyle bölüm ilerlemesi (#2/#16)

Bölüm fiyatı veya deneyim eşiği yoktur. ChapterDefinition zorunlu objective_id'leri
belirler; tamamlanan uygun siparişler hedefe bir kez sayılır. Bütün hedefler bittiğinde
sonraki bölüm açılır. Aynı sipariş farklı hedefleri gerçekten karşılıyorsa birden
fazlasına katkı yapabilir; aynı job_id aynı hedefe ikinci kez sayılmaz.

Örnek: Renkli sepet bölümünde yağ siparişi, şarap siparişi ve renkli ayırma içeren teslim.
Ekran “2/3 hedef; kalan: renkli sepet siparişini teslim et” gösterir. Hedefe dokunmak
#3'ün garantili uygun işine götürür; şans veya satın alma ilerleme engeli olmaz.

Yeni tarif/giysi erişimi bölümle, onun malzeme/ekipmanı altınla edinilir. Yeni bölümün
ürünü bir önceki bölümün zorunlu hedefinde istenmez. Yardım kullanımı veya düşük kalite
varsayılan içerik tamamlamasını geçersiz kılmaz; isteğe bağlı ustalık ayrı kalır.

## 10. Mobil arayüz kuralları

Mevcut [tasarım sistemi](../design-system.md) iyi bir temel sağlar: 48×48 dokunma hedefi,
tek ana yeşil eylem, responsive container, renk dışı bilgi ve safe-area zaten tanımlıdır.

Dış doğrulama:

- Apple, oyunu platformun varsayılan etkileşimiyle tasarlamayı, dokunmatik oyunda doğrudan
  nesne etkileşimini, öğretimi oyun içinde yapmayı ve iOS/iPadOS’ta sık kontroller için
  44×44 pt hedeflemeyi önerir. [Apple — Designing for games](https://developer.apple.com/design/human-interface-guidelines/designing-for-games/),
  [Game controls](https://developer.apple.com/design/human-interface-guidelines/game-controls)
- Android erişilebilirlik rehberi her etkileşimli öğe için en az 48×48 dp odak/dokunma
  alanı ve öğenin amacını açıklayan semantik ister.
  [Android — Make apps more accessible](https://developer.android.com/guide/topics/ui/accessibility/views/apps-views)

LittleLaundry kabul kuralları:

1. Oyun nesnesi sahnenin en büyük ve en yüksek yerel kontrastlı öğesidir.
2. Bir ekranda en fazla bir yeşil ana CTA vardır.
3. Sürükleme olan her işte dokun-seç/dokun-hedef alternatifi aynı ödülle çalışır.
4. Renk eşleşmesi desen, siluet veya metinle desteklenir.
5. 320×568’de iş adı, altın ödülü ve ana eylem kaydırmadan görünür.
6. Uzun kitap/atölye listesi kayabilir; çalışma eylemi kaydırma alanına gömülmez.
7. Arka plandan dönüşte aktif işin son tamamlanmış mikro adımı yüklenir; animasyonun
   ortası yeniden oynatılabilir ama ödül iki kez verilmez.
8. Türkçe/İngilizce metin iki satırı aşınca kart büyür; sabit yükseklikte kırpılmaz.

## 11. Öncelikli, uygulanabilir backlog

GitHub #1–#15 güncel gövdeleri okunup bölüm hedefleri kararına uyarlandı. Hazırlanan UI/tasarım paketleri #16–#20 olarak açıldı; bu bölüm uygulama kapsamını özetler. Kod ve oynanış henüz değiştirilmedi.

### P0 — Ürün sözleşmesini dondur

#### A. yalnız altınla ekonomi sözleşmesi — #2, #5, #15

**Bağımlılık:** yok. Diğer tüm işler bunu bekler.

Görevler:

1. Oyuncu dilinde tek altın adını, kazanım kaynaklarını ve kalıcı açılım/tüketilen ürün ayrımını bağlayıcı belgelerde sabitle.
2. Mevcut `coins` alanını koruyabilen tek cüzdan ve sürümlü kayıt planını yaz; sırf ad için göç zorunlu değil.
3. İş ödülü için tek hesaplayıcı ve tek ledger sözleşmesi tanımla.
4. Yeni doğrudan can/doz IAP ve reklam ödüllerini altın paketlerine dönüştür; geçmiş hakları koru. Makine kirası/kalıcı makine alternatifini ayrı prototipte kıyasla.
5. İlk 20 iş için kaynak/sink tablo simülasyonu yap; sayıların hipotez olduğunu etiketle.

Kabul ölçütleri:

- Kod/veri şemasında harcanabilir tek bakiye vardır.
- Tamamlanmış iş, tamamlanmış reklam ve doğrulanmış altın paketi dışındaki yol altın vermez.
- Kalıcı erişim alımı `owned_unlocks`, tüketilen ürün alımı stok ledger hareketi üretir; ikisi aynı altın bakiyesini kullanır.
- Ödül ekranındaki satırların toplamı ledger delta’sıyla bire bir aynıdır.
- Aynı iş/reklam/işlem kimliği iki kez ödül vermez.

#### B. İş veri modeli ve üretici — #3, #14

**Bağımlılık:** A.

Görevler:

1. Ortak `JobDefinition` ve `JobInstance` şemasını belirle.
2. Seed’li üreticiyi iş kartı teklifleri üretecek şekilde tasarla; aynı kayıtta aynı teklif.
3. İlk sabit onboarding işi ile dört #14 işi için içerik tanımları oluştur.
4. Tekrarlı aynı iş/müşteri ve kilitli iş teklifini engelleyen kuralları yaz.

Kabul ölçütleri:

- Aynı seed aynı kartları, adımları ve taban ödülü üretir.
- Üretici açılmamış `job_type` teklif etmez.
- Her kart iş alınmadan önce adım sayısı ve altın’u gösterir.
- Dört müşteri işi ortak yaşam döngüsünden geçer; her biri ayrı ekonomi kodu taşımaz.

#### C. Kayıt v8+ göç planı — #6

**Bağımlılık:** A ve B şemaları.

Görevler:

1. Mevcut `coins` bakiyesini koruyarak `owned_unlocks`, aktif iş/teklif ve ledger/idempotency alanlarını sürümlü ekle; teknik ad değişimi zorunlu değil.
2. v7 altın bakiyesini ve kalıcı ekipmanı koru.
3. Eski stok, aktif kira ve kazanılmış satın alma haklarını koru; yalnız değişen alanları kayıpsız dönüştür, negatif bakiye üretme.
4. Eski aktif sipariş için tek ve belgelenmiş göç davranışı seç.
5. Bozuk/eksik/gelecek sürüm kayıt testleri ekle.

Kabul ölçütleri:

- v7 fixture açıldığında altın ve kalıcı ekipman kaybolmaz.
- Aynı v7 kayıt iki kez göç edilse kopya açılım/ödül oluşmaz.
- Aktif iş uygulama kapanıp açıldığında aynı mikro adımdan devam eder.
- Atomik yazma veya son iyi kayıt stratejisi belgelenir ve test edilir.

### P1 — Basit oynanabilir dikey dilim

#### D. Üç hedefli kabuk — #4, #12

**Bağımlılık:** B’nin kart şeması.

Görevler:

1. Ana seviyeyi `İşler / Atölye / Kitap` olarak gri kutula.
2. Mevcut ana oda sanatını koru; tek ana CTA’yı İşler panosuna bağla.
3. Mağaza ve Oda’yı Atölye altında Geliştir/Ürünler/Altın Al olarak birleştir; kalıcı kartla tüketilen paket açıkça ayrılır.
4. Ortak üst bar, iş kartı, kilit kartı, sonuç makbuzu ve boş/hata/yükleme durumlarını
   container tabanlı bileşenlere ayır.

Kabul ölçütleri:

- Ana ekranda tek birincil eylem ve en fazla üç kalıcı hedef vardır.
- 320×568, 390×844, 768×1024 ve yatay eşlerinde taşma yoktur.
- Her interaktif öğe en az 48×48 mantıksal px’tir.
- TR/EN, büyük metin ve azaltılmış hareket durumları doğrulanır.

#### E. Ortak çalışma ve sonuç akışı — #11, #15

**Bağımlılık:** A, B, D.

Görevler:

1. `step_ids[]` dizisini tek adım render sözleşmesine bağla.
2. Mevcut doğrudan nesne animasyonlarını kullan; her jestin dokunma alternatifi olsun.
3. Hata geri bildirimini `ne oldu / neden / sonraki doğru hareket` olarak ayır.
4. Sonuçta taban ve bonus satırlarını göster, sonra tek noktadan claim et.

Kabul ölçütleri:

- İş yalnız ekrandaki kontrollerle baştan sona biter.
- İşten çık/dön ilerlemeyi veya ödülü kaybetmez.
- Son dokunuşa hızlı çift basma iki tamamlama/ödül üretmez.
- Reklam teklifi çalışma akışını kesmez; sonuçtan sonra isteğe bağlıdır.

#### F. Dört kısa müşteri işi — #7, #8, #14

**Bağımlılık:** E.

Sıra:

1. Çorap eşleme — en düşük teknik risk.
2. Paketleme — kayıtlı hedef yerleşimi.
3. Düğme dikme — nokta rotası ve erişilebilir alternatif.
4. Ütüleme — bölge maskesi ve azaltılmış hareket.

Kabul ölçütleri:

- İşler stok/can/makine çalışması gerektirmez.
- Yanlış dokunuş altın veya can götürmez; düzeltilebilir geri bildirim verir.
- Yarım iş bloklamadan saklanır ve sonra sürdürülebilir/bırakılabilir.
- Görsel nesne küçük olsa bile dokunma alanı 48×48’dir.
- Her ödül #15 hesaplayıcısından gelir.

### P2 — İlerleme, kuyruk ve içerik

#### G. Kalıcı atölye açılım grafiği — #2, #5, #9, #10

**Bağımlılık:** A–F telemetri/oynatım gözlemleri.

Görevler:

1. #2 bölüm kataloğunun ilk 2–3 bölümü için zorunlu sipariş hedeflerini ve ayrı altınla ekipman alımlarını prototiple; çelişen ikinci ilerleme kataloğu üretme.
2. Bölüm kartı `kalan sipariş hedefi → açılan içerik`, ekipman kartı `altın fiyatı → kalıcı işlev` gösterir; iki koşul karışmaz.
3. Çoklu iş kuyruğunu ancak tek aktif iş akışı anlaşılır olduktan sonra ekle.
4. “Mastery” ayrı XP değil; açılmış iş varyasyonu/bakım bilgisi olarak ifade edilsin.

Kabul ölçütleri:

- Satın alınan düğüm bir daha kilitlenmez veya satılmaz.
- Kilit nedeni kartta görünür ve tek altın fiyatı vardır.
- Tier/ustalık ekranında ikinci kazanılabilir sayaç yoktur.
- Kuyruk kapasitesi kalıcı açılımdır; süreli kiralama değildir.

#### H. Kitap ve bakım içeriği — #4, #11, #12

**Bağımlılık:** G’nin açılım dili.

Görevler:

1. Mevcut Leke Kitabı/Bakım Defteri/Tuzaklar içeriğini tek arama/filtre derinliğinde
   sadeleştir.
2. Bilgiyi iş sırasında kısa `?`, iş dışında ayrıntılı kitap olarak iki katmana ayır.
3. Yeni leke/kumaş tarif erişimi ilgili bölüm açıldığında gelsin; ücretsiz okuma/yardım ilk işten önce hazır olsun. Uygun sipariş tamamlanınca #2 hedefi ve görüldü/temizlendi kaydı güncellenir; ilk başarıya kadar bilgi gizlenmez.

Kabul ölçütleri:

- Kitap ilerleme için zorunlu menü değildir.
- Aynı bakım kuralı iş ekranı ve kitapta aynı veri kaynağından gelir.
- Bilinen/bilinmeyen durumlar kayıtlıdır; açılan bilgi tekrar “yeni” görünmez.

### P3 — Üretim ve yayın

#### I. Gerçek servisler ve yayın sertleştirme — #13

**Bağımlılık:** Ekonomi ve içerik dengesi prototipte onaylı; A–H tamam.

Görevler:

1. Yalnız altın paketleri için Play Billing/StoreKit adaptörü.
2. Yalnız altın ödülü için opt-in rewarded ad adaptörü.
3. Sunucu/mağaza doğrulaması, idempotency, restore/retry ve çevrimdışı davranış.
4. Gerçek cihaz, safe-area, yaşam döngüsü, satın alma iptali ve reklam erken kapatma QA.

Kabul ölçütleri:

- UI satın alma/reklam sonucunu doğrudan vermez; yalnız doğrulanmış callback verir.
- İptal/erken kapatma ödül vermez ve oynanışı kilitlemez.
- Platform ürün kataloğunda can, doz, bilet, çalışan veya ikinci para yoktur.
- Yayın build’inde debug mağaza/reklam pencereleri ve DEV araçları yoktur.

## 12. Ölçüm ve doğrulama planı

Bu belge test sonucu iddia etmez. Prototipten sonra ölçülecekler:

### Anlaşılabilirlik

- İlk oyuncu iş kartında ödülü ve yapılacak işi açıklamasız bulabiliyor mu?
- Üç ana hedefi (`İşler/Atölye/Kitap`) birbirinden ayırabiliyor mu?
- Kalıcı açılım ile altın paketi arasındaki farkı söyleyebiliyor mu?

### Oynanış

- İş alma → ilk doğru etkileşim süresi.
- İş türü başına tamamlanma, bırakma ve geri dönüp bitirme oranı.
- Jest yerine dokunma alternatifinin kullanım ve başarı oranı.
- İlk 10 işte tekrar algısı ve iş kartı seçimi.

### Ekonomi

- İş başına gerçek aktif süre ve altın/dakika.
- İlk anlamlı kalıcı açılıma ulaşma işi/oturum sayısı.
- altın birikme ve harcama dağılımı; negatif/çıkmaz durum.
- Ödüllü reklamı görme, isteyerek başlatma, tamamlama; reklam olmadan ilerleme süresi.

### Teknik

- Arka plan/öldürme/yeniden açmada adım ve ödül tutarlılığı.
- Çift claim, tekrar transaction ve saat değişimi saldırıları.
- 320×568’den tablete TR/EN görsel regresyon.
- 30/60 fps düşük cihazda doğrudan nesne etkileşimi gecikmesi.

## 13. Bilinçli olarak önerilmeyenler

- Referans videoda olabileceği varsayılan hiçbir para, mağaza, çalışan veya oda.
- XP, elmas, su damlası, bilet, enerji veya ikinci spendable kaynak.
- Zorunlu/interstitial reklam; reklamla iş açma; reklam izlemeyene daha düşük temel ödül.
- Doğrudan can, ürün dozu, çalışan, hız veya görev bileti IAP’si.
- Süreli altın kirasını ana ilerleme kapısı yapmak.
- İlk sürümde çevrimdışı kazanç, prestij, sezon, günlük görev, battle pass veya sosyal
  rekabet.
- Dört yeni işi ayrı ekran mimarisi ve ayrı ödül koduyla yapmak.
- Örneklenen videodan görünmeyen mağaza düzeni, yardım fiyatı veya SDK listesini kesinmiş gibi kopyalamak.

## 14. Açık kararlar ve sonraki doğrulama

Video indirme/kimlik doğrulama tamamlandı (§2–5); yeniden erişim beklenen bir engel yok.
Kalan bilinmeyenler: tam mağaza navigasyonu, standart bölüm coin ödülü, reklam sıklığı,
booster ücretleri, motor/SDK listesi ve video sürümü. Bunlar doğrulanmadan referans verisi
olarak sabitlenmez. Güncel mağaza listesi eski videoyla aynı sürüm değildir.

Uygulama öncesi kararlar:

1. **İlk akış:** Sekiz fazı üç sunum grubunda koruyan A prototipi ile 1–3 adımlı kısa işler
   B prototipini karşılaştır. Çamaşırhane bakım bilgisini kaybeden sadeleştirmeyi seçme.
2. **Can:** Ana ekran yükü ve sıfır canda malzemesiz iş erişimi test edilsin. Canı tamamen
   kaldırmak yalnız bir deneme seçeneğidir; onaylanmış değişiklik değildir.
3. **Sarf:** Mevcut altınla doz alımı korunur. Yeni dört küçük işin ilk sürümü sarfsızdır.
   Sınırsız ana bakım malzemesi ayrı ekonomi değişikliği olur, tek para kuralının zorunlu
   sonucu değildir.
4. **Makine:** Süreli kira ile kalıcı ikinci makine satın alımının anlaşılabilirlik/denge
   farkı kıyaslansın. Mevcut kiralar ve satın alınmış haklar göçte korunur.
5. **Ödül:** #15 gerçek aktif süre ve sarf maliyetini hesaplamadan örnek +6/+8 gibi
   tutarlar nihai olmaz. Referans fiyatları bizim altın kurumuza çevrilmez.
6. **Arayüz:** Üç ana hedef, ortak iş kabuğu ve tek rastgele ek talep önce gri kutu
   prototiple doğrulansın; resim yenilemekten önce bilgi hiyerarşisi çözülür.

## 15. Tasarım açısından somut eksikler ve iş maddeleri

Aşağıdaki gözlemler mevcut depo önizlemelerine dayanır; IDE'deki bulunamayan v08/v10
prototiplerine veya güncel cihaz build'ine ait olduğu iddia edilmez.

| Öncelik / kanıt | Eksik veya risk | Yapılacak değişiklik | Kabul ölçütü |
|---|---|---|---|
| P0 — `home-home-unlocked.png` | Devam et, Mağaza ve üç alt hedef ilk ekranda yarışıyor; ortadaki oda büyük ama sıradaki işi anlatmıyor | Tek ana iş kartı ve İşler/Atölye/Kitap; sıradaki iş/ödül kartta | İlk kez gelen kişi 5 sn içinde ne yapacağını ve ödülün nerede olduğunu bulabilsin; ölçüm henüz yok |
| P0 — `design-store.png` | Temizlik ürünü kartlarında TL butonu var; hedef yalnız altın paketleriyle gerçek para alımı | Ürünleri altınla Ürünler'e taşı; yalnız Altın Al'da yerelleştirilmiş gerçek para | TL ile ürün dozu/can satan yeni kart yok; altın ve para etiketleri karışmaz |
| P1 — `design-formula.png` | 8 noktalı ilerleme, tarif şeridi, yüzde çubuğu, büyük talimat kartı ve ürün seçimi aynı anda yük getiriyor | Bakım/Makine/Teslim grubu + aktif mikro adım; ayrıntılı tarif isteğe bağlı açılır | Aktif hedef, nesne ve tek ana eylem 320×568'de kaydırmadan okunur |
| P1 — `design-formula.png` | Üstteki giysi görece küçük; alt bilgi/seçim kartı çalışma alanını baskılıyor | Giysi/leke merkezde daha büyük, 2–3 ürünlü kompakt tepsi; bilinen işte gereksiz öğretim küçülür | Lekedeki değişim etiket okumadan seçilir; dokunma hedefleri korunur |
| P1 — tarifte “10 dk yumuşat” | Tarif anlatımı gerçek uygulama beklemesi gibi algılanabilir | Gerçek geri sayım ile temsili bakım hareketi metnini ayır | Gerçek 10 dk bekleme yoksa süre isteyen görev etiketi gibi sunulmaz |
| P1 — `design-room.png` | Kiralık makine ile kalıcı kapasite aynı alışveriş dilinde | “Kalıcı” ve “30 dk kiralık” açık etiket; kalıcı makine alternatifi ayrıca test | Alım öncesi oyuncu ne kadar süre sahip olacağını söyleyebilir |
| P1 — sonuç/ödemeler | Kabulde ödül, sonuçta kalite/sarf etkisi tek sözleşmeden gelmiyor | Aynı veriyle kart ve fiş: brüt, bonus, kalite etkisi ve varsa net kazanç | #15 hesabı fişteki ödeme ve cüzdan artışıyla tutarlı |
| P1 — yeni dört küçük iş | Her biri ayrı ekran/kuralla yapılırsa karmaşıklık çoğalır | Aynı müşteri kartı, çalışma alanı, askıya alma ve sonuç kabuğu | Dört türde aynı geri/yardım/devam davranışı |
| P2 — koleksiyon ekranları | Uzmanlık bilgisi ilk oynama için ağır | Kısa bağlamsal yardım + tek Kitap; tarif okuma ücretsiz | Oyuncu menü açmadan işi anlayabilir, isteyen ayrıntıya ulaşır |
| P2 — görsel dil | Oda görseli, küçük düz ürün ikonları ve çizgisel giysi farklı ayrıntı/ışık seviyelerinde | Mevcut sıcak stilde tutarlı ikon, gölge, kontur ve aktif durum seti | Düğme/ikon/iş nesnesi aynı durumda aynı anlamı verir; bütün sanat değişmez |

Örnek dokunsal tamamlama dili: çorap çifti bağlanıp ayrı sepete gider; paket kapağı
kapanır ve müşteri etiketi görünür; düğmenin ipliği tamamlanır; ütü bölgesi yumuşar;
leke görünür biçimde solar. Ses/titreşim destek olur, tek geri bildirim değildir.

## 16. Önerilen uygulama sırası

1. **P0:** #2/#5/#15 — tek altın cüzdanı, kalıcı erişim ve sarf ayrımı, ödül tablosu.
2. **P0:** #3/#6/#14 — ortak iş tanımı, tek rastgele müşteri teklifi ve kayıt/göç sözleşmesi.
3. **P1:** Üç ana hedefli gri kutu + mevcut siparişi Bakım/Makine/Teslim olarak gruplayan
   oynanabilir prototip. Bu yeni UI işi mevcut kodu değiştirmeden önce incelenir.
4. **P1:** #8/#14/#18 — dört küçük iş aynı kabukta; makine bitişi bloklamaz; ödül bir kez. Yan iş bölüm hedefiyse bu açıkça tanımlanır, ana teslim hedefinin yerini almaz.
5. **P1:** #4/#16 — bölümle gelen tarif erişimi, ücretsiz demo/kitap, tamamlanan/kalan hedefler.
6. **P2:** #9/#11/#12 — gerçek kapasite, bakım çeşitliliği ve yeni giysi paketleri; ilk
   oturuma bütün kurallar birlikte yüklenmez.
7. **Yayın:** #13 — altın paketleri/altın reklamı ve bildirimler gerçek platformlarda
   test edilir; referansın bilinmeyen SDK'sı taklit edilmez.

Sonuç: Magic Sort'tan alınabilecek güçlü omurga **az fiil, büyük oyun nesnesi, anlaşılır
hedef, kademeli yeni kural ve net tamamlama**dır. Little Laundry'nin kumaş/giysi bakım
kimliği korunarak bu omurga kullanılabilir. Mağaza ve ödüller ise referansı kopyalamak
üzere değil, kullanıcının tek altın ekonomisi ve #15 ölçümleriyle belirlenmelidir.

## 17. Oluşturulan ayrıntılı UI ve tasarım maddeleri

- [#16 — Bölüm haritası, sipariş hedefleri ve görünür ilerleme](https://github.com/mervebyrk/LittleLaundry/issues/16)
- [#17 — İşler/Atölye/Kitap navigasyonu ve mağaza ayrımı](https://github.com/mervebyrk/LittleLaundry/issues/17)
- [#18 — Ortak çalışma ekranı, Bakım → Makine → Teslim](https://github.com/mervebyrk/LittleLaundry/issues/18)
- [#19 — Müşteri kartı, sonuç fişi ve bölüm açılışı](https://github.com/mervebyrk/LittleLaundry/issues/19)
- [#20 — Görsel tutarlılık, dokunsal geri bildirim ve erişilebilirlik](https://github.com/mervebyrk/LittleLaundry/issues/20)

İlerleme kuralları #2, garantili sipariş #3, defter #4, ekonomi #5/#15, kayıt #6 ve
ileri içerik #12 mevcut maddeler güncellenerek karşılanır; tekrar issue açılmadı.
Her yeni maddede iş adımları, bağımlılıklar, kapsam sınırı ve kabul/test matrisi vardır.

## 18. Uygulama ve release çalışma düzeni

Bu rapordaki işler her issue için ayrı `issue/<numara>-<ad>` branch’inde uygulanır.
İlişkili birkaç iş `release/vX.Y.Z` altında toplanır; issue → release → main sırası
izlenir. Yeni branch’lere upstream atanmaz. PR paketi test özeti, bağımlılıklar ve
birleştirme sırası içerir; Git bundle dosyası anlamına gelmez.

İlk sürüm `release/v0.2.0`: #2 → #3 → #6. Sonraki issue branch’i, önceki iş release’e
alındıktan sonra güncel release commitinden açılır. Ayrıntılar ve kontrol listesi:
[Release ve PR çalışma düzeni](../development/release-workflow.md).

Her issue PR'ı açık kalır, base'i hedef release branch'idir ve ne issue PR'ı ne de
release otomatik birleştirilir. Oynanış değişiklikleri yalnız saf testlerle değil,
render edilmiş Godot UI'da gerçek `InputEvent` girdileriyle otomatik baştan sona akış
ve anlamlı ekran görüntüleriyle doğrulanır; bu çalışma manuel test diye sunulmaz.
Backend henüz `GameState`, kayıt ve UI'ya bağlı değilse UI doğrulaması yapılmış sayılmaz.
Bir issue ancak tüm kabul maddeleri bittikten sonra `mervebyrk` kullanıcısına atanır,
gövdesine yapılanlar ve gerçek test sonuçları eklenir ve kapatılır; kalan işi bulunan
issue açık tutulur.
