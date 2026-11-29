# Little Laundry çalışma kuralları

## Release ve issue branch akışı

- Bağlayıcı süreç: [docs/development/release-workflow.md](docs/development/release-workflow.md).
- İşleri bağımlılık ve öncelik sırasıyla uygula. Her GitHub issue için ayrı `issue/<numara>-<kisa-ad>` branch'i kullan; numara gerçek issue ile eşleşmeli.
- Birkaç ilişkili issue tek `release/vX.Y.Z` branch'inde toplanır. Issue branch'ini hedef release'in güncel commitinden aç; test edilmiş işi açık PR ile release incelemesine sun; kullanıcı onayı olmadan birleştirme. Issue'ları doğrudan main'e birleştirme.
- Yeni issue ve release branch'lerine upstream/tracking ayarlama. `push -u`, `--set-upstream` ve global tracking ayarı kullanma. Mevcut main'in origin/main takibini değiştirme.
- Upstream olmaması uzak sunucuya push yasağı değildir. Ancak yerel geliştirme/test veya PR açıklaması hazırlama, kendi başına push/yayınlama işlemi değildir; oturumdaki kullanıcı yetkilendirmesine göre hareket et.
- Her issue için PR paketi hazırla: issue bağlantısı, branch, hedef release/base, commitler, kapsam, gerçek test sonuçları, bağımlılıklar ve kalan işler. Buradaki paket Git bundle dosyası değildir.
- Release birleşimlerinden sonra toplu regresyon yap; release manifestinde hangi issue'nun gerçekten entegre olduğunu belirt. Hazır olunca release → main tek sürüm olarak alınır; versiyon etiketi ancak gerçekten main'e alınan committe oluşturulur.
- Var olan kullanıcı değişikliklerini koru. Kirli main üzerinde issue uygulama; gerektiğinde temiz, ayrı worktree kullan. İlişkisiz araştırma/görsel dosyalarını issue commitine ekleme.
- Bir iş başlamadan bütün gelecek branch'leri oluşturma. Bağımsız işi güncel release tabanından aç. Bağımlı önceki PR açıkken gerekiyorsa onun branch'inden devam et; PR açıklamasında bağımlılığı belirt ve önceki PR kullanıcı tarafından birleştirildikten sonra hedefi güncel release'e taşı.
- Her issue PR'ı açık kalır ve hedefi ilgili `release/vX.Y.Z` branch'idir. PR'ı veya release branch'ini otomatik birleştirme; inceleme ve kullanıcı onayı bekle.
- Oynanışı etkileyen işlerde saf model testlerine ek olarak render edilmiş Godot arayüzünü gerçek `InputEvent` girdileriyle baştan sona çalıştır. Otomatik akışı "manuel test" diye adlandırma; ekran görüntülerini ve gerçek sonucu raporla. UI testi engellenirse engeli yaz, başarı varsayma.
- Yalnız bütün kapsamı ve kabul maddeleri tamamlanan issue'yu `mervebyrk` kullanıcısına ata; issue gövdesine yapılanları ve gerçek test sonuçlarını ekledikten sonra kapat. Backend dilimi veya açık entegrasyon bağımlılığı bulunan issue açık kalır.

- Yardımcı worktree ile çalıştıysan iş sonunda temizliğini doğrula ve aynı committe `git checkout --detach HEAD` ile issue/release branch'ini serbest bırak. Worktree'yi silme; böylece kullanıcı ana VS Code klasöründen branch'e geçebilir. Kirli worktree'de önce çalışmayı koru; force/reset kullanma.

## İlk sürüm ve ürün sınırları

- İlk onaylanmış release: `release/v0.2.0`; sırası #2 bölüm/hedef altyapısı → #3 sipariş üretimi → #6 kayıt/göç. Release değişirse manifesti güncelle; tamamlanmayan işi tamamlandı gösterme.
- Bölümler belirli sipariş/içerik hedefleri tamamlanınca açılır. Altın, reklam ve IAP hedefin yerine geçmez. Hedef sayacı XP veya ikinci para değildir.
- Harcanabilir tek para altındır. Kaynakları işler, tamamlanmış isteğe bağlı reklamlar ve doğrulanmış altın paketleridir. Malzeme/ekipman/kapasite altınla alınır; açılmış bölüm ve kalıcı haklar bakiye azalınca kapanmaz.
- Bölüm hedefi için gerekli sipariş/ürün erişimi döngü oluşturmasın; zorunlu içerik yalnız şansa bırakılmasın. Ücretsiz yardım/defter ve erişilebilir kontrol hedefi geçersiz yapmasın.
