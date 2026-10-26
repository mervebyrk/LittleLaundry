# Little Laundry — mobil oyun akışı v04

**Durum: Uygulandı (27 Ekim 2026).** Kullanıcı onayı: “evet bunu uygula, ayrıca ürünleri de bu şekilde yenile”.

[Tıklanabilir prototip](mobile-game-flow.html) · [Dört ekranı karşılaştır](previews/mobile-flow-board.png)

Bu yön, bağımsız 3B oda maketi yerine dokunulabilir, sıcak pastel bir mobil oyun arayüzüdür. Onaylı ürün renderları ve kıyafet görseli ekranların içinde kullanılır. Kartların gölgeleri ve basılma hareketleri derinlik hissi verir.

## HTML prototip görselleri

- [Ana ekran](previews/mobile-home.png): aktif sipariş, tek devam eylemi, alt gezinme.
- [Leke bakımı](previews/mobile-care.png): büyük kıyafet, kıyafete bağlı leke işareti, mevcut bakım adımı.
- [Ürün seçimi](previews/mobile-picker.png): bakım bağlamı korunarak açılan alt panel; stok, uygunluk ve seçim bilgisi.
- [Adım sonucu](previews/mobile-result.png): kullanılan doz, kalite ve bir sonraki bakım adımı.
- [Dolap](previews/mobile-closet.png): ürünler ve kalan stok.

## HTML prototip etkileşimi

Devam et → gliserin seç/uygula → yumuşat → sonuç → sıvı sabun seç/uygula → tamponla ×3 → bakım sonucu. Yanlış ürün stok düşürmez. Uygulama tek doz tüketir; seçim bilgisi kalan dozu doğru gösterir. Kitap ve Dolap sekmeleri açılır; geri dönüş mevcut sipariş adımını korur. Bu prototip gerçek oyuncu kaydını veya zamanlayıcılarını değiştirmez.

Ekranlar 220 ms geçiş, alt panel 200–220 ms açılma/kapanma, düğmeler basılma geri bildirimi kullanır. `prefers-reduced-motion` hareketleri kapatır. Ana dokunma hedefleri 48 px ve üzeridir. Renk yanında metin ve durum da gösterilir.

## HTML prototip doğrulaması

Yerel WebKit'te gerçek DOM üzerinde ana ekrandan bakıma geçiş, yanlış ürünün engellenmesi, doğru doz tüketimi, sıralı bakım hareketleri ve üç tampon gerekliliği doğrulandı. Beş ekranın görselleri alındı; her ekran yakalanmadan önce görsellerin yüklendiği kontrol edilir. JavaScript sözdizimi ve `git diff --check` geçti.

macOS üzerinde tekrar üretim:

```sh
swiftc -module-cache-path /tmp/laundry-swift-cache tools/capture_mobile_prototype.swift -o /tmp/capture-laundry-mobile
/tmp/capture-laundry-mobile "$PWD/docs/design-v04/mobile-game-flow.html" "$PWD/docs/design-v04/previews"
```

Yakalama aracı yalnızca fotoğraflar için geçiş animasyonlarını kapatır; etkileşimli HTML'de hareketler aktiftir. PNG'ler 390 × 844 boyutundadır. Geniş ekranlarda HTML bir telefon çerçevesi içinde gösterilir.

## Godot runtime durumu

Uygulama `scripts/main.gd` içindeki gerçek oyun akışına taşındı: evde tek aktif sipariş/devam eylemi, bakımda kıyafet–leke–kumaş bağlamı ve ürün seçim alt paneli çalışır. Alt panel gerçek stok/ürün seçimini gösterir, bir dozu yalnızca **Uygula** ile harcar ve arka plandaki kıyafeti görünür bırakır; geri/zemin dokunuşu paneli kapatır. Sıralı tarif, kumaş tanıma, sort/yıka/kurut/katla/teslim, ekonomi, kayıtlar, can kuralı penceresi ve yerelleştirme korunur. İlk kahve akışı gerçek tarifte `Gliserin → 10 dk yumuşat → Sıvı sabun → Tamponla ×3` olarak kalır.

Dolap, ürün detayı ve mağaza kartları katalogdaki şeffaf `assets/art/products_3d/<id>.png` renderlarını daha büyük, yumuşak kart zeminlerinde gösterir; stok ve satın alma/uygulama durumu eyleme yakındır. 3B inceleyici isteğe bağlıdır; ana ürün görünümü değildir. Reddedilen `room-v01` 3B oda tasarımı runtime'a eklenmemiştir.

### Gerçek oyun ekranları

- [Ana ekran](../previews/v04-runtime-home.png)
- [Bakım](../previews/v04-runtime-products.png)
- [Ürün seçim paneli](../previews/v04-runtime-product-picker.png)
- [Bakım sonucu](../previews/v04-runtime-care-result.png)
- [Dolap](../previews/v04-runtime-closet.png)
- [Ürün detayı](../previews/v04-runtime-product-detail.png)
- [Mağaza](../previews/v04-runtime-store.png)

Bu görüntüler Godot 4.6.3/OpenGL ile gerçek oyundan alındı. `preview_mode` oyuncu kaydını değiştirmez. TR/EN ve 320×568, 390×844, 844×390 yerleşimleri kontrol edildi. Ürün listesi ve bakım seçenekleri gerektiğinde kayar; panelin Uygula düğmesi sabit kalır. Geri eylemi önce paneli kapatır. Hareket azaltma ayarı geçişleri kapatır.

Ürün paneli `scripts/product_choice_sheet.gd` içindedir; stok ve tarif kuralları GameState tarafından yönetilir. HTML prototipinin basitleştirilmiş yanlış ürün engeli oyuna taşınmadı: mevcut öğretici ve yanlış ürün sonuçları korunur. Seçim doz harcamaz; uygulama tek doz harcar. Bakım sonucu gerçek sipariş kalitesini gösterir.

### Oyun doğrulaması

- `tools/run_tests.gd`: 37 kontrol geçti; oynanış, kayıt, ekonomi, tarif ve yerleşim kapsamı.
- `tools/test_product_integration.gd`: on ürünün render/GLB ve gerçek detay ekranı entegrasyonu geçti.
- `tools/test_mobile_ui.gd`: iki dilde küçük/dikey/yatay ekran, sabit panel eylemi, geri dönüş, tek doz, hareket kilidi ve azaltılmış hareket kontrolleri geçti.

Doğrulama masaüstü Godot üzerinde yapıldı; fiziksel mobil cihaz performans ölçümü bu çalışmaya dahil değildir. [Uygulama onayı](APPROVED.md).
