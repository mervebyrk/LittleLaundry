# Güncel birleşmiş release incelemesi — 20 Kasım 2026

`tools/preview_integrated_release.gd` ile “v0.2.0 Release Adayı” açılır.
Ayrı geçici kayıt `/tmp/little-laundry-release-020-review/progress.json` kullanır;
ilk açılışta önceki çalışma incelemesinin yalnız kopyası alınır. Normal oyuncu
ve eski canlı inceleme kaydı değiştirilmez.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --script tools/preview_integrated_release.gd
```

Güncel Android QA dosyası ana checkout altında
`exports/mobile/LittleLaundry-0.2.0-qa-189fc01.apk`. Fiziksel cihaz/OS kabulü
yerine masaüstü önizleme sayılmaz. Güncel testler: [acceptance.md](acceptance.md).
Aşağıdaki eski inceleme girişleri tarihsel paketleri açar.

---

# v0.2.0 oyuncu incelemesi

Bu pencere mevcut oynanışın inceleme sürümüdür. Normal oyuncu kaydı ve tercihleri
kullanılmaz; inceleme ilerlemesi `/tmp/little-laundry-release-review/progress.json`
dosyasına otomatik kaydedilir. Geçici dizin işletim sistemi tarafından temizlenebilir.
Reklam/mağaza test modudur; gerçek para işlemi veya cihaz bildirimi yapılmaz.
Bölüm, fiyat, stok, can ve normal yıkama süreleri mevcut oyun kurallarını kullanır.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . --log-file /tmp/little-laundry-review.log --script tools/preview_release_review.gd
```

Doğru branch: `issue/18-tap-and-resume` ve onun bağımlı PR zinciri. Pencere adı
“Little Laundry · v0.2.0 İnceleme”. Aynı komutla tekrar açınca ayrı inceleme kaydı
varsa devam eder. Bu komut release/main'e merge veya yayın yapmaz.

## Birlikte bakılacaklar

1. İşler ekranında mevcut işi, bölüm girişini ve malzemeleri kolay ayırt edebiliyor musun?
2. Kumaşı hisset aşamasında test seçip giyside denemek veya Testi uygula'ya basmak anlaşılır mı?
3. Bakım → Makine → Teslim sırasında hangi işlemi yapacağın belirgin mi?
4. Sonuçta ödenen altını, tamamlanan hedefi, açılan bölümü ve Devam et'i görebiliyor musun?
5. Pencere odağını değiştirip geri dönünce veya kapatıp açınca doğru yerden devam ediyor mu?

Takıldığın yer için ekran adı, yaptığın son hareket ve mümkünse ekran görüntüsü
kaydedilir. Otomatik test sonucu bu görsel/kullanım onayının yerine geçmez.
PR'lar bu onaydan önce birleştirilmez. Onaydan sonra bağımlılık sırasıyla release'e
alınıp birleşmiş sürümde bölüm/kayıt/ekonomi regresyonu tekrar çalıştırılır.
