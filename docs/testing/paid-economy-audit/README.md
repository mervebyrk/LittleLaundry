# #57 model araştırması kanıtı

Uygulama/rapor kaynağı `528a8d5`. Taban `3da3437`, branch `issue/57-paid-economy-audit`. Üretim kodu/UI değişmez.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --log-file /tmp/ll-paid-economy-audit.log --script res://tools/simulate_paid_economy.gd
python3 tools/run_model_regressions.py --output /tmp/ll-paid-economy-models --timeout 300
```

İlk bağımsız koşu4 satır iki kez/180 ücretli iş/11646 kontrol/0 hata.
Yeni modelde her ücretli adımda gerçek JSON kayıt çözücüsüyle aynı müşteri,
ücret, tüketim ve cüzdan kontrol edilir. Başlangıç erişimi/sepeti deneyimli
oyuncu fikstürüdür; sonraki adımlar gerçek oyun eylemleridir.

Bu araç/model araştırmasıdır. Diskten native yeni sahne veya fiziksel insan
oynanışı testi olarak sunulmaz. Yeni arayüz eklenmedi; release regresyonu
ayrı kaynak ve kanıt olarak raporlanır. İnsan süresi0 sayılmamış; model aktif
hareketlere süre atamamıştır. Bu nedenle dakika başına gelir hesaplanmaz.

Final:23/23 model grubu hatasız. Rapor sunumuna bakım brüt/sarf/net satırları eklendikten sonra simülasyon ayrıca yeniden çalıştı:11646/0. `summary.json` tüm grupları, `simulate_paid_economy.gd.out` ve `final-report.log` gerçek tamamlanmayı gösterir. Başarısız test koşusu olmadı.
