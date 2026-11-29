# Mevcut işlerin gerçek insan verisini analiz etme

#15 teknik hazırlığıdır. #7'nin insan gözlemleri olmadan ölçülmüş denge sonucu
üretilmez ve iki issue da otomatik kapatılmaz. Araç yalnız Python standart
kütüphanesini kullanır; gerçek para ödemesi veya harici veri gönderimi yapmaz.

## Kullanım

#7'nin `docs/research/baseline-study-v1/README.md` protokolünü ve boş CSV şemasını
kullan. Her katılımcı A/B kolunu aynı tam build SHA, cihaz ve ayarlarda gözlemlesin.
5–8 çift ve sıra dengesi gerekir. Kişi bazlı ham dosyayı repo dışında tut.

~~~sh
python3 tools/analyze_baseline_study.py /tam/yol/gercek-sessions.csv \
  --source human --output /tmp/little-laundry-baseline-report.json
~~~

- `ready_for_manual_review`: yapısal veri kapıları geçti; sonuçların insan
  tarafından yorumlanması gerekir, araştırma/issue otomatik tamamlanmaz.
- `incomplete_human_observations`: çift/örneklem/sıra eksik; çıkış 2.
- `no_human_data`: boş şablon; çıkış 2, sayısal gözlem uydurulmaz.
- `synthetic_only`: yalnız test girdisi; insan sonucu sayılmaz.
- Geçersiz sayı, farklı build/ayar, tekrar dahil edilmiş kol veya cüzdan
  korunumu hatası: hata ve çıkış 2; geçerli rapor gibi sunulmaz.

`--source synthetic` sadece doğrulama fixture'ları içindir. Bu kaynak asla gerçek
insan incelemesine uygun veri diye işaretlenmez. Testler:

~~~sh
python3 tools/test_analyze_baseline_study.py
~~~

## Hesap ve sınırlar

Cüzdan farkı = brüt + başka gelir − paket nakdi. Dozların kesirli yenileme değeri
cüzdandan tekrar düşülmez. Net altın = brüt − sarf değeri; aktif ve toplam duvar
zamanına göre oranlar ayrı hesaplanır. Ara/gerçek bekleme ayrı kaydedilir. Mevcut
baseline-v1 eşit fixture'ında başka gelir/paket alımı yoktur; bunu ihlal eden
asıl oturum geçerli karşılaştırma diye sessizce alınmaz.

Para hesabı `Decimal` ile yapılır. Ücretsiz B kolunda sarf 0; yarım bırakılan
geçerli girişim, gerçekleşen sarfıyla ve tamamlanmama bilgisiyle kalır. Eksik
istek/kaygı puanı 0 yapılmaz. Özetler anonim topludur; gerçek katılımcı notları
rapora otomatik taşınmaz. Ham CSV ve kişisel veriler Git'e konmaz.

Rapor medyanları, A−B eşli farkları, tamamlama/hata/yardım ve yanıt sayısını sunar.
Küçük pilot nedensel retention/gelir kanıtı değildir. #15'in karar raporunda
örneklem ve build, A/B görevleri, fixture sınırlılıkları, stok/efor yorumları ve
önerinin gerekçesi ayrıca yazılır. Üretim fiyatları bu araçla değiştirilmez.

Kapsam dışı: yeni kozmetik fiyatları (#85), iki sipariş amortismanı (#107),
reklam/paket duyarlılığı (#94) ve gerçek yayın kohortu (#106).

## M ana sipariş raporu

Aynı 5–8 kişinin ilk normal teslimi ayrı CSV'de, `arm=M`, `order_position=1`,
başlangıç12 altın ile incelenir. A/B gözlemlerinden önce yapılır.

~~~sh
python3 tools/analyze_baseline_study.py /tam/yol/gercek-main-sessions.csv \
  --mode main --source human --output /tmp/little-laundry-main-report.json
~~~

M, sıfır ödemeli gerçek teslimi geçerli kabul eder. Paket alımı ve kurtarma geliri
cüzdan denkliği içinde ayrıca doğrulanır. `net_gold` ana görev brütü eksi tüm
kaydedilen sarftır; `net_session_gold` buna gerçek diğer geliri ekler. Paket nakdi
sarf değeriyle ikinci kez gider yazılmaz. Her iki net değer için aktif/duvar oranı
ayrı verilir. Kurtarma görevlerinin sarfını da consumed_cost_gold içine dahil edin;
notes içinde ayırın. M raporunda A−B farkı yoktur.

İki raporu ancak aynı build ve katılımcı grubu ile birlikte yorumlayın. Tek dosyanın
`ready_for_manual_review` olması #15'in tüm verisinin veya karar raporunun hazır
olduğu anlamına gelmez. İki boş şablon da `no_human_data` döndürmelidir.
