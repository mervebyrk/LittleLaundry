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

## Genel çizim stili araştırması — 30 Kasım

Kullanıcı malzeme seçimini askıya alıp önce mevcut genel stilin ve alternatiflerin araştırılmasını istedi. A/B onaylanmış sayılmadı. Aydia/Tighten Game ile6 görsel referans,7 oyun karşılaştırması ve8 seçilmiş tarihli birincil oyuncu gözlemi eklendi. [Kaynaklı görsel atlas](../../art-direction/v0.3.0/style-research/index.html).

Mevcut oda boyalı2.5D, nesneler daha düz illüstratif; öneri önce boyalı hikâye kitabı ve el çizimi2D yönlerini karşılaştırmak. Bu projeye uyum çıkarımıdır, pazar tercihi/gelir ölçümü değil. Temsili anket yok; erişilemeyen kaynak ve doğrulanamayan Reddit adayları açıkça ayrıldı.

Araştırma raporu tarayıcıda1200×900 ve390×844 kontrol edildi: dokuz görünür görsel yükleniyor, sayfa yatay taşmıyor; geniş kanıt tablosu kendi alanında kayıyor. Referans görseller ayrıca tek tek incelendi. Oyun/ekonomi/kayıt/Blender sahnesi değişmedi; yeni oyun veya insan testi yok. Sözlük, özgün stil konseptleri, bileşen ve motion teslimleri hâlâ eksik; PR taslak ve #67 açık kalır.

## Esas görsel eşleştirmesinin düzeltmesi

Kullanıcı seçtiği resmi tekrar ekledi: asistan S1/S2 etiketiyle yanlış kaynak resmi eşleştirmişti. [Esas referans](../../art-direction/v0.3.0/approved-style/user-selected-reference.png) şimdi kullanıcının gönderdiği görseldir; konturlu/düz renkli/hafif dokulu çizim korunur. Yanlış referanslı ağır boyalı kamera/hareket çizimleri geçersiz taslak olarak ayrı tutuldu.

[Kamera akışı düzeltmesi ve katalog eşlemesi](../../art-direction/v0.3.0/review-next/index.html): önce atölye, gerektiğinde bakım açısı, mevcut iş/istasyon akışına dönüş. Hareket leke+kumaş/varyant+tarif adımından gelir. Katalogda12 varyant/10 eylem belgelendi; kahvede tamponlama ve yalnız uygun adımda kılları kumaşa dönük fırça. Önceki kahve-fırça örneği geçersizdir.

Yeni görsel konsept üretimi yerleşik imagegen ile esas referans kullanılarak yapıldı; prompt kaydedildi ve çıktı görsel olarak incelendi. Konsept üretim UI değildir. Oyun/ekonomi/kayıt değişmedi; yeni oyun/insan/cihaz testi yapılmadı. #67 tamamlanmadı; PR taslak ve release'e birleşmemiş durumda kalır.
