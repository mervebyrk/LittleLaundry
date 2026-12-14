# Release ve PR çalışma düzeni

Bu süreç kullanıcı tarafından onaylanan geliştirme düzenidir. Birkaç ilişkili issue
bir sürümde toplanır; her issue ayrı geliştirilir ve test edilmiş değişiklikler önce
açık PR olarak release incelemesine sunulur; birleştirme kullanıcı incelemesinden sonra yapılır.

```text
main
 └── release/v0.2.0
      ├── issue/2-chapter-progression
      ├── issue/3-order-generation
      └── issue/6-save-migration
```

Şema hedef ilişkisini gösterir. Bağımsız işler güncel release tabanından açılır.
Bağımlı iş, önceki PR henüz açıkken onun issue branch'inden devam edebilir; PR gövdesi
bağımlılığı ve alınma sırasını belirtir. Bunun için release'e erken merge yapılmaz.

## Branch adları ve upstream

- Release: `release/v<major>.<minor>.<patch>`.
- Issue: `issue/<github-numarasi>-<kisa-ingilizce-ad>`.
- Yeni issue ve release branch'lerinde upstream boş kalır. Mevcut main'in takibi korunur.
- Upstream yokluğu push yapılamayacağı anlamına gelmez. Yetkilendirilmiş push gerektiğinde
  açık remote/branch belirtilir; `-u` veya `--set-upstream` kullanılmaz.
- Yerel commit/merge, uzak sunucuya push, GitHub PR açma, main'e birleştirme ve release
  etiketi birbirinden ayrı işlemlerdir; durumları ayrı raporlanır.

Örnekler (komutlar kendi başına çalıştırılmış sayılmaz):

```sh
git branch --no-track release/v0.2.0 main
git checkout --no-track -b issue/2-chapter-progression release/v0.2.0
# Issue değişiklikleri + uygun testler + commitler.
# GitHub üzerinde issue → release açık PR oluştur; otomatik merge yapma.
# Kullanıcı önceki PR’ı birleştirdikten sonra release tabanını güncelle.
# Sıradaki branch güncel release'ten açılır.
git checkout --no-track -b issue/3-order-generation release/v0.2.0
```

## Yardımcı worktree ve VS Code geçişi

Git aynı branch'i iki worktree'de aynı anda açmaz. Kullanıcının ana klasörden geçişini
engellememek için commit/push/test bittikten sonra yardımcı worktree temizliği kontrol
edilir; `git checkout --detach HEAD` ile aynı committe bırakılır. Branch ve commitler
silinmez. Release yardımcı worktree'si için de aynı kural geçerlidir. Kirli çalışma
force/reset ile temizlenmez. Ana klasörün branch'i kullanıcı istemeden değiştirilmez.

## Her issue için PR paketi

Paket, Git bundle değildir. İncelemeyi sağlayan değişiklik ve belge kümesidir:

1. Gerçek issue bağlantısı ve değişikliğin çözdüğü somut davranış.
2. Issue branch'i, hedef release ve base/head commit bilgileri.
3. Dahil edilen dosyalar ve kapsam dışında kalan bağımlılıklar.
4. Çalıştırılmış test komutu, sonucu ve material sınırlılıklar; yapılmamış test başarısı yok.
5. Kayda/ekonomiye/arayüze etkiler ve varsa göç davranışı.
6. Önce alınması gereken paketler ve release'e alınma sırası.
7. PR başlığı/gövdesi: `docs/releases/vX.Y.Z/pr-<issue>.md`.

Issue başka bir işin devamını gerektiriyorsa pakette açıkça yazılır. Bir backend paketi
hazır diye hedef UI veya tüm issue otomatik tamamlanmış sayılmaz.

## PR, oynanış testi ve issue kapanışı

- Her issue için GitHub PR'ı açık (hazır değilse taslak) tutulur ve base olarak ilgili
  `release/vX.Y.Z` kullanılır. Issue PR'ı veya release → main PR'ı otomatik birleştirilmez;
  release branch'i kullanıcı incelemesi/onayı olmadan ilerletilmez.
- Oynanışı etkileyen kapsam, saf GDScript/model testine ek olarak render edilmiş gerçek
  Godot UI'da `Input.parse_input_event` gibi gerçek kullanıcı girdileriyle oynanır.
  Sonuç "otomatik UI oynanış testi" diye kaydedilir; manuel test yapılmadıysa öyle yazılır.
  Anlamlı ara/son ekran görüntüleri `/tmp` gibi commit dışı bir konuma alınabilir.
