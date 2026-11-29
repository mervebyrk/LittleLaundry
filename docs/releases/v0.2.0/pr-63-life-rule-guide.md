# #63 — Yanlış ürünün can kuralını rehberle eşleştir

Issue: https://github.com/mervebyrk/LittleLaundry/issues/63
Branch: `issue/63-life-rule-guide`; upstream yok.
Hedef: `release/v0.2.0`; taban `055aa9105330c27ec394a99b1d99a6b91b1f541e`.

Rehber zararsız yanlış ürünün sonraki siparişlerde can götürdüğünü söylüyordu. Artık yalnız 5 kalite puanı ve 1 doz kaybı yazıyor; eski onay/kayıt bunu can cezasına çevirmiyor. Gerçek kumaş hasarı −15/1 can olarak ayrı; yanlış kurutmanın bildirildiği siparişte yalnız uyarı, sonraki siparişlerde can kuralı açıklandı. Güncel ürün öğretimiyle eski Canını koru anlatımı ayrıldı.

Üretim kodu, fiyat, kayıt şeması ve ekran düzeni değişmedi. Bağımlılıklar #29/#60 ve önceki birleşimler tabanda mevcut; başka açık PR bağımlılığı yok.

Gerçek kontroller: ürün politikası 31/0, genel regresyon PASS 37 grup, native Godot/InputEvent ürün öğretimi 84/0; tümü çıkış 0. TR/EN, portre/yatay, eski onay ve diskten devam doğrulandı. Fiziksel telefon testi değildir. Kanıt: `docs/testing/life-rule-guide/`.

Durum: test edildi, açık PR ile incelemeye sunulacak; release/main'e alınmadı. Yeni belge işi için ek oynanış kullanıcı kabulü gerekmiyor; birleşim kullanıcı onayına bağlıdır. Diğer rehber bölümleri bu dar denetimle bütünüyle güncel sayılmaz.
