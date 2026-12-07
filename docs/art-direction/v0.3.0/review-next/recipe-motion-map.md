# Tarif adımına göre hareket eşlemesi — #67

Kaynak: `scripts/stain_catalog.gd`, SHA256`f5faff9d3d71218ad1fcabe9e2e0c93212cf92ea4fc14e993fcd6abb31c876f9`.
Katalogdan12 varyant ve10 eylem çıkarıldı. Bu oyun içeriğinin görsel sözleşmesidir;
gerçek dünyada temizlik önerisi değildir. Tarif, ürün, tekrar ve ceza değiştirilmedi.

| Leke / varyant | Giysi | Birinci adım | İkinci adım |
|---|---|---|---|
| Kahve / Kurumuş | white_shirt | `soften` · glycerin | `dab` · liquid_soap ×3 |
| Kahve / Taze | white_shirt | — | `dab` · liquid_soap ×2 |
| Kırmızı şarap / Taze | white_shirt | `sprinkle` · salt | `soak` · oxygen_bleach |
| Kırmızı şarap / Sabitlenmiş | white_shirt | `soften` · glycerin | `soak` · oxygen_bleach |
| Çim / Kot | jeans | `dab` · alcohol | `rub` · gall_soap ×2 |
| Yağ / Pamuk | tshirt | `sprinkle` · talc | `rub` · liquid_soap ×2 |
| Yağ / Yün | wool_sweater | `sprinkle` · talc | `dab` · liquid_soap ×2 |
| Mürekkep / Pamuk | white_shirt | `dab` · alcohol | `rinse` · liquid_soap |
| Mürekkep / İpek | silk_blouse | `dab` · glycerin | `rinse` · liquid_soap |
| Çamur / Kot | jeans | `brush` · gall_soap | `paste` · baking_soda ×2 |
| Ter sarısı / Pamuk | white_shirt | `paste` · baking_soda | `rinse` · vinegar |
| Pas / Pamuk | white_shirt | `squeeze` · lemon | `sun` · salt |

## Hareketin kaynağı

Leke adı tek başına hareket seçmez: aynı yağ lekesi pamukta ovma, yünde tamponlama
ister. `current_step.action_id` ve kumaş/varyant ürünle birlikte hangi görseli
oynatacağını belirler. Katalog dışı varsayılan fırçalama yoktur.

| Eylem | Araç | Normal sunum önerisi | Azaltılmış hareket |
|---|---|---|---|
| `soften` · Yumuşat | Tarif ürünü damlası / sakin lokal ıslanma | Damla temasında leke kenarı yumuşar; sıcak su/bekleme sayacı eklenmez. | Sabit lokal ton/geçiş; hareketli damla yolu yok. |
| `dab` · Tamponla | Yumuşak katlı bez / tampon | Kısa dikey bas-kaldır; yana ovalama yok. Mürekkepte katalog yönü kenardan ortaya. | Araç sabit; lokal renk aktarımı/durum geçişi. |
| `sprinkle` · Serp | Dozluk / toz serpici | Az miktarda parçacık lekenin üzerinde yerleşir; leke hâlâ görünür. | Parçacık uçuşu yerine sabit toz örtüsü kısa geçişle görünür. |
| `soak` · Beklet / ıslat | Mevcut eylemin su/ıslanma temsili | Yavaş lokal yayılma; yeni kase hazırlama veya gerçek bekleme mekaniği yok. | Sabit ıslanma alanı ve metin; dalga/pan yok. |
| `rub` · Ov | Tarifin kumaşına uygun yumuşak bez / uygulayıcı | Kısa düşük genlikli ileri-geri yol; yün için doğru yol olarak gösterilmez. | Araç konumu sabit; aynı model hedefinde lokal değişim. |
| `rinse` · Durula | Ölçülü su akışı temsili | Az, yönü anlaşılır akış ve ürün/leke katmanında modele bağlı değişim. | Sabit durulama işareti ve kısa lokal geçiş; akış yolu yok. |
| `brush` · Fırçala | Ahşap sırtı üstte, kılları kumaşa dönük fırça | Çamurlu kotta kıllar temas ederek kuru parçaları kenara taşır; sap kumaşa sürtmez. | Fırça sabit; birkaç tortu görünürlüğü/durum geçişi. |
| `paste` · Macun uygula | Hazır tarife ait macun / yumuşak uygulayıcı | İnce bir kat hedef alan üzerinde yayılır; yeni karışım/ölçü sorusu yok. | İnce kat sabit yerinde kısa geçişle görünür. |
| `squeeze` · Sık | Tarife ait ürünün sıkma/damla temsili | Kısa sıkma ve ölçülü damla; ürün veya doz değişmez. | Sabit ürün/temas işareti, lokal etki. |
| `sun` · Güneşe bırak | Tarif adımına ait yumuşak ışık işareti | Hafif sıcak ışık geçişi; hava olayı veya makine/kurutma süresini atlama yok. | Sabit güneş işareti ve kısa yerel aydınlık geçişi. |

## Fırça yönü ve önceki hatanın düzeltmesi

Önceki kahve-fırça storyboardu iki nedenle geçersiz: kahvenin eylemi fırçalama
değil tamponlama; fırça örneğinde kıllar temas etmiyordu. Eski görsel yalnız
hata geçmişidir, üretim referansı olarak kullanılamaz. Yeni çamurlu kot örneğinde
ahşap sırt üstte, kıl uçları altta kumaşta, sap temas yüzeyinden yukarıdadır.

Girdi/model/kayıt/ödül davranışı animasyondan bağımsızdır. Aynı model sonucu normal
ve azaltılmış sunumda korunur. Süreler eylem bazında prototipte denenir; önceki
660/140 ms sayıları bütün tariflere onaylanmış standart değildir.
