# Little Laundry · Oyun kuralları ve yapısı

Bu belge oyunun **şu an kodda çalışan** kurallarını tek yerde toplar. Sayılar koddaki sabitlerle aynıdır; bir kural değişince bu belge de güncellenmelidir. Parantez içindeki adlar ilgili sabit ya da fonksiyondur.

Tasarımın ilk hâli `little_laundry_oyun_akisi.docx` belgesindedir. O belgede olup henüz koda girmemiş kurallar en sonda listelenir.

## 1. Oyunun özü

Oyuncu küçük bir çamaşırhane işletir. Her sipariş bir lekeli kıyafetle başlar: leke doğru ürün ve hareketlerle çıkarılır, parçalar hazırlanır, renklerine ayrılır, sırayla yıkanır, kurutulur, katlanır ve teslim edilir. Hatalar canı değil **sipariş kalitesini** düşürür. Kazanılan altınla ürün ve istasyon alınır.

## 2. Sipariş akışı

| # | Adım | Oyuncu ne yapar | Hata sonucu |
|---|---|---|---|
| 1 | Leke formülü | 1. ürünü seçip uygular, 1. hareketi yapar, 2. ürünü uygular, 2. hareketi (gerekirse birkaç kez) yapar | Yanlış ürün: −5 kalite ve 1 doz boşa gider. Yanlış hareket: −8 kalite |
| 2 | Hazırla | Cepleri boşaltır, düğme/fermuarı kapatır ya da etiketi okur, sonra ters çevirir | Hata yok |
| 3 | Renklerine ayır | Her parçayı Beyazlar / Renkliler / Koyular sepetine koyar (sürükle veya dokun) | Yanlış sepet: −12 kalite |
| 4 | Sırayla yıka | Sepetleri açıktan koyuya seçer ve programı seçer | Yanlış sıra: −15. Yanlış program: −18 |
| 5 | Kurut | Parçayı ipe asar ya da düz serer (yalnız yün kazak düz serilir) | −10 kalite |
| 6 | Katla | Kıyafet üzerinde ok yönünde kaydırır ya da düğmeye dokunur | Yanlış yön: −5 kalite |
| 7 | Teslim | Fişi görür, yeni siparişe geçer | — |

- Her ürün uygulaması 1 doz harcar; hareketler doz harcamaz. Kahvede son hareket 3 kez, çim, yağ ve çamurda 2 kez tekrarlanır.
- Yıkama programı sepete göre sabittir: Beyazlar **Normal**, Renkliler ve Koyular **Hassas** (`WASH_PROGRAMS`).
- `?` düğmesi yöntemi ve nedenini açıklar. **Yardım almak kaliteyi düşürmez.** Aynı kararda her hata ipucunu bir kademe netleştirir (ipucu → yönlendirme → cevap).

## 3. Kalite, ödeme ve can

- Her sipariş 100 kaliteyle başlar.
- **Teslimde kalite 60'ın altındaysa** (`BAD_DELIVERY_THRESHOLD`) sipariş reddedilir: ödeme yok, 1 can gider, aynı sipariş baştan hazırlanır ve dozlar yeniden harcanır.
- **Ödeme:** `60 × kalite / 100` (yuvarlanır). Kusursuz (100) siparişe +10 bahşiş eklenir, yani en fazla 70 altın.
- **Can:** en fazla 5. Eksikse her 30 dakikada 1 can ücretsiz yenilenir. Can 0 iken yeni sipariş başlamaz.
- Can yalnız reddedilen teslimatta gider; ekrandaki yanlış dokunuşlar can götürmez.

## 4. Aşamalar ve kademeli öğretim

Aşama, tamamlanan sipariş sayısına göre belirlenir (`progression_rules.gd`).

| Aşama | Tamamlanan sipariş | Parça / yük | Ürün seçeneği | Yük başına yıkama | Açılanlar |
|---|---|---|---|---|---|
| İlk Gün · Rehberli | 0 | 1 / 1 | 3 | 15 sn | Leke çözülünce Atlas |
| Temel Bakım | 1 | 3 / 2 | 6 | 45 sn | Temizlik Dolabı |
| Çamaşırhane Yönetimi | 2 | 5 / 3 | 10 | 90 sn | Çamaşır Odası, hızlı bakım işleri |
| Ustalık | 3+ | 5 / 3 | 10 | 5 dk | Mağaza, can reklamı teklifi, tüm ürün kataloğu |

