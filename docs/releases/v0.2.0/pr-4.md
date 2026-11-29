# PR paketi — #4 bölüm tarif defteri

Issue: https://github.com/mervebyrk/LittleLaundry/issues/4
Branch: `issue/4-chapter-notebook` → `release/v0.2.0`; upstream yok.
Taban: #23 / `issue/6-save-migration` / `5f4061a`.
Birleşim sırası #21 → #22 → #23 → bu paket; otomatik merge yapılmaz.

## Davranış

Tarif yardımı başarıya kilitli değildir. Bölüm kataloğu açılan sayfaları ve dolap
ürünlerini aynı erişim kaynağından verir. Henüz karşılaşılmamış açık tarif okunabilir;
gelecek varyant kilitli, gereken bölüm ve mevcut eksik hedefler görünürdür. Sayfa
anahtarı `stain:variant`; taze/sabitlenmiş şarap birbirine karışmaz.

Defterde hedef→tarif→mevcut sipariş bağlantısı, sonraki bölümün tarif sayısı, durum ve
varyant filtreleri bulunur. Katalogdan üretilen adımlar ürün, 1 doz, hareket/tekrar,
neden, kumaş/giysi uyumu ve uyarıyı gösterir. Boş ilk adım gösterilmez. Su/karışım gibi
henüz uygulanmamış mekanikler uygulanmış gibi sunulmaz.

Ürün ayrıntısı stok/paket fiyatını ve altınla alımı gösterir; yetersiz altın, dolu raf
ve bölüm kilidi açıklanır. Okuma/demoyu tekrar oynatma ücretsizdir. Ana ve yan işin
adımı, seçilmiş ürünü, stok/kalitesi korunur. Giysi bakım bilgisi bölümle açılır;
kusursuz teslimin koleksiyon başarısı ayrıca durur.

Ustalık aynı varyantta üç başarılı temizliktir; ana ve yan iş gerçek tamamlanma
olaylarından sayılır, harcanabilir kaynak veya hedef yerine geçmez. `extensions` içinde
`recipe_successes_v1` olarak v9 snapshot'ıyla kaydedilir. Eski `cleaned_variants` en fazla
bir kanıtlı başarı sağlar; leke geneli toplamından varyant ustalığı türetilmez.

## Doğrulama

- `tools/test_notebook_ui.gd`: 87 gerçek pointer/UI, katalog ve disk kalıcılık kontrolü;
  390×844 TR, 320×568 EN, azaltılmış hareket, ücretsiz yardım/demo, ürün bağlantısı,
  hedef bağlantısı, mevcut yan iş fixture'ında yardım sonrası adım/ürün/stok korunması.
- `tools/test_chapter_ui_playthrough.gd`: 75 gerçek oynama kontrolü; ilk siparişten
  teslim/ödül ve bölüm 2'ye, yıkama/ödeme sonrası diskten devam dahil.
- `tools/test_save_migration.gd`: 308 kontrol geçti.
- `tools/run_tests.gd`: 37 regresyon grubu geçti.
- Görseller: `/tmp/ll-notebook-playthrough/`; kullanıcı kaydı kullanılmadı.

Makro pointer testleri masaüstünde dokunma alternatifi olan düğmelere basar; fiziksel
mobil cihaz testi yapılmadı. Su/karışım gelecekteki katalog sözleşmesi gerektirir.
Release henüz bu paketlerin hiçbirini içermiyor; birleşik release testi yapılmış sayılmaz.
