# #67 — Görsel dil çalışma taslağı

**Durum: kullanıcının son mesajında eklediği görsel esas referanstır.**
Önceki S1/S2 etiket eşleştirmesi hatalıydı. Doğru görsel [burada](approved-style/user-selected-reference.png); seçilmiş referans yerine yoğun boyalı görseller kullanılmayacak. [Düzeltilen akış ve tarif tablosu](review-next/index.html). Stil sözlüğü ve üretim uygulaması henüz tamamlanmadı; #67/PR #113 açık ve taslak kalır.

Mevcut temel: [tasarım sistemi](../../design-system.md),
`assets/art/home/README.md` ve `scripts/design_tokens.gd`. Sıcak, dokunsal,
resimli atölye başlangıç yönüdür; esas çizim dili kullanıcının seçtiği belirgin konturlu, düz renkli ve hafif kâğıt dokulu görseldir. Kâğıt/ahşap/kumaş/mat emaye birlikte çalışır;
nesne ve eylem dekorun önünde okunmalıdır.

| Seçenek | Görünüm | İnceleme |
|---|---|---|
| A | Daha pürüzsüz kumaş, daha nötr ışık | [A render](material-study.png) |
| B | Daha belirgin kumaş yüzeyi ve sıcak ana ışık; önerilen | [B render](material-study-B.png) |

Bu bir malzeme/ışık denemesidir, nihai havlu modeli veya oyuna alınmış asset
değildir. B'de hem doku hem ışık değişir; araştırma amaçlı tek değişkenli A/B
ölçümü olduğu iddia edilmez. Kamera iki örnekte aynıdır. Kamera ve animasyonlar
sonraki ayrı görsel seçimlerdir. Kararı beklemeden üretim stiline yayılmayacaktır.

Kaynaklar `art-source/v0.3.0/` içinde: özgün çevrimdışı Blender Python üretimi,
tek A sahnesi `.blend` ve canlı Blender'dan ayrı dışa aktarılan A/B `.blend`.
Kaynak dizini `.gdignore` ile runtime otomatik ithalatından ayrıdır.
Renderlar640×480 RGBA, ortografik kamera, CPU Cycles24 örnek, Blender3.6.23.

30 Kasım gerçek kontrol: Blender arka plan üretimi exit0 ve PNG dışa aktarımı;
canlı MCP bağlantısı, A/B kamera renderları ve sahne kütüphanesi dışa aktarımı
başarılı. Kullanıcının varsayılan `Scene` sahnesi silinmedi, kullanıcı dosyası
üzerine yazılmadı. Canlı eklenti protokol15/istemci17 uyumsuzluğu uyarısı var;
mevcut execute/look fallback çalıştı. Ücretli kütüphane/üretici ve telemetry kapalı.

`tokens.json` mevcut runtime renklerinden türetilmiş öneri rol haritasıdır;
runtime Theme değildir. Altı seçilmiş metin/zemin çifti hesaplandı: gövde10.01,
yardımcı5.17, ana düğme5.52, hata8.30, uyarı8.60, seçili8.76 kontrast oranı.
Bunlar tüm ekranların veya fiziksel cihazın erişilebilirlik kabulü değildir.
Oynanış değişmediği için bu doküman taslağı için oyun testi tekrar çalıştırılmadı.

## Ücretsiz araç ve skill kontrolü

- Godot: gerçek UI, input, AnimationPlayer/Tween ve azaltılmış hareket.
- Blender3.6.23: model/malzeme/kamera; gerekli nesneler PNG veya sonradan GLB.
  İlk üretim hattı sabit açılı PNG; canlı3D'ye geçiş yapılmadı.
- Material Maker1.3: bu Mac'te daha önce gerçek256px PNG export doğrulanmış;
  yeni graph ayrıca test ister. Yeni sürümlerin compute yolu bu Mac'te uygun değil.
- Aseprite Wizard mevcut, ayrı Aseprite executable yok; zorunlu bağımlılık değil.
- Krita: ücretsiz/açık kaynak çizim ve2D animasyon adayı; kurulu değil.

Mevcut skill'ler: game-art-tools, godot-ui, aydia, tighten-game yeterli başlangıç.
Ek açık kaynak aday: [Godot-Skill](https://github.com/shihabshahrier/Godot-Skill),
MIT lisansı API'den doğrulandı; GDScript tür güvenliği için incelenebilir, kurulmadı.
Resmî curated katalog listelendi; gh-fix-ci/screenshot yardımcı adayları var,
oyunun stil veya animasyon üretiminin yerine geçmez. Ücretli servise bağlanan
skill/AI üretimi bu pakette kullanılmaz. Yeni skill kurulumu yapılmadı.

Kaynaklar: [Blender](https://www.blender.org/about/),
[Krita](https://krita.org/en/), [Godot skill](https://github.com/shihabshahrier/Godot-Skill).

## Önce genel stil araştırması — 30 Kasım

Kullanıcı malzemeden önce bütün oyunun çizim dilini ve alternatiflerini araştırmayı istedi. [Görsel atlas ve sonuçlar](style-research/index.html): mevcut görünüm denetimi,6 kaynaklı referans görseli,7 oyun karşılaştırması ve8 seçilmiş tarihli yorum gözlemi. Bu nitel kaynaklar en sevilen stil yüzdesi veya Little Laundry oyuncu araştırması değildir. Genel stil henüz onaylanmadı; önceki A/B seçenekleri uygulanmayacak.

## Kalan #67 teslimleri

- Kullanıcı malzeme/ışık seçimi ve sonra kamera/hareket örnekleri.
- Bileşen ve kilitli/stok yok/yetersiz/başarı durumları.
- Normal/azaltılmış hareket, easing, geri/iptal ve input sahipliği tablosu.
- 320×568 ve390×844 stil örnekleri, mevcut varlıkları yeniden kullanım listesi.
- Tam sözlüğün kullanıcı incelemesi; uygulama #68/#89 kapsamında ayrı kalır.

## Etiket eşleştirme hatasının düzeltmesi

Kullanıcı seçtiği görseli yeniden ekleyerek referansı düzeltti. Kaynak görüntüyle eşleştirme asistan hatasıydı; kullanıcı yeniden seçim yapmaya zorlanmaz. Yanlış referans ve onun kamera/hareket örnekleri [geçersiz taslaklarda](review-next/superseded/README.md) korunur.

Kullanıcının kamera kuralı: önce atölye, bakım gerektiren giyside bakım açısı, sonra mevcut iş/istasyon akışına dönüş. Hareketler leke+kumaş/varyant+tarif adımına göre değişir. Mevcut katalog12 varyant ve10 eylemle [eşlendi](review-next/recipe-motion-map.md). Kahve-fırça örneği geçersizdir; kahvede tamponlama, fırçada ise kılların kumaşa teması gerekir.