- **İlk sipariş rehberlidir:** doğru ürün ve hareket baştan gösterilir. Atlas'a kaydedilmiş lekelerde de cevap doğrudan görünür.
- **Öğrenme hızlandırması:** ilk üç siparişte makine hızlandırılmış çalışır ve ekranda "normalde 5 dk" etiketi görünür (`LEARNING_WASH_SECONDS`).
- **Leke sırası:** her sipariş sıradaki lekeyle gelir: kahve, kırmızı şarap, çim, yağ, mürekkep, çamur, ter sarısı, pas; sonra başa döner.

## 5. Yıkama ve makineler

- Bir yük 5 dakika yıkanır (`WASH_DURATION_SECONDS`). Öğrenme aşamalarındaki kısa süreler bölüm 4'te.
- Süre gerçek zaman damgasıyla tutulur; oyun kapalıyken de ilerler.
- Başta 1 makine vardır, yükler sırayla yıkanır. Ek makineler yükleri aynı anda yıkar.
- Tüm yükler bitince oyun kendiliğinden kurutmaya geçer.

## 6. Hızlı bakım (yan işler)

- Çamaşırhane Yönetimi aşamasından itibaren açılır ve yalnız bir makine çalışırken alınabilir.
- Başka bir müşterinin lekeli parçası aynı iki ürün + iki hareket kuralıyla temizlenir. Doz harcar; tamamlanınca **+12 altın** verir.
- Yanlış seçim ana siparişin kalitesini etkilemez, yalnız doz harcar.
- Sipariş başına kapasite: `max(2, askı + katlama rafı − 1)`. Başlangıçta 2'dir, her yeni askı ya da raf +1 ekler.
- Açık bir yan iş varken yıkama bitse de kurutmaya geçilmez; yan iş bitirilmeli ya da bırakılmalıdır.

## 7. Ekonomi

Oyuncu 12 altın ve her üründen 1 paketle başlar. Bir üründen rafta **en fazla 2 paket** bulunur.

| Ürün | Paket fiyatı (altın) | Doz / paket |
|---|---:|---:|
| Limon | 8 | 2 |
| Tuz | 10 | 6 |
| Sirke | 15 | 5 |
| Karbonat | 15 | 5 |
| Talk pudrası | 18 | 5 |
| Sıvı sabun | 20 | 6 |
| Tıbbi alkol | 25 | 4 |
| Safra sabunu | 28 | 6 |
| Gliserin | 30 | 4 |
| Oksijenli ağartıcı | 35 | 5 |

| İstasyon | Başlangıç → üst sınır | Yükseltme bedeli (altın) | Etkisi |
|---|---|---|---|
| Çamaşır makinesi | 1 → 3 | 300, 900 | Aynı anda bir yük daha |
| Askı alanı | 2 → 6 | 120, 220, 360, 520 | Siparişte +1 hızlı bakım işi |
| Katlama rafı | 1 → 4 | 180, 360, 700 | Siparişte +1 hızlı bakım işi |

## 8. Ürün bitince

Gerekli ürün bittiğinde oyuncuya şu seçenekler sırayla sunulur:

1. **Altınla paket al** (Dolap fiyatı). Her zaman görünür; altın yetmiyorsa pasif olur.
2. **Reklam izle · 1 doz.** Günde **3 kez** kullanılabilir (`PRODUCT_AD_DAILY_LIMIT`). Sayaç cihazın yerel gününe göre gece yarısı sıfırlanır.
3. Günlük reklam hakkı bitince **Mağazaya git** düğmesi çıkar. Mağaza eksik ürün en üstte olacak şekilde açılır ve o andan sonra, 3 sipariş tamamlanmamış olsa bile açık kalır.

- Kalan hak sayısı ve "günde 3 kez" kuralı **oyuncuya gösterilmez**; reklam düğmesi hak bitince yerini mağaza düğmesine bırakır.
- Reklam sağlayıcısı olmayan bir sürümde reklam düğmesinin yerine, altın yetmiyorsa "Ücretsiz yardım · 1 doz" çıkar. Aynı günlük 3 hakkı kullanır.
- Haklar ertesi gün yenilendiği için stok bitmesi kalıcı kilit oluşturmaz.

