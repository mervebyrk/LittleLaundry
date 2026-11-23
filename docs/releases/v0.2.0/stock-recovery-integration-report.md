# #56 stok kurtarma birleşimi ve regresyon

23 Kasım 2026. Kullanıcı önce kurtarma akışını anlaşılır buldu; bu yalnız ekran
kabulü olarak kaydedildi. Ardından açıkça release birleşimini istedi.

## Gerçek entegre kaynak

- Önceki release: `7336330cc475e44cc02eb00b6fb02a7a9e593b08`.
- Onaylı PR #56 başı: `184d0c529edad389cbb0dec16c357f9354bc4e30`.
- Gerçek merge: `3da343761a58bdb0d054c9f0a34e1ba594b1c1b3`.
- Üretim uygulaması: `39f792b`; önceki23 Kasım #51–#54 entegrasyonları korunur.
- PR #55 tarihî varyant devamı açık kaldı; bu birleşime dahil edilmedi.

Stok bekleyen ücretli bakım artık gerçek raf kazancıyla ürün alıp aynı müşteriye
ve adıma dönebilir. Paket bütçesi tamamlanınca yeni kurtarma sunulmaz; gerçek
ana rezerv/yan talep birlikte hesaplanır. Makine bitişi ve kayıt devamı korunur.

## Birleşmiş kaynakta çalıştırılan komutlar

```sh
python3 tools/run_model_regressions.py --output /tmp/ll-nov23-stock-release-models --timeout 240
python3 tools/run_ui_regressions.py --output /tmp/ll-nov23-stock-release-native --tests test_paid_stock_recovery_ui.gd test_optional_work_switch_ui.gd test_final_chapter_chain_ui.gd --timeout 900
```

Model22/22 geçti. Yeni stok modeli483/0. Native kurtarma264/0,3 senaryo;
yan iş geçişleri70/0. Altı bölüm zinciri1458/0,10 gerçek sipariş ve16 diskten
yeni sahneyle geçti. Toplam1792/0 native kontrol; her üç grup0 çıkışıyla bitti.

Kanıt dizini `docs/testing/stock-release-integration/`. Önceki PR paketinin783
native kontrolü kaynak39f792b'ye aittir; bu birleşim koşularına eklenerek
aynı kaynakta yeniden test edilmiş gibi sunulmaz.

## Sınırlar ve durum

Bunlar macOS Godot4.6.3 ile otomatik render/InputEvent testidir; insan/telefon
kabulü değildir. Altı bölüm ana zincirinde gerçek bakım, satın alma, teslim ve
diskten yeni sahne kullanılır. Yalnız test animasyonu/makine süresi kısaltılır;
cihaz veya insan aktif süre ölçümü değildir. Stok kurtarma fikstüründe ilk erişim,
sepet ve uzun makine süresi açıkça test verisidir; sonraki altın/paket/dozlar
oyun eylemlerinden gelir.

Geniş #8/#5 hâlâ açık: diğer türler, ortak rastgele talep, çoklu ana sipariş
rezervi ve uzun dönem denge bu birleşimde tamamlanmadı. Yeni sınırlı model
araştırması #57 tamamlandı/atanıp kapatıldı; PR #58 ayrıca açık ve release'e
alınmadı. Bu araştırmanın23 model sonucu release'in22 grubuyla karıştırılmaz.

Main `11f8ef8` ve kullanıcının kirli release-workflow dosyası korunur. Yeni
issue/release branch'lerinde upstream yok. Main merge, sürüm etiketi ve yayın
yapılmadı. Eski189fc01 Android QA APK bu kaynağı içermez. Fiziksel cihaz
engelleri #46'da hâlâ açık; otomatik test bunların yerine geçmez.
