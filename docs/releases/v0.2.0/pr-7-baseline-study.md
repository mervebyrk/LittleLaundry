# #7 — Sabit sürümde gerçek oyuncu gözlemi hazırlığı

Issue: https://github.com/mervebyrk/LittleLaundry/issues/7
Branch: `issue/7-baseline-study-kit`; upstream yok.
Hedef/base: `release/v0.2.0@055aa9105330c27ec394a99b1d99a6b91b1f541e`.

Normal ilk sipariş (M), ücretli bakım (A) ve malzemesiz çorap işi (B) için
5–8 gönüllüyle kullanılacak protokol, boş CSV'ler, dengeli sıra çizelgesi ve
Türkçe yazdırılabilir form. Gerçek süre/hata/yardım/tekrar isteği gözlemci tarafından
kaydedilir. Önizleme üretim arayüzünü kullanır; kayıt/ayar ve oturum dizini ayrıdır,
reklam/mağaza/bildirim devre dışıdır. Üretim ekonomisi değişmez.

Başlatıcı tam commit SHA kaydeder, izlenen değişiklik veya commit edilmemiş kit
varsa ölçümü reddeder; var olan oturumu sıfırlamaz. M normal ilk oyuncu durumudur;
A/B karşılaştırması açıkça belgelenmiş eşit100-altın/4-doz fixture'ıdır. Öğrenme ve
fixture kısıtları protokolde yazılıdır; bunlar kazanılmış oyuncu ilerlemesi değildir.

Bağımlılık: mevcut release kodu. #14'e kaynak bağımlılığı yoktur; birleşimden sonra
B ilk bölümde yine yalnız çorap sunar. #15 analiz araçları bu kitin devamıdır.

Refs #7. **İnsan ölçümü henüz yok; #7 açık kalır.** Bu PR yalnız teknik hazırlıktır.
Yöntem ve kullanım: [baseline-study-v1](../../research/baseline-study-v1/README.md).

## Gerçek teknik doğrulama

Kaynak58304fea778e51ad3af4cbc948e9ef0c014a1406: native InputEvent M/A/B
**74/0,3 kol,exit0**. İlk test parse hatası String bildirimiyle düzeltildi;
başarısız log ayrı korundu. Gerçek başlatıcı tam SHA/katalog metadata'sını
üretti; mevcut oturumu exit2 ile korudu. İnsan sonucu oluşturulmadı.
[Loglar/kareler ve sınırlar](../../testing/baseline-study-kit/README.md).