## 9. Reklamlar

| Reklam | Ne zaman görünür | Ödül | Sınır |
|---|---|---|---|
| Ürün reklamı | Gerekli ürünün stoğu 0 iken leke ekranında | 1 doz | Günde 3 |
| Can reklamı | Eksik can varken teslim ekranında; Ustalık aşamasında Odada da | +1 can | Sipariş başına 1, iki can reklamı arasında 10 dk |

- Ödül yalnız reklam sonuna kadar izlenirse verilir; erken kapatılırsa verilmez.
- Zorunlu ya da geçiş reklamı yoktur.

## 10. Mağaza (gerçek para)

Tüm mağaza ürünleri tüketilebilir (consumable) ürünlerdir.

| Kimlik | İçerik | Satılmadığı durum |
|---|---|---|
| `gold_250` | 250 altın | — |
| `gold_700` | 700 altın | — |
| `lives_full` | Canları 5'e tamamlar | Canlar zaten doluyken |
| `starter_bundle` | 300 altın + 5 can | — |
| `shelf_<ürün>` (10 adet) | O ürünün rafını tamamen doldurur | Raf zaten doluyken |

- Mağaza Ustalık aşamasında (3 tamamlanmış sipariş) ana ekranda açılır. Daha önce açılabilmesinin tek yolu bölüm 8'deki yönlendirmedir.
- Mağaza bölümleri: Temizlik ürünleri (oyuncunun karşılaştığı ürünler; Ustalık aşamasında hepsi), Altın, Can ve paketler.
- Fiyatlar şimdilik yer tutucudur (`MOCK_PRICES`). Gerçek fiyatlar App Store / Google Play'den gelecek.

## 11. Bildirimler

- Oyuncu oyundan çıkarken iki hatırlatma planlanır, oyuna dönünce iptal edilir:
  - **Yıkama:** tüm yükler başlatıldıysa son makine bitince "Çamaşırlar hazır"; başlatılmamış yük varsa ilk makine boşalınca "Makine boşaldı".
  - **Canlar:** eksik can varsa 5 can dolduğunda "Canların doldu".
- Oyuncu yalnız **bildirim almak isteyip istemediğini** seçer (Ayarlar → Bildirimler → Bildirim al). Başka bildirim ayarı ya da açıklaması gösterilmez.

## 12. Ayarlar

- **Dil:** Türkçe / English. İlk açılışta cihaz dili Türkçeyse Türkçe, değilse İngilizce seçilir.
- **Ses efektleri** ve **Titreşim:** açık/kapalı.
- **Bildirimler:** açık/kapalı.
- İlerleme sıfırlama **yoktur**.
- Ayarlar ilerlemeden ayrı bir dosyada tutulur (`user://settings.cfg`).

## 13. Dil desteği

- Kaynak dil Türkçedir: koddaki her görünür metin Türkçe yazılır ve `tr("...")` içine alınır.
- İngilizce karşılıklar `scripts/locale_en.gd` içindedir; anahtar Türkçe metnin kendisidir.
- Yeni bir metin eklenince İngilizcesi de bu dosyaya eklenmelidir. `%s` ve `%d` yer tutucuları aynı sırada kalmalıdır.
- Testler şunları denetler:
  - koddaki her `tr()` metninin İngilizcesi var,
  - yer tutucular iki dilde eşleşiyor,
  - sözlükte kullanılmayan girdi yok,
  - İngilizce ekranlarda Türkçe metin kalmıyor.
- Geliştirici alanı çevrilmez, yalnız Türkçedir.

## 14. Geliştirici alanı (dev)

Yalnız geliştirme sürümlerinde (editörden çalıştırma, debug export) üst çubukta **DEV** düğmesi görünür. Yayın (release) sürümünde düğme ve alan hiç yoktur (`OS.is_debug_build()`).

