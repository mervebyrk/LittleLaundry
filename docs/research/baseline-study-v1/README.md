# Mevcut işler için insan ölçümü — baseline-v1

Durum: **protokol ve boş form hazır; insan ölçümü yapılmadı.** #7 açık kalır.
Bu kit #15'in gerçek süre girdisini hazırlar; simülasyon veya otomatik UI
kontrolleri katılımcı verisi yerine konmaz. Tek para/ödül/üretim fiyatları değişmez.

## Soru ve kapsam

Mevcut ücretli bakım (A) ile malzemesiz çorap işi (B), tamamlanma, aktif emek,
net altın ve gönüllü tekrar isteği bakımından nasıl ayrılıyor? Bu çalışma yeni
oyuncunun bölüm zinciri veya sonradan tasarlanacak arayüzün A/B testi değildir.
Ana teslim M kolunda ayrı gözlenir; atölye kozmetiği, gerçek reklam/IAP ve fiziksel telefon kabulü kapsam dışıdır.

5–8 gönüllü; isim/iletişim bilgisi yerine P01–P08. Yeni/deneyimli oyuncu karışımı
kaydedilir. Kimseye bu kit aracılığıyla davet/mesaj gönderilmez. Katılım ve ekran
kaydı için önceden izin alınır; gereksiz kişisel bilgi toplanmaz. Kişi bazlı ham
ölçümler Git'e eklenmez; yalnız anonim toplu sonuç yayımlanabilir.

## Sabit build ve fixture

Aynı katılımcının iki kolunda aynı tam `build_sha`, cihaz, dil ve hareket ayarı
kullanılır. `schedule.csv` sırayı dengeler (A→B / B→A). Önce her işte bir kısa,
ölçüm dışı alıştırma yapılır; alıştırma için farklı session adı kullanılır.

Araştırma önizlemesi üretim UI/modelini kullanır; başlangıç **bilerek fixture**:
2 tarihsel teslim sayacı, bilinen `coffee:dried`, 100 altın, her üründen 4 doz,
açık ilk bölüm ve 600 saniyelik çalışan ana makine. Bölüm hedefleri kazanılmış
sayılmaz. Aynı başlangıç her kolda tekrarlanır. Ödüller ve sarf sonraki gerçek
oyuncu eylemlerinden gelir. Bu stok/cüzdan seviyesi **stok kaygısı ölçümünü sınırlı
kılar**; gerçek kıtlık dengesi veya bölüm erişimi sonucu çıkarılmaz.

Gerçek oyuncunun kaydı/ayarları kullanılmaz; her kişi/session/kol ayrı `/tmp`
dizinine ve preview tercihlerine yazar. Gerçek reklam/satın alma/bildirim kapalı.
Otomatik süre kısaltma, F8/F9 tamamlatma veya otomatik çözüm yoktur. 600 saniyelik
makine yalnız karşılaştırmayı aynı fırsat penceresinde tutan fixture'dır;
üretim bekleme süresi veya insan süresi ölçümü diye raporlanmaz.

Repo kökünden, commit edilmiş test sürümünde:

~~~sh
python3 tools/launch_baseline_study.py --participant P01 --arm A --session measured-01
python3 tools/launch_baseline_study.py --participant P01 --arm B --session measured-01
~~~

İkinci katılımcıda önce B sonra A açılır. Mevcut session asla sıfırlanmaz;
tekrarlama gerekiyorsa yeni session adı ve gerekçe kullanılır. İki kolda da wash
UI hazır olduğunda moderatör görevi okur. Katılımcı A'da **Bakım işi**, B'de
**Çorap eşle** girişine kendi dokunur. Tek işi bitirip ana makineye dönmesi istenir.
Başka yeni iş/alışveriş/reklam açılmaz. Kaynak ve fixture bilgisi session/fixture
JSON'larında bulunur; bunlar insan sonucu içermez.

## Gözlem ve süre tanımı

Moderatör yorum/ipuçlarıyla çözümü yönetmez. Ücretsiz yardım/film istenirse izin
verir, `help_uses` sayar. Hata ve yardım kullanımı ana içerik hedefini geçersiz yapmaz.

- Başlat: görev okunduktan sonra katılımcının iş girişine ilk dokunması.
- Bitir: tek iş ödendiğinde ve katılımcı ana makineye döndüğünde; vazgeçerse o an.
- `active_s`: karar, okuma, dokunma ve araç uygulama için geçen insan zamanı.
- `waiting_s`: insanın giriş yapamadığı gerçek sistem/animasyon beklemesi.
- `pause_s`: moderatör/telefon/kayıt arası gibi görev dışı kesinti.
- `wall_s`: ilk ve son olay arası toplam. Üç süre ayrık ve toplamları wall ile
  yaklaşık eşit olmalı; ölçülemeyen süre tahmin edilerek doldurulmaz.

`completed` true/false. Yarım bırakma da gözlemdir, silinmez; nedeni notes'a yazılır.
Bir kol hiç gözlenmediyse boşluğunu uydurmayın. Makine bitişi veya uygulama hatası
olursa oturumu bu durumla kaydedin; yeniden deneme ayrı session ve açık gerekçe.

## Cüzdan, sarf ve görüşme

