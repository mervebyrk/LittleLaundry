# #14 — Araştırma sonrası dikiş/ütü animasyon revizyonu

25 Kasım2026. Kaynak `c02fb52`; iplik gerilme geçişi düzeltmesi `e7d6623`.
[Araştırma ve gerçek dikişten oyun sadeleştirmeleri](../../../research/customer-job-animation-revision.md).
Eski `5faae07` görünümü kullanıcı tarafından kabul edilmedi. Önceki testler bu
son görünümün veya insan kabulünün kanıtı değildir.

İlk revizyonda render edilmiş InputEvent storyboard **140/0,2 durum** ve normal
animasyon/kesinti **260/0,9 durum** geçti. Bu koşular `c02fb52` koduyla başlatıldı.
Ara kare incelemesinde gevşek ipliğin gerilme başlangıcında sıçradığı fark edildi;
`e7d6623` aynı sınırda eşit değer sağlayan sürekli fonksiyon kullanır.
Son kaynak `e7d6623` üzerinde storyboard tekrar koştu: **156 kontrol/0 hata,2 durum**, çıkış0. Sonuç final-summary.json içindedir.

Storyboard gerçek pointer ile her dikiş adımını başlatır, sunum tween'lerini
geçici duraklatır ve0/.22/.48/.72/1 ilerleme karelerini çizer. İki boyut320×568
ve844×390, deliklerin fiziksel düğme içinde olması,48px hit alanlarının kumaş
çalışma yüzeyinde kalması ve tamamlanınca tek5-altın ödeme kontrol edilir.
Son sürüm ayrıca gevşeklik→gerilme sınır sürekliliğini ve başlangıç/son iplik
gevşekliğini ölçer. Kareler bu deterministik sunum örnekleridir; gerçek zamanlı
video veya insan akıcılık onayı değildir.

Normal çalışan tween testinde üç tür normal/azaltılmış hareket, çift girdi,
geri çıkış, gerçek makine tick'i, background handler enjeksiyonu ve diskten
kayıt/tek ödeme kontrol edildi. Son düzeltme yalnız dikiş çiziminin gevşeklik
formülündedir; kayıt, ücret ve kesinti yaşam döngüsü değişmedi.

Komutlar:
`python3 tools/run_ui_regressions.py --output /tmp/ll14-sewing-ui --tests test_sewing_storyboard_ui.gd test_other_job_motion_ui.gd --timeout 600`
ve final için `--output /tmp/ll14-sewing-final --tests test_sewing_storyboard_ui.gd --timeout 300`.

Genel test girişimlerinden başarı sonucu çıkmadı: yanlış test dosyası adıyla ilk
girişim başarısız oldu; doğru run_tests.gd sandbox içinde ayar kaydına erişemedi.
Normal izinli ikinci koşu da son tamamlanma işaretini üretmedi ve kesildi.
Bu girişimler genel37-grup başarısı olarak sayılmaz. Önceki genel/model başarıları
kendi kaynaklarında kalır. İlgili loglar ayrı korunur. Tam model paketi bu yalnız
sunum revizyonunda tekrar koşulmadı.

Testler render edilmiş macOS Godot4.6.3/OpenGL InputEvent otomasyonudur; manuel,
fiziksel Android/iPhone ve gerçek mobil OS kesintisi kabulü değildir.
Son kullanıcı incelemesi ve #14'ün koşullu zorunlu yan hedef/garanti kapsamı
beklenir. PR #66 açık/taslak; release/main/tag değişmedi.
