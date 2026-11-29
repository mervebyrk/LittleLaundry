# #7 teknik kit doğrulaması — 29 Kasım 2026

Kaynak: `58304fea778e51ad3af4cbc948e9ef0c014a1406`.
Godot4.6.3, macOS, OpenGL3/gl_compatibility,390×844 native pencere.
`Godot --path <issue7-worktree> --rendering-driver opengl3 --rendering-method gl_compatibility --script res://tools/test_baseline_study_ui.gd`:
**74 kontrol,0 hata,3 kol; exit0**. Gerçek InputEvent ile M ilk sipariş girişi,
A ücretli bakım tamamlama/sarf/tek ödeme, B çorap tamamlama/sarfsız tek ödeme,
ana işe dönüş, bölüm/kimlik korunumu ve ayrı save kontrol edildi.
Ekteki A bitiş karesi ayrıca görsel olarak incelendi. M tüm teslimi bu smoke'ta
oynanmadı; üretim bölüm zinciri #14 paketinde ayrıca oynanmıştır.

İlk koşu: test yol değişkeninde tür çıkarımı parse hatası, exit1. Başarı sayılmadı;
String bildirimi düzeltildi, yukarıdaki tam koşu sonra geçti. İlk log korunmuştur.

Gerçek `launch_baseline_study.py` commitli kaynaktan A preview başlattı;
STUDY READY görüldü, session tam SHA ve gerçek katalog fiyat/doz metadata'sı
karşılaştırıldı. Testin kendi process grubu doğrulama sonunda kapatıldı; insan
oynamış veya tamamlamış sayılmadı. Aynı dizinle tekrar deneme exit2 ile reddedildi,
ilk dosyalar korundu. Sentetik teknik oturum Git'e insan verisi olarak eklenmedi.

Başlatıcı --help ve py_compile geçti; commit edilmemiş kit daha önce exit2 ile
reddedildi. Başsız editor import'unda sandbox editor_settings yazma ve sertifika
uyarıları vardı; native koşunun parse/oynanış başarısı yerine kullanılmadı.

Bu dosyalar insan aktif süreleri, gönüllü görüşmesi veya fiziksel telefon kabulü
değildir. #7 gerçek5–8 gözlem/rapor bekler ve açık kalır; #15 de insan kararı bekler.
