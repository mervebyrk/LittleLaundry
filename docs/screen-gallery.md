# Güncel ekran galerisi

Yeni `Yaşayan Sakin Atölye` yol haritasının görsel referansları [konsept örnekleri](concepts/README.md) altında tutulur. Aşama 2 başladı: ana ekran çalışan Godot bileşenlerine ve ortam hareketlerine taşındı; aşağıdaki diğer ekranlar sırayla yenilenecek.

| Yenilenen alan | Çalışan önizleme |
| --- | --- |
| İlk giriş · telefon 390×844 | [Ana ekran](previews/home-home.png) |
| Küçük telefon 320×568 | [Kompakt ana ekran](previews/home-approved-small.png) |
| Yatay telefon 844×390 | [Kompakt yatay ana ekran](previews/home-approved-phone-landscape.png) |
| Alanlar açıldığında | [Devam ekranı](previews/home-home-unlocked.png) |
| Kedi minderi ekipmanı açıkken | [Ekipmanlı ana ekran](previews/home-approved-equipped.png) |
| Makine çalışırken | [Yıkama durumu](previews/home-approved-washing.png) |
| Dikey tablet 768×1024 | [Tablet ana ekranı](previews/home-approved-tablet.png) |
| Yatay tablet 1366×768 | [Yatay ana ekran](previews/home-approved-landscape.png) |
| Bitki ve makine ortam hareketi | [Yaşayan atölye GIF](previews/home-ambient.gif) |

Ana ekran artık onaylanan ilk görseli doğrudan hedefler: oda tam ekran arka plandır; başlık, görev ve alan kartları aynı sıcak yırtık-kâğıt dilini kullanır. Telefon için 9:16, yatay ekran için 4:3 oda kaynağı otomatik seçilir. Makine, masa, bitki ve isteğe bağlı kedi minderi ayrı alfa katmanlarıdır. Hareketli nesneler sabit bir kutu yüzdesine değil, arka plan görselinin gerçek zemin çizgisine bağlanır; görev kartının yüksekliği değiştiğinde havada kalmazlar. `DEV` sekmesi varsayılan oyuncu/debug açılışında kapalıdır ve yalnız açıkça etkinleştirilen geliştirici önizlemesinde gösterilir.

Aşağıdaki ana oyun ve meta ekranları mevcut geçiş taban çizgisidir. Statik taslak değil, çalışan Godot ekranlarının 390×844 görüntüleridir; yeni diorama dili bu ekranlara Aşama 3 ve 4'te taşınacaktır.

| Alan | Önizleme |
| --- | --- |
| Kumaşı dokunsal testlerle tanıma | [Hisset](previews/design-feel.png) |
| Leke ve ürün seçimi (rehberli ilk sipariş, tarif şeridiyle) | [Lekeyi çıkar](previews/design-formula.png) |
| Hiç temizlenmemiş leke: tarif şeridi ve oynat düğmesi | [Yeni leke](previews/design-new-stain.png) |
| Yeni lekede kendiliğinden açılan tarif canlandırması | [Tarif gösterimi](previews/design-recipe-film.png) |
| Leke ekranından açılan numaralı, ikonlu tarif sayfası | [Leke Kitabı sayfası](previews/design-book-page.png) |
| Yanlış ürün / yanlış kurutma kuralını ilk karşılaşmada anlatan kart | [Canını koru](previews/design-rule-card.png) |
| Renge göre ayırma | [Sepetler](previews/design-sort.png) |
| Yıkama programı | [Makine](previews/design-program.png) |
| Kurutma | [Kurut](previews/design-dry.png) |
| Katlama | [Katla](previews/design-fold.png) |
| Ödeme | [Teslim fişi](previews/design-receipt.png) |
| Temizlik ürünleri | [Dolap](previews/design-closet.png) · [Ürün detayı](previews/design-product-detail.png) |
| Tarifler | [Leke listesi](previews/design-atlas.png) · [Leke detayı](previews/design-stain-detail.png) |
| Kumaş kuralları | [Bakım Defteri](previews/design-cards.png) · [Kart detayı](previews/design-care-detail.png) |
| Can ve yüzde götüren hatalar | [Tuzaklar](previews/design-traps.png) |
| Çamaşırhane | [İstasyonlar](previews/design-room.png) · [Ekipman](previews/design-equipment.png) |
| Satın almalar | [Mağaza](previews/design-store.png) |

Mağaza, reklam ve bildirimler test sağlayıcılarını kullanmaya devam eder; gerçek ödeme entegrasyonu yoktur.

Galeriyi yeniden üretme (`g` yerine istenen önek; çoklu ekranda dosya adı `<önek>-<ekran>.png` olur):

```sh
tools/run_game.sh --script tools/capture_ui.gd -- --output=/tmp/g.png --size=390x844 \
  --screen=feel,formula,sort,program,dry,fold,receipt,closet,product-detail,atlas,stain-detail,cards,care-detail,room,equipment,store,newstain,demo@3.9,book-new,rule-product,traps
```

`demo@3.9` tarif canlandırmasını 3,9. saniyede örnekler; `demo=ink:silk@6` gibi belirli bir leke türü de seçilebilir. `rule-product` ve `rule-dry` kural kartlarını, `life-lost` can gidince sallanan kalp sayacını gösterir. Diğer ekranlarda kural kartları önceden okunmuş sayılır ve tarif canlandırması kendiliğinden açılmaz.

Referanstaki “Tekrar yıka” ekranı güncel teslimat kurallarıyla çeliştiğinden eklenmedi. Hava olayı, köpük mini oyunu ve henüz oyunda bulunmayan kıyafet türleri, yalnız ekran çizimi değil yeni oynanış gerektirir; bu revizyonun tamamlanmış ekranları olarak sunulmaz.

Vektörleri yeniden üretme: `python3 tools/export_reference_art.py`. `drying.svg` ve `folding.svg` elle düzenlenen tamamlayıcı vektörlerdir, dışa aktarım tarafından değiştirilmez. Orijinal HTML/PDF ve eski bitmap seti korunur.

## Oyun içi istasyonlar

Aşağıdaki görüntüler ekipmanlar satın alınmış, istasyon kapasiteleri yükseltilmiş durumları gösterir.

| Alan | Yeni önizleme |
| --- | --- |
| Lamba, çekmece ve minderli bakım masası | [Bakım alanı](previews/stations-station-care.png) |
| Sabit makine ve kalan süreleri görünen iki kiralık makine; ikisi çalışıyor, biri boş | [Yıkama alanı](previews/stations-station-wash.png) |
| Altı askı yeri ve tamamlanan parçalar | [Kurutma alanı](previews/stations-station-dry.png) |
| Dört raf gözü ve katlama masası | [Katlama alanı](previews/stations-station-fold.png) |

Bu görünümler `tools/capture_ui.gd` içindeki `station-care,station-wash,station-dry,station-fold` seçenekleriyle, oyuncu kaydına dokunmayan önizleme durumlarından üretilir.
