# Açık #55 ve #58 paketlerinin onaylı release birleşimi

23 Kasım 2026. Kullanıcı diğer açık işleri de release'e birleştirmeyi istedi.
Açık release PR'ları #55/#58 idi; main'e geçiş #50 ayrı tutuldu.

## Gerçek kaynak ve sıra

| Paket | Önceki issue başı | Güncel release uyumu | Gerçek release merge |
|---|---|---|---|
| #55 / #8 eski varyant devamı |287af44|3b8dbb63651a45ece788b2fb7449ef7220fef411|be1a0d5c626a54e4011c71920116b53c7626d115|
| #58 / #57 ekonomi araştırması |0641fc5|3b574d4640292af93d53aedeea27119ebecd2826|771d54036e8872880d59d294fe1520654f3b7524|

Önceki release a4497c2. #55'in iki test listesi ve #58'in model listesi eklemeleri
çakıştı; birleşimde bütün kayıtlar korundu. Ortak model sayısı25 oldu. Force push,
branch silme veya upstream ekleme yapılmadı.

#55 mevcut side_task_recipe_id alanında bilinen tam varyantı/adımı/tekrarı korur;
tek ürünün boş ilk adımını atlar. Eski12-altın sözleşmesi korunur; geç başka-varyant
olayı doz harcayamaz. #58 fiyat/üretim UI'sı değiştirmeyen model araştırmasıdır:
her geçişte120 ana teslim/180 bakım/6 iptal, dört senaryo iki kez; bütün12 varyant.
Paket nakdi, kesirli sarf, raf geliri ve kalan stok ayrı hesaplanır. İnsan süre
ölçümü veya nihai fiyat optimizasyonu tamamlanmış sayılmaz.

## Birleşim öncesi uyum kontrolleri

-3b8dbb6: eski varyant modeli1053/0.
-3b574d4: tekrarlı ekonomi modeli11646/0.

## Birleşim sonrası ortak kontrol

```sh
python3 tools/run_model_regressions.py --output /tmp/ll-other-release-models --timeout 300
python3 tools/run_ui_regressions.py --output /tmp/ll-other-release-native --tests test_legacy_variant_resume_ui.gd test_release_legacy_side_ui.gd test_paid_care_ui.gd test_life_regeneration_ui.gd test_final_chapter_chain_ui.gd --timeout 1000
```

25/25 model grubu gerçek771d540 kaynağında geçti. Eski varyant1053/0,
ekonomi araştırması11646/0. Native: eski varyant124/0 (6 senaryo), eski varsayılan
bakım80/0, yeni ücretli bakım305/0 (7 senaryo), can168/0 (4 senaryo), altı bölüm
1613/0 (11 sipariş,17 diskten yeni sahne). Toplam2290/0; beş grup0 çıkışıyla bitti.

Native test sürücüsü7b991a8'dir: zaten çizilmiş preview sahnesine kayıt
yüklendikten sonra üç eski test ekranı yenilemiyordu. #60'ın doğru iş/nesil
koruması, önceki sepete ait HomeStart düğmesini reddetti. Gerçek üretim_ready
kaydı ilk renderden önce yükler; üretim koruması kaldırılmadı. Testlere açık
_queue_render/await eklendi, aynı InputEvent beklentileriyle yeniden çalıştırıldı.
Bu sürücü commit'inin scripts/scenes/project.godot farkı yoktur; üretim kaynağı
771d540 ile aynıdır. İlk başarısız/tamamlanmayan native log ayrı kanıtta saklanır.

Kanıt `docs/testing/remaining-release-integration/`.

## Durum ve sınırlar

Otomatik macOS Godot/InputEvent testi, manuel veya fiziksel telefon testi değildir.
Bilinen tarifler/erişim ve tarihî kabul edilmiş iş fixture'dır. Sonraki doz/altın
ve gerçek diskten yeni sahne işlemleri oyun akışından gelir. Model saati veya
kısaltılmış QA yıkama süresi insan süre ölçümü diye sunulmaz.

#57 zaten tamamlanmış/atanıp kapatılmış model alt işidir; artık release'e de
girmiştir. Geniş #8/#15/#7'nin diğer tür, çoklu ana rezerv, serbest yanlış ürün
ve gerçek insan/ekonomi kalibrasyonu kapsamı açık kalır. #63 doküman ve #46 cihaz
kabulleri bu PR'larla tamamlanmadı. Eski189fc01 APK güncel kaynağı içermez.
Main11f8ef8, origin/main takibi ve kullanıcının kirli release-workflow dosyası
korunur. Main merge/tag/yayın yapılmadı.
