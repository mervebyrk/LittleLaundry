# Kullanıcının seçtiği çizim dili — #67 çalışma paketi

**Güncel üretim sözlüğü** [Taslak A](../v0.3.1/taslak-a/style-dictionary.md). Bu dosya v0.3.0 öncesindeki başvuru ve karar kaydını tutar.

**Onaylı:** kullanıcı eklediği görseli esas referans olarak doğruladı. Önceki S1/S2 etiket eşleştirmesi hatalıydı; seçilmiş görsel etiketten üstündür.
**Onay bekleyen:** kamera, hareket sunumu ve bileşen örnekleri. Bunlar üretime
alınmadı; #67/PR #113 açık kalır. Bu belge #68/#89 uygulamasının girdisidir.

[Onaylı görsel referans](approved-style/user-selected-reference.png),
[kamera ve hareket örnekleri](review-next/index.html).
Referans yerleşik imagegen konseptidir; ekran görüntüsü veya Blender modeli değildir.
Yoğun boyalı/gerçekçi diğer görseller ve Blender havlu A/B denemeleri seçilmiş sayılmaz.

## Ortak çizim dili

- Kullanıcının seçtiği görseldeki belirgin sıcak/erik konturlar korunur.
- Renk alanları çoğunlukla düz, gölge sınırlı ve okunurdur; hafif kâğıt ve suluboya dokusu vardır. Yoğun fırça kabartması ve gerçekçi3D hacim buna eklenmez.
- Lavanta duvar, sıcak ahşap, krem giysi ve adaçayı vurguları aynı ailede kalır. Giysi ve araç da oda gibi çizilmiş görünür.
- Leke ve dokunulabilir alanlar nettir. Dekor görev nesnesini örtmez.
- UI'nın resimli karakteri korunur; üretimde metin ve sayaçlar yine gerçek, çevrilebilir Godot düğümleridir. Konsept resmi doğrudan çalışan ekran sayılmaz.

## Palet ve metin rolleri

Mevcut `scripts/design_tokens.gd` temel alınır; [tokens.json](tokens.json) bu aşamada
öneri haritasıdır. Seçilen referanstaki fırça renkleri piksel bazında zorunlu palet değildir.

| Rol | Mevcut sabit | Kullanım |
|---|---|---|
| Ana metin | INK #463a57 | Görev, düğme ve durum metni |
| Okuma yüzeyi | PAPER #fff9ef | Metin arkasında sakin, açık yüzey |
| Ana eylem | GREEN_DARK #3f6f59 | PAPER etiketle bir adet belirgin eylem |
| Yardımcı metin | MUTED #716679 | Açıklama; yalnız düşük opaklıkla gizlenmez |
| Odak/seçim | PLUM #624c71 / CARD | Kontur, işaret ve metinle birlikte |
| Altın/bekleme | GOLD / HONEY_LIGHT | Sembol ve INK metin; açık altın küçük metin rengi değil |
| Sorun bildirimi | RED / ERROR_LIGHT | Simge ve açıklama; nedenini renk tek başına anlatmaz |

Önceki hesapta PAPER üstünde INK10.01:1, MUTED5.17:1; GREEN_DARK üstünde
PAPER5.52:1 çıktı. Dokulu/yarı saydam final yüzeylerde yeniden ölçülür.
Mevcut Nunito gövde için korunabilir; referansın resimli başlık tipografisi henüz
üretim fontu onayı değildir. Yeni font eklemek ayrı bileşen incelemesine tabidir.
Boşluk ritmi4/8/12/16/24/32, dokunma hedefi en az48 mantıksal px başlangıç sözleşmesi.

## Bileşen ve durum sözlüğü — uygulama önerisi

| Bileşen/durum | Görünür işaret | Eylem / sahiplik |
|---|---|---|
| Ana düğme | Koyu yeşil, açık etiket, sade boyalı kenar | Tek belirgin görev; model uygunluğu belirler |
| Basılı | Kısa ton/gölge değişimi | Fiziksel sıçrama zorunlu değil; yeni oyun işlemi üretmez |
| Klavye odağı | Açıkça görünen erik kontur | Hover olmadan da görünür |
| Pasif | Neden metni ve simge; okunabilir etiket | Tıklama oyunu değiştirmez; yalnız gri/soluk renk yeterli değil |
| Seçili kart | Kontur + işaret + metin | Renk dışı bilgi; tekrar seçim ayrı ödül/harcama değil |
| Bilgi kartı | Kâğıt yüzey, az doku, tek başlık | Uzun metin büyüyebilir; kart içeriği kesilmez |
| Modal | Bir karar, görünür geri/iptal, sakince ayrılan zemin | Girdi tek modalda; eski sahnenin olayı tekrar işlenmez |
| Kilitli içerik | Kilit ve gerçek içerik hedefi | Altın/reklam/IAP ile hedef atlama teklifi yok |
| Stok yok | Ürün/doz simgesi ve eksik doz açıklaması | Mevcut malzeme planı/ücretsiz kurtarma yoluna bağlanır |
| Yetersiz altın | Gerçek eksik tutar ve neden | Sessiz satın alma veya para harcamadan ilerlemeyi kapatma yok |
| Başarı | Gerçek nesne sonucu ve kaydedilmiş kazanç | Fiş yalnız gerçekleşmiş model sonucunu gösterir |

