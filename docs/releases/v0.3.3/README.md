# Little Laundry v0.3.3 — Release dalı

14 Aralık 2026. Taban, `main` ve önceki `release/v0.3.2` ortak commit’i
`11fcdf2f6741d393e6a4759e7a636c2985954597`. Test edilen uygulama
commit’i `a643feaa320a302d12c3b21755cdb6057f327491`. Aşağıdaki her
madde dalının son commit’i `release/v0.3.3` geçmişindedir.

| Madde | PR | Teslim | Madde ucu | Release birleşimi |
| --- | --- | --- | --- | --- |
| [#127](https://github.com/mervebyrk/LittleLaundry/issues/127) | [#128](https://github.com/mervebyrk/LittleLaundry/pull/128) | Godot 4.7.2 geliştirme araçları | `603c3c8` | `bc43454` |
| [#67](https://github.com/mervebyrk/LittleLaundry/issues/67) | [#129](https://github.com/mervebyrk/LittleLaundry/pull/129) | Taslak A üretim sözlüğü ve görsel karşılaştırma | `cc3c4e1` | `f9d52fb` |
| [#88](https://github.com/mervebyrk/LittleLaundry/issues/88) | [#130](https://github.com/mervebyrk/LittleLaundry/pull/130) | Ortak ses ve dokunsal geri bildirim | `22a91c0` | `7d0dced` |
| [#131](https://github.com/mervebyrk/LittleLaundry/issues/131) | [#132](https://github.com/mervebyrk/LittleLaundry/pull/132) | Ürün etiketi ve yazı oranları | `555b57c` | `6f3b39b` |
| [#133](https://github.com/mervebyrk/LittleLaundry/issues/133) | [#134](https://github.com/mervebyrk/LittleLaundry/pull/134) | Ekran oranı ve dokunma hedefleri | `0aebda4` | `d391b1f` |
| [#135](https://github.com/mervebyrk/LittleLaundry/issues/135) | [#136](https://github.com/mervebyrk/LittleLaundry/pull/136) | Dikiş ve raf dizme hareketi | `5c234bf` | `8fda540` |
| [#137](https://github.com/mervebyrk/LittleLaundry/issues/137) | [#138](https://github.com/mervebyrk/LittleLaundry/pull/138) | Arka planda Godot görsel testleri | `4959cca` | `0f8649f` |
| [#69](https://github.com/mervebyrk/LittleLaundry/issues/69) | [#139](https://github.com/mervebyrk/LittleLaundry/pull/139) | Atölye dekoru, sahiplik ve kayıt | `cc9dbbc` | `b268e55` |
| [#10](https://github.com/mervebyrk/LittleLaundry/issues/10) | [#140](https://github.com/mervebyrk/LittleLaundry/pull/140) | İsteğe bağlı sipariş bonusu | `7f915b6` | `2cea7a4` |
| [#84](https://github.com/mervebyrk/LittleLaundry/issues/84) | [#141](https://github.com/mervebyrk/LittleLaundry/pull/141) | Yerel ekonomi olay modeli ve JSON test kaydı | `22ff14c` | `4a10e11` |
| [#73](https://github.com/mervebyrk/LittleLaundry/issues/73) | [#142](https://github.com/mervebyrk/LittleLaundry/pull/142) | Tarif teslim ustalığı | `01243e6` | `144a2e4` |
| [#13](https://github.com/mervebyrk/LittleLaundry/issues/13) | [#143](https://github.com/mervebyrk/LittleLaundry/pull/143) | Altın ödülü ve eski doğrulanmış satın alma hakları | `0d31f86` | `a643fea` |

#88, #67’den sonra. #135, #133’ten sonra alındı. #69, #10 ve #73
birleştirilirken ortak İngilizce çeviri tablosundaki bütün yeni anahtarlar
korundu. #84 yerel model ve fixture teslimidir. Android cihaz ve paket
işleri destek kapsamı beklemesindedir.

## Birleşik regresyon

Godot 4.7.2 macOS/OpenGL, `release/v0.3.3` aynı kod commit’i.

- `tools/run_game.sh --headless --script tools/run_tests.gd` 37 grup geçti.
- Kayıt ve göç 308 kontrol, ödül sözleşmesi 147, raf modeli 235, bonus
  modeli 52, dekor modeli 28, ustalık modeli 19, olay defteri 49, ses ve
  titreşim modeli 11 kontrol geçti. Sipariş üretimi 2048 garantili
  sepeti ve tam teslim modeli ayrıca geçti.
- Godot başlatıcıları `GODOT` geçersiz kılmasıyla 4.7.2 sürümünü
  bildirdi. Varlıklar temiz proje taramasında içeri aktarıldı.
- Dokuz render edilmiş gerçek girdi koşusunda toplam 1010 kontrol
  hatasız. Ekran ölçüleri 150, ürün etiketi 92, dikiş ve raf hareketi 43,
  raf yerleşimi 186, ses ve titreşim 39, altın 50, teslim ustalığı 109,
  sipariş bonusu 176 ve dekor 165 kontrol.
- Leke konumu 36, dört müşteri işi 19.334, ortak sipariş erişimi 199
  ve ürün/can politikası 31 kontrolü geçti. Başlangıç ekonomisi 10
  siparişte 192 altın paket harcaması ve 490 bakiye ile tamamlandı.

- `tools/run_game.sh --script tools/test_final_chapter_chain_ui.gd`
  bütün altı bölümü gerçek girdilerle tamamladı. 1.440 kontrol,
  0 hata, 10 sipariş ve 16 kayıt sonrası yeniden açılış. Bölüm 6
  başında bonus hedefi atlanarak sipariş ve bölüm hedefi normal işlendi.

GitHub’da 12 PR bu dala birleşti. 11 madde kabul kapsamıyla kapandı.
#84’ün yerel model ve JSON test paketi sürüme alındı ve model maddesi açık.

Görsel test dosyaları `/tmp/littlelaundry-rollup.3vRMBp/evidence/` ve
`/tmp/ll-final-chapter-chain-ui/` konumlarında. Testler otomatik Godot girdileridir.
