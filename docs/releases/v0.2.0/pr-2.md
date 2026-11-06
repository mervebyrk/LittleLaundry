# PR paketi — #2 bölüm/hedef altyapısı

**Issue:** https://github.com/mervebyrk/LittleLaundry/issues/2  
**Branch:** `issue/2-chapter-progression`  
**Hedef:** `release/v0.2.0`  
**Başlangıç commit:** `4bdb9e0`  
**Upstream:** yok

**Durum:** Açık taslak PR; otomatik merge yok; #2 açık

## Önerilen PR başlığı

Add chapter objectives and delivery-based progression foundation (#2)

## Değişiklik

Belirli teslim içeriklerini sayan altı bölümlük veri kataloğu ve ekonomik işlemlerden
bağımsız hedef motoru eklendi. Aynı iş iki kez sayılmaz; bir teslim birden fazla gerçek
hedefi tamamlayabilir, ancak yeni açtığı bölüme tekrar sayılmaz. Tamamlama sayıları ve
TR/EN başlıkları UI'ya sunulur; snapshot ve katalog önkoşul doğrulaması vardır.

Ayrıca kullanıcı tarafından onaylanan issue → release → main çalışma düzeni,
AGENTS.md talimatı ve v0.2.0 manifesti eklendi. Araştırma belgesinin main üzerindeki
önceden var olan değişikliği bu commitlere dahil değildir.

## Doğrulama

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . \
  --log-file /tmp/littlelaundry-chapters-test.log \
  --script tools/test_chapter_progression.gd
```

Sonuç: PASS; çıkış 0. Test kapsamı: içerik/variant filtresi, bölüm sırası, iki farklı
hedefe katkı, çapraz parça yanlış eşleşmesi, düşük kalite/yardım, iptal/yan iş/para
olayı, tekrar teslim, snapshot, bozuk/gelecek veri ve tarif ürün önkoşulları.

macOS sandbox çalışmasında Godot sistem CA sertifikası erişim mesajı verdi; bu test
başarısını engellemedi. Editor importu çıkış 0 ile tamamlandı; sandbox kullanıcı
editor ayarını yazamadığını bildirdi. Mevcut ilk sipariş akışı için 390×844 Türkçe otomatik UI girdisi ayrıca yürütüldü:
`Input.parse_input_event` ile Oynamaya başla → Sık (0,8 sn basılı tut) → Pamuk →
tarif filmi/Anladım → ürün ve hareketler → hazırlık → ayırma → Normal yıkama
(15 gerçek saniye) → kurutma → katlama → teslim → Yeni sipariş. Headless fallback
çıkış 0 verdi; 12 → 42 altın, `completed_orders == 1` ve yeni siparişte çift
ödeme olmaması doğrulandı. Bu otomatik akış manuel test değildir.

Display-backed aynı komut sandbox içinde native pencere açılırken çıktı 134 ile, Godot
logu/ekran görüntüsü üretemeden durdu. Bu nedenle render edilmiş ekran görüntüsü
doğrulaması **engelli** ve geçmiş sayılmıyor; `/tmp/littlelaundry-ui-playthrough/report.md`
headless girdi kaydını içeriyor. Daha önemlisi yeni `ChapterProgression` motoru henüz
`GameState`, kayıt ve UI'ya bağlı olmadığından bu mevcut oynanış akışı #2'nin bölüm
ilerlemesini UI üzerinden test etmiyor.

## Kapsam ve bağımlılık

Bu paket #2'nin backend dilimidir; issue otomatik kapatılmamalıdır. #3 yeni üreticiyi
ve gerçek teslim olayını, #6 disk/göç davranışını; #16/#19 UI'yı tamamlar. Mevcut
oynanabilir akış ve ekonomi henüz yeni motora geçirilmedi. Bunlar gizli bir feature
flag gibi aktifmiş gösterilmez.

## Release'e alınma sırası

1. Bu backend paketi (#2).
2. Güncel release'ten açılacak #3 sipariş üretimi/entegrasyon paketi.
3. Güncel release'ten açılacak #6 kayıt/göç paketi.
4. Birleşik release regresyonu; sonra ayrı release → main teslimi.

PR açık taslak olarak hedef release branch’ine gönderilir; otomatik birleştirilmez. Bu paket #2’yi kapatmaz.