Önce/sonra altın, gösterilen gerçek brüt ödül, paket nakdi ve kullanılan dozun
**kesirli yenileme değeri** kaydedilir. Doz zaten stoktan gider; sarf cüzdandan
ikinci kez düşülmez:

~~~text
wallet_after = wallet_before + gross + other_income - package_spend
net_gold = gross - consumed_cost
net_active_gold_per_min = net_gold * 60 / active_s
net_wall_gold_per_min = net_gold * 60 / wall_s
~~~

Bu fixture'da beklenen `other_income_gold=0`, `package_spend_gold=0`; farklılık
varsa sebebi kaydedilir ve geçerli protokol oturumu diye sessizce kabul edilmez.
Üretim katalog fiyat/doz değerinden sarf hesaplanır; paket fiyatı tamamen tüketildi
varsayılmaz. B'de sarf 0; ücretli bakımın kabul edilmiş ücreti değiştirilmez.

Görev sonunda katılımcıya sor:

1. Şimdi ne kazandın, hangi malzemeyi harcadın? (anlama notu)
2. Aynı işi tekrar yapmak ister misin? `replay_intent`: 1 hiç, 5 çok.
3. Malzeme bitmesi kaygısı duydun mu? `stock_anxiety`: 1 hiç, 5 çok.
4. Ana işe dönmekte veya sonraki adımı bulmakta nerede zorlandın?

## Form ve tamamlanma kapısı

`observer-form.html` yazdırılabilir Türkçe boş gözlem formudur.
`sessions.csv` yalnız başlıktır; örnek/sentetik insan satırı içermez. Her kişi ve kol
bir asıl satır; `included=true`. Dışlanan/yeniden denenen gözlem ham dosyada
`included=false` ve notes içinde gerekçeyle korunur; sessizce silinmez. Asıl satırda ilk kol `order_position=1`, ikinci 2. `device` anonim model/OS etiketi,
`language` tr/en, `motion` normal/reduced, `experience` new/returning; süre ve para
sayıları noktalı ondalık, completed true/false. errors/help_uses negatif olmayan
sayı; niyet/kaygı 1–5. Aynı veriyi çift satır olarak eklemeyin.

5–8 kişinin iki kol gözlemi ve sınırlılıkları olmadan #7 tamamlanmaz. Çıktı anonim
karşılaştırma tablosu, yöntem, örneklem ve önerilen küçük karar; hiçbir sonuç
“retention/gelir artışı kanıtlandı” diye sunulmaz. #15 bu verilerden ayrı rapor üretir.
Geçmiş otomatik test sayıları burada yeni insan sonucu gibi kullanılmaz.

## #15 için ayrı M ana sipariş kaydı

Ana siparişin gerçek süre/net gelir girdisi ayrıca `main-sessions.csv` dosyasına
kaydedilir; A/B karşılaştırmasına karıştırılmaz. Aynı 5–8 kişide önce normal ilk
ana sipariş (M), sonra A/B alıştırmaları ve dengelenmiş A/B ölçümü uygulanır.

~~~sh
python3 tools/launch_baseline_study.py --participant P01 --arm M --session measured-01
~~~

M, normal yeni oyuncu state'iyle açılır: 12 altın ve üretimdeki başlangıç stoğu;
öğrenilmiş tarif, ekstra stok/altın, faz atlama veya hızlandırılmış makine yoktur.
Ad/reklam/bildirim yine kapalı, kayıt/ayar yine ayrıdır. İlk Oynamaya başla
dokunuşundan teslim fişi/bölüm açılışı görünene veya vazgeçmeye kadar ölçülür.
Gerçek öğretim/yardım ve gerçek makine beklemesi gözlemin parçasıdır.

Aynı CSV sütunları kullanılır: arm=M, order_position=1. M başlangıç bakiyesi12;
raf kurtarması/paket alımı gerekirse gerçek başka gelir/paket nakdi ve nedeni
ayrıca yazılır. Sıfır ödemeli gerçek teslim completed=true olabilir; ödül
uydurulmaz. M net görev getirisi ve oturumdaki kurtarma geliri ayrı yorumlanır.
A/B için100-altın/eşit stok fixture kısıtı aynen geçerlidir. Her iki dosya da
başlangıçta yalnız başlık içerir; doldurulmadan insan verisi sayılmaz.

## Stok denetim sayfası

`inventory.csv` ayrıca boş doz/paket çalışma sayfasıdır. Her kişi/oturum/kol/ürün
için ilk stok, son stok, kullanılan doz ve gerçekten alınan paket ayrı yazılır.
Başlangıç kataloğu fixture.json'dadır; son stok ayrı progress.json kaydıyla
karşılaştırılır. Henüz ilk girişini yapmayan M oturumunda kayıt yoksa tahmin etmeyin.

~~~text
stock_after = stock_before + packages_bought * package_doses - used_doses
consumed_cost_gold = sum(used_doses * package_price_gold / package_doses)
package_spend_gold = sum(packages_bought * package_price_gold)
~~~

Ücretsiz başlangıç dozu da yenileme değeriyle sarfa girer; mevcut stokun tamamı
harcandı varsayılmaz. Bu sayfa insan analizinin gözden geçirmesine eşlik eder;
ana CSV analiz aracı stok sayfasını otomatik doğrulamış sayılmaz. İsimsiz ham stok
sayfasını da repo dışında saklayın.
