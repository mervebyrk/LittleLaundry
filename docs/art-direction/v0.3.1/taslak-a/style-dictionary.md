# Little Laundry — Taslak A görsel ve hareket sözlüğü

[Onaylı Taslak A](reference.png), ürün seçiminin portre kompozisyonunu
tanımlar. Solda geri, sağda ücretsiz yardım, ahşap üzerinde büyük giysi ve
altta resimli tepsiyle tek ana eylem bulunur. Altın, bölüm hedefi ve tarif
bilgisi gerektiği bağlamda görünür. Oyun ekranının dili ve durumu Godot
kontrollerinden gelir. [Referans ve aynı seçimde çalışan Godot karesi](reference-and-game.webp).

## Malzeme, tipografi ve ölçek

- Oda sıcak ahşap zemin, lavanta duvar ve sakin pencere ışığı kullanır.
  Bitki ve katlanmış havlu kadrajı tutar. Çalışma nesnesinin konturu ve
  temas gölgesi onu zeminden ayırır. Mevcut oda, masa ve giysi WebP
  varlıkları `assets/art/paper_laundry/` altında yeniden kullanılabilir.
- Sıcak erik kontur, krem kâğıt yüzey ve hafif lif dokusu aynı ailede.
  Giysi, fırça ve şişe kendi yüzey dokularını korur. Gliserinde cam
  gövde, lifli kâğıt etiket ve kısa yumuşak temas gölgesi örnektir.
- Başlıklarda üretim serif ailesi Georgia, Noto Serif ve Times New Roman
  sırasını izler. Açıklama ve dozlarda Nunito kullanılır. İş adı ve sonucu
  başlıkla, kısa ayrıntılar gövde yazısıyla, tekrar veya durum varsa
  simgeyle birlikte verilir.
- `scripts/design_tokens.gd` renk, 48 mantıksal piksel dokunma hedefi,
  kontrol köşesi 16 ve kart köşesi 24 için üretim kaynağıdır. İç boşluklar
  bileşenlere göre 4–16 piksel arasında. Portre bileşenleri dar ekranda
  giysiyi ve ana eylemi ilk görünümde bırakır.

| Rol | Üretim rengi | Kullanım |
|---|---|---|
| Kâğıt | `PAPER #fff1db` | Kart ve açık metin zemini |
| Ana yazı | `INK #56363e` | Başlık, etiket, doz |
| Açıklama | `MUTED #68534f` | Durumun kısa açıklaması |
| Ana eylem | `GREEN_DARK #52633e`, `SAGE_BUTTON #72834b` | Koyu adaçayı genel eylemde, daha açık adaçayı portre tepsisinde |
| Seçim | `SELECTION_PAPER #e6c9da`, `SELECTION_EDGE #a76c9b` | Lavanta zemin, kontur ve onay işareti |
| Altın ve hata | `GOLD #d89d32`, `ERROR_LIGHT #f7e0da` | Altın simgesi veya hata yüzeyi, her ikisinde açıklayıcı metin |
| Masa | `TABLE_WOOD #dfb381`, `TRAY_WOOD #a6714b` | Nesneden daha düşük kontrastlı çalışma yüzeyi ve tepsi |

Düz renk eşlerinde kâğıt üzerinde ana yazı 9,46:1, açıklama 6,42:1.
Kâğıt yazısı genel koyu yeşilde 5,87:1 ve portre tepsisindeki açık
yeşilde 3,72:1. Bu değerler token çiftlerini ölçer. Küçük yazılı yeni
eylemlerde genel koyu yeşili kullan ve gerçek çizimde kontrastı kontrol et.

## Bileşen durumları

| Durum | Örnek |
|---|---|
| Ana ve ikincil eylem | Adaçayı düğme belirgin, geri ve yardım açık kâğıt. Odak konturu klavyeyle görünür. |
| Seçili ürün | Lavanta, ayrı kontur, onay ve okunur doz. |
| Modal | Kâğıt uyarı paneli, çevrilmiş açıklama, tek kapatma veya karar eylemi. |
| Stok yok | Ürünün bittiği kısa başlıkla belirtilir. Paket veya mevcut stok yardım yolu erişilebilir. |
| Kilitli bölüm | Kilit simgesi ve gerçek teslim hedefi. |
| Yetersiz altın | Fiyat görünür, alım pasif, bakiye başlıkta erişilebilir. |
| Başarı | Fişte gerçekleşen tutar, süreklilik için mevcut sipariş eylemi. |

[320×568 Türkçe bileşenler](components-tr.webp) ·
[390×844 İngilizce bileşenler](components-en.webp)

İki panoda sırasıyla ana oda, seçili ürün, uyarı, tükenen stok, kilitli
bölüm, yetersiz altın ve teslim görülür. Godot 4.7.2 macOS/OpenGL ile
`11fcdf2` üretim sahnesi aynı durumlarda render edildi. Durum örnekleri
kontrollü fixture, fiş örneği sürümün gerçek girdi ve ödeme regresyonundan
alınan kayıtlı sonuçtur. [v0.3.1 doğrulama kapsamı](../../../releases/v0.3.1/README.md).

## Kamera, temas ve hareket

Oda genel kadrajı girişte atölyeyi tanıtır. Bakımda oda aynı malzemelerle
yakınlaşır. İş masasında giysi geniş ve sabit okunur. Makine, kurutma,
katlama ve teslim siparişin kendi sahnelerinde görünür.

| Eylem | Hareket ve sonuç |
|---|---|
| Ürün ve bakım | Yaklaşma, temas ve leke açılması. Uygulama varsayılan 0,42 sn, ovalama 0,66 sn. Bakım geçişi yumuşak sinüs eğrisi kullanır. |
| Sepete koyma ve kurutma | Parça gerçek hedefine gider ve yerleşir. Yaklaşık 0,48–0,52 sn, hedefe yaklaşırken yavaşlar. |
| Katlama | Önceki kat korunur, yeni kat kumaşın dış sınırından döner. Normal 0,68 sn, son kat ve yığın 0,96 sn. |
| Hata ve sonuç | Hata 0,32 sn yerel geri bildirim. Sonuçta nesne yerleşir ve fiş modelin kaydettiği altını gösterir. |
| Azaltılmış hareket | Ortam durur, bakımda hareketin okunur anı kısa gösterilir, kat ve nesne sonuç pozuna yerleşir. |

Hareket seçimi leke, kumaş ve tarif adımına bağlı. Leke giysi üzerinde
kendi katmanıdır. Ürün ağzı, fırça kılı ve ütü tabanı kendi temas
noktasını izler. Geçerli girdi modelde tek adımı işler. Animasyon sonucu
gösterir. Modal, geri ve iptal kendi girdi sahipliğini korur. Hareketin
kesilmesi kaydedilmiş dozu veya ödülü ikinci kez işlemez.

Uygulama ve eşleştirilmiş karşılaştırma yöntemi
[Taslak A skill dosyasında](../../../../tools/little-laundry-taslak-a/SKILL.md).