- Model regresyonlarını `tools/run_game.sh --headless --script tools/run_tests.gd`
  ile penceresiz çalıştır. Görsel testler gerçek çizim sürücüsünü kullanır.
  Godot macOS'ta pencereyi açarken bir kez öne gelebilir. Açılıştan sonra
  başka uygulamaya geçebilirsin. Test girdileri ve ekran kayıtları arka
  planda devam eder. Paylaşılan oynanış testlerinde her girdide Godot'u
  öne getirmek için `-- --foreground-ui` ekle.
- UI akışı çalıştırılamazsa gerçek hata/ortam engeli PR'a yazılır; model testi UI başarısı
  yerine geçmez. Yeni backend henüz `GameState`, kayıt veya UI'ya bağlı değilse buna ait
  oyun testi geçmiş sayılmaz.
- Issue yalnız tüm kapsamı ve kabul maddeleri gerçekten bittiğinde kapanır. Önce
  `mervebyrk` atanır, mevcut gövde korunarak "Yapılanlar", "Testler" ve gerekiyorsa
  "Kalanlar" durumu eklenir; sonra tamamlanan issue kapatılır. Eksik issue açık kalır.

## Release manifesti

`docs/releases/vX.Y.Z/README.md` sürüm kapsamını ve entegrasyon/test durumunu tutar.
Durumlar: planlandı, geliştiriliyor, test edildi, release'e alındı, main'e alındı.
Commit kimlikleri sonradan gerçek değerlerle doldurulur; tahmin edilmez.

İlk sürüm:

| Sıra | Issue | Branch | Amaç |
|---|---|---|---|
| 1 | #2 | issue/2-chapter-progression | Bölüm/hedef kuralları ve tamamlanma sözleşmesi |
| 2 | #3 | issue/3-order-generation | Uygun ve garantili hedef siparişleri |
| 3 | #6 | issue/6-save-migration | İlerleme kaydı, eski haklar ve kesintide güvenli göç |

Bölüm haritası #16 ve görsel yenilemelerin bitmesi bu altyapı sürümünde otomatik
vaat edilmez. UI, ekonomi ve yeni iş sürümleri ayrıca kapsamlandırılır.

## Entegrasyon ve main'e teslim

- Her issue tamamlandığında ilgili testler çalışır, PR paketi hazırlanır ve açık PR ile incelemeye sunulur. Kullanıcı onayından sonra release'e alınır. Issue commitleri kendi branch'inde kalır.
- Release içinde bağımlı işler tamamlanınca toplu oyun/regresyon, kayıt ve Git durum
  kontrolü yapılır. Her bir testi her küçük belge değişiminde tekrar çalıştırma.
- Hazır release, main'e tek sürüm olarak birleştirilir. Main üzerindeki yerel kullanıcı
  değişiklikleri önce korunur; sessiz stash/reset/force kullanılmaz.
- `vX.Y.Z` etiketi sadece gerçekten main'e alınmış sürüm commitine verilir. Yerel
  hazırlık sırasında main merge'i, push veya yayın yapılmış gibi raporlanmaz.
- Uzak PR/push işlemi gerektiğinde açık hedef kullanılır; yeni branch'e upstream
  eklenmez. Force push/destructive temizleme rutin adım değildir.
- PR'lar açık ve doğru release base'inde kalır; hiçbir issue PR'ı veya release otomatik
  birleştirilmez.

## Kontrol listesi

- [ ] Doğru issue ve güncel release tabanı.
- [ ] Kullanıcı değişiklikleri korunuyor, ilgisiz dosya committe yok.
- [ ] Issue/release upstream'i boş.
- [ ] Gerekli testler geçti; kapsam ve sınırlılıklar PR paketinde.
- [ ] Oynanış etkisi varsa gerçek girdili, render edilmiş otomatik UI oynanış testi ve ekran görüntüsü kaydı var.
- [ ] PR açık ve doğru release base'inde; otomatik merge yok.
- [ ] Issue ancak tamamlandıysa `mervebyrk` atanıp yapılanlar/testler yazılarak kapatıldı; eksikse açık.
- [ ] Manifest gerçek entegrasyon durumuyla güncel.
- [ ] Release regresyonu ve main'e alınma/yayın durumu birbirinden ayrılıyor.
