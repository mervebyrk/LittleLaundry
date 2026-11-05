# PR paketi — #2 bölüm/hedef altyapısı

**Issue:** https://github.com/mervebyrk/LittleLaundry/issues/2  
**Branch:** `issue/2-chapter-progression`  
**Hedef:** `release/v0.2.0`  
**Başlangıç commit:** `4bdb9e0`  
**Upstream:** yok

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
editor ayarını yazamadığını bildirdi. Mevcut UI/gameplay regresyon paketi ve gerçek
cihaz testi bu backend diliminde çalıştırılmadı; birleşik release doğrulamasında ayrıca gerekir.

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

Yerel PR hazırlığı uzak branch push'u veya GitHub PR oluşturulduğu anlamına gelmez.
