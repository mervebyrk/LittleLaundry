# #67 — Ortak görsel ve hareket dili (taslak)

Issue: https://github.com/mervebyrk/LittleLaundry/issues/67
Branch: issue/67-visual-motion-language; upstream yok.
Base: release/v0.3.0@436a992f3c3a72ed846cade0747bd84144d0cad5.

Kullanıcı yeni v0.3.0 kapsamını ve tasarım seçimlerinde ayrı onay alınmasını istedi.
İlk malzeme/ışık A/B taslakları özgün ve çevrimdışı Blender üretimiyle hazırlandı.
Mevcut canlı kullanıcı sahnesi korundu. Yeni release manifesti ve mevcut runtime
renklerine bağlı öneri rol haritası eklendi. Oyun kodu/ekonomi/kayıt değişmedi.

Gerçek kontrol: Blender3.6 CPU render/export exit0; canlı MCP execute/look ve
A/B sahne dışa aktarımı başarılı. Altı seçilmiş metin/zemin kontrastı4.5 üstünde.
Bunlar oynanış UI veya insan/cihaz kabulü değildir; oyun testleri tekrar koşulmadı.

[Seçenekler ve kalan işler](../../art-direction/v0.3.0/README.md).
Malzeme/ışık kararı bekleniyor; bileşen/motion sözlüğü ve dar/standart örnekler
henüz bitmedi. #67 açık, PR taslak kalır. Release'e merge edilmez.
Refs #67. Önceki v0.2.0 main teslimi PR #50 ile tamamlandı; mağaza yayını yok.
