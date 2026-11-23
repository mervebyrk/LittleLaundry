# #60 can yenilenmesi — gerçek test kaydı

Uygulama/test kaynağı `050a9e3`. Base release `dafd0df`; ayrı `issue/60-life-regeneration`, upstream yok.

```sh
python3 tools/run_model_regressions.py --output /tmp/ll-life-models --timeout 300
python3 tools/run_ui_regressions.py --output /tmp/ll-life-native --tests test_life_regeneration_ui.gd test_home_layout_ui.gd test_delivery_results_ui.gd --timeout 600
```

23/23 model grubu geçti. Yeni can modeli24 kontrol/0 hata.
Final yeni UI112/0,4 senaryo; TR/EN320×568 ve844×390, dar İngilizcede%35
büyük can yazısı dahil. Yeni son guard kapalı yardım altındaki eski düğmenin de
sepeti değiştirememesini doğrular. Son koşu komutu:
`python3 tools/run_ui_regressions.py --output /tmp/ll-life-native-final --tests test_life_regeneration_ui.gd --timeout 300`.
Ana ekran5 boyut×TR/EN352/0; sonuçlar4 boyut×TR/EN/5 durum525/0.
Toplam final native989/0. Önceki100/0 koşusu buna tekrar eklenmez.

Model30-dakika tam sınırlarını ve150 dakika dolumu gerçek GameState ile çalıştırır.
Native testte yalnız ilk son-tarih2 saniyeye çekilir ve gerçek runtime tiki beklenir;
can test tarafından eklenmez. Tek can, bağımsız sonraki30 dakika, diskten yeni sahne,
aynı ödeme/hedef ve doğrudan devam doğrulanır. Büyük yazı kontrolü test fontlarının
%35 artırılmasıdır; fiziksel telefon/OS ölçek testi değildir.

İlk başarısız koşu: eksik `_small_label` bool parametresi Main derlemesini engelledi;
artık kullanılmayan Fişi aç/Ücretsiz can çeviri girdileri katalog kontrolüne takıldı.
Bunlar düzeltildi, bütün23 model yeniden geçti. Takılı yalnız bu testlere ait
süreçler sonlandırıldı; başarısız loglar `initial/` içindedir, başarı sayılmadı.

Kullanıcı kaydı korunur; önizleme ayrı `/tmp/little-laundry-life-review/` kullanır.