| Bölüm | İçerik |
|---|---|
| Altın | +100 / +1000 / +10000 ya da istenen miktar (eksi değer altın düşer) |
| Güçlendirmeler | **Hızlı yıkama** (yeni başlayan her yük 5 sn), **Reklamları atla** (test reklamı beklenmeden ödül), **Sınırsız can**, **Ürünler bitmez** |
| Hızlı işlemler | Canları doldur, Tüm rafları doldur, Yıkamayı bitir, Reklam haklarını yenile, İstasyonlar en üstte, Tüm lekeleri aç |
| Aşamaya atla | Seçilen aşamada yeni sipariş başlatır (açık sipariş silinir). Öğrenme hızlandırmasını ve açılan alanları denemek için |
| Durum | Tamamlanan sipariş, aşama, bugünkü reklam hakkı, mağazanın açık olup olmadığı |
| Bildirimler (test) | Bekleyen ve gösterilmiş test bildirimleri; "Şimdi planla" düğmesi oyundan çıkmayı taklit eder |
| Kayıt | İlerlemeyi sıfırla (iki kez dokunarak onaylanır) |

- Güçlendirmeler bu cihazda saklanır, oyuncu kaydına yazılmaz.
- "Siparişe dön" düğmesi doğrudan açık siparişe götürür.

## 15. Kayıt dosyaları

| Dosya | İçerik |
|---|---|
| `user://little_laundry_save.json` | Oyun ilerlemesi: altın, stok, canlar, açık sipariş, istasyonlar, reklam hakkı, işlenmiş satın almalar |
| `user://settings.cfg` | Dil, ses, titreşim, bildirim ve dev güçlendirmeleri |
| `user://mock_notifications.json` | Test modunda planlanmış bildirimler |

macOS'ta `user://` klasörü: `~/Library/Application Support/Godot/app_userdata/Little Laundry/`.

## 16. Test modu (mock) ve gerçek entegrasyon

Mağaza, ödüllü reklam ve bildirimler şimdilik **test modunda** çalışır: satın alma onay penceresi gerçek ödeme almaz, reklam 3 saniyelik örnektir, bildirimler telefona düşmez. Oyun kuralları gerçek sağlayıcılar bağlandığında değişmez. Hangi eklentinin hangi çağrıyla bağlanacağı `docs/economy-and-liveops.md` belgesindedir.

## 17. Kod haritası

| Dosya | Sorumluluk |
|---|---|
| `scripts/game_state.gd` | Sipariş akışı, kalite, stok, can, reklam hakları, satın alma ödülleri |
| `scripts/economy_rules.gd` | Ekonomi sabitleri, mağaza kataloğu, günlük reklam sınırı |
| `scripts/progression_rules.gd` | Aşamalar, açılan alanlar, öğrenme yıkama süreleri |
| `scripts/wash_queue.gd` | Zaman damgalı makine işleri |
| `scripts/care_hints.gd` | Öğretici ipucu metinleri |
| `scripts/monetization_service.gd` | Mağaza ve reklam (test modu + gerçek sağlayıcı bağlantı noktası) |
| `scripts/notification_service.gd` | Bildirim planlama (test modu) |
| `scripts/app_settings.gd` | Ayarlar dosyası |
| `scripts/localization.gd`, `scripts/locale_en.gd` | Dil altyapısı ve İngilizce metinler |
| `scripts/dev_tools.gd` | Geliştirici alanı işlemleri |
| `scripts/save_data.gd` | Kayıt okuma/yazma |
| `scripts/main.gd` | Tüm ekranlar ve arayüz |
| `tools/run_tests.gd` | Otomatik testler |

## 18. Tasarım belgesinde olup henüz kodda olmayanlar

- Parça başına ödeme (temiz 10, leke tamamen çıktı 20, izi kaldı 15, çıkmadı 10). Şu an ödeme yalnız kaliteye bağlı ve sipariş büyüklüğünden bağımsız.
- Kısmi leke sonucu (%50–99 iz kalır) ve "Tekrar yıka" ekranı.
- Tutmayan karışımlar (sirke + karbonat, sıcak su + kahve/şarap) ve kumaş kısıtları (ipek/yünde alkol veya limon).
- Hassas parçalar için file torba, Leke çekmecesi (raf sınırını 3 pakete çıkarır), Hisset ekranı, Bakım Defteri.
- Lekeli parça sipariş sepetinde yer almıyor; ayrılan ve yıkanan parçalar her zaman aynı 5 kıyafet.