Bunlar final Theme/scene değildir; görsel bileşen örnekleri ve TR/EN kontrolü
#67'nin kalan teslimidir. Doküman tablosu çalışan arayüz testi yerine geçmez.

## Kamera — kullanıcının belirlediği akış

Önce atölyenin genel kadrajı görünür. Giysi bakımı gerektiğinde ilgili giysi için bakım kadrajına geçilir. Bakım sırasında kamera sabittir; sonra mevcut siparişin atölye/istasyon akışına dönülür. Makine, kurutma ve teslim atlanmaz.

Önceki kamera çizimi yanlış görsel referansı kullandığı için geçersizdir. Bu akış yeni onaylı referansla tekrar çizilecek; yeni örneğin kendisi henüz onaylanmadı.

## Hareket — leke, kumaş/varyant ve tarif adımı

[Mevcut katalog eşlemesi](review-next/recipe-motion-map.md):12 varyant,10 eylem. Tek bir fırçalama animasyonu bütün lekelere uygulanmaz. Kahvede tamponlama; pamuklu yağda serpiştirme/ovma, yünlü yağda serpiştirme/tamponlama; çamurlu kotta fırçalama/macun uygulama gibi mevcut adımlar ayrılır. Tarif veya ekonomik sonuç değiştirilmez.

Fırça yalnız uygun tarif adımında kullanılır. Ahşap sırt yukarıda, kıllar altta kumaşta ve sap temas yüzeyinden yukarıdadır. Önceki ters fırça ve kahvede fırçalama örneği geçersizdir.

Normal sunumun yolu ve süresi eyleme göre tasarlanır; azaltılmış harekette aynı model sonucu sabit araç/lokal geçişle anlatılır. Önceki660/140 ms bütün eylemlere kabul edilmiş süre değildir.

Girdi → modelin kabul ettiği tek işlem → kayıtlı durum → görsel sonuç sırası esastır. Animation callback'i adım/doz/altın kaynağı olamaz. Geri/iptal görseli durdurabilir, kaydedilmiş ilerlemeyi geri sarmaz.

## Üretim ve varlık ayrımı

| Katman | Çıktı / kural |
|---|---|
| Oda/atmosfer | Düşük dikkatli ayrı arka plan; mevcut atölye varlıkları uyum için incelenir |
| Masa/dekor | Ayrı boyalı nesne; gerekirse ücretsiz Blender model/render rehberi |
| Giysi | Temiz RGBA yüzey, tutarlı anchor/ölçek; fırça dokusu okunurluğu bozmaz |
| Leke | Ayrı katman/maske; model hedef opaklığı ve temas görselleştirmesi ayrı |
| Araç/efekt | Ayrı pivot ve temas noktası; görünür hareket, tıklama hedefini taşımaz |
| UI/metin | Gerçek Control/Theme, Nunito ve çevrilebilir metin; resme gömülmez |

İlk hattın Godot2D olması ve Blender'ın isteğe bağlı model/perspektif yardımcısı
olması önerilir; canlı3D'ye geçiş onaylanmadı. Yeni ücretli3D üretici, texture
aboneliği veya API-key gerektiren CLI kullanılmadı. Konseptlerde yerleşik imagegen
kullanıldı; prompt ve çıktı kaydı [inceleme paketinde](review-next/superseded/generation-manifest.json).

## Kabul için kalanlar

1. Kamera ve hareket yönünün kullanıcı seçimi.
2. Dar/standart örnekler ve bileşen durumlarının görsel incelemesi.
3. Tam #67 sözlüğü incelemesi; sonra kendi PR'ı üzerinden release kabulü.
4. #68/#89'da gerçek üretim UI, InputEvent/kayıt/geri/çift girdi ve azaltılmış
   hareket testleri; küçük örneklerden uygulandı sonucu çıkarılmaz.
