# Little Laundry · Oyun sistemi kılavuzu

Bu kılavuz, ekibe oyunun **nasıl çalıştığını** şemalarla anlatır: oyuncunun döngüsü, sipariş durum makinesi, yıkama ve makine kiralama, ekonomi, zaman ve kodun katmanları. Kesin sayıların ve tüm kuralların kaynağı [`docs/game-rules.md`](game-rules.md), gelir ilkeleri [`docs/economy-and-liveops.md`](economy-and-liveops.md) belgesidir. Buradaki sayılar Eylül 2026 itibarıyla koddaki sabitlerle aynıdır.

Aynı kılavuzun çizilmiş şemalı, paylaşılabilir sayfası: [Little Laundry Sistem Kılavuzu](https://claude.ai/artifact/86tLVzs3fNpqhq6HZtxsC2). Sayfa özeldir; açabilmek için sahibinin paylaşması gerekir.

## 1. Tek bakışta

Oyuncu küçük bir çamaşırhane işletir. Her siparişte bir müşteri sepet getirir; lekeli parçalar temizlenir, bütün sepet ayrılır, yıkanır, kurutulur, katlanır ve teslim edilir. Hatalar yalnız ilgili parçanın **temizlik yüzdesini** ve ücretini düşürür; teslimat hiç geri çevrilmez. Kazanılan altın ürünlere, kalıcı istasyonlara, ekipmana ve **süreli kiralık makinelere** harcanır.

```mermaid
flowchart LR
    A[Yeni sipariş<br/>müşteri + sepet] --> B[Leke bakımı<br/>Hisset · Formül · Hazırla]
    B --> C[Renklerine ayır]
    C --> D[Sırayla yıka<br/>her yük 3 dk]
    D --> E[Kurut]
    E --> F[Katla]
    F --> G[Teslim<br/>parça başı ödeme]
    G --> H[(Altın)]
    H --> I[Harca<br/>ürün · askı/raf · ekipman · makine kirası]
    I --> A
    D -. beklerken .-> S[Hızlı bakım işi<br/>+12 altın]
    S -.-> H
```

**Tasarım ilkeleri** (kodda korunur): sıradan dokunuş (yanlış hareket, sepet, katlama) can götürmez; can kıyafeti bozan hatalarda (yanlış ürün, yanlış kurutma, ipek/yünde alkol-limon, hassas yükü Normal programda yıkamak, sıcak su), yanlış kumaş seçiminde ve çok kötü teslimde gider, siparişte en fazla 2. Can kuralı sürpriz olmaz: yeni kurallar ilk karşılaşmada bir kartla anlatılır ve o sipariş yalnız uyarır. Bekleme tek başına baskı aracı değildir, makine çalışırken yapılacak iş vardır; ödül, fiyat ve süre işlemden önce görünür; reklam ödülü yalnız tamamlanma callback'inden sonra verilir. Oyun içi metinler oyuncuya doğrudan konuşan kısa cümlelerdir; zor bir adım metinle değil gösterimle öğretilir.

## 2. Sipariş durum makinesi

Bütün sipariş, `game_state.gd` içindeki tek bir `phase` alanıyla yürür. Arayüz bu alana bakıp ekranı çizer; oyuncunun her hamlesi `GameState` üzerinde bir fonksiyon çağırır.

```mermaid
stateDiagram-v2
    [*] --> feel
    feel --> formula: identify_fabric · kumaş seçildi (yanlışsa 1 can)
    formula --> prepare: continue_from_formula (leke çıktı)
    prepare --> feel: flip_garment · sıradaki parçanın kumaşı yeni
    prepare --> formula: flip_garment · sıradaki parçanın kumaşı tanınıyor
    prepare --> sort: flip_garment · son lekeli parça
    sort --> wash: sort_current · tüm parçalar sepette
    wash --> dry: refresh_time · tüm yükler hazır ve açık yan iş yok
    dry --> fold: dry_current · tüm parçalar
    fold --> delivery: fold_current · son kat
    delivery --> feel: reset() · en az 1 can, kumaş yeni
    delivery --> formula: reset() · kumaş tanınıyor
```

| Aşama (`phase`) | Oyuncu ne yapar | Çağrılan fonksiyon | Hata bedeli (o parçaya) |
|---|---|---|---|
| `feel` Hisset (yalnız yeni kumaşta) | Dört testten en fazla ikisini seçip yapar, kumaşı seçer; lamba varsa etiketi okur | `perform_fabric_test`, `identify_fabric`, `use_lamp` | −5 ve **1 can** |
| `formula` Lekeyi Çıkar (leke formülü) | Ürün → hareket → ürün → hareket (gerekirse tekrarlı) | `apply_formula`, `perform_stain_action` | Yanlış ürün −5, 1 doz ve **1 can**¹, yanlış hareket −8, sıcak su −12 ve **1 can**, ipek/yünde alkol-limon −15 ve **1 can** |
| `prepare` Hazırla | Cep, kapama, etiket, ters çevirme | `flip_garment` | — |
| `sort` Renklerine Ayır | Parçayı Beyaz / Renkli / Koyu sepete koyar | `sort_current` | −12 |
| `wash` Sırayla Yıka | Açıktan koyuya yük seçer, programı seçer | `select_wash_group`, `run_wash_program` | Yanlış sıra −15, yanlış program −18 (yükteki tüm parçalara); hassas yükü Normal programda yıkamak ayrıca **1 can**. Her yük için bir kez kesilir² |
| `dry` Kurut | Güneşte / gölgede / düz | `dry_current` | −10 ve **1 can**¹ |
| `fold` Katla | Ok yönünde kaydırır | `fold_current` | −5 |
| `delivery` Teslim | Fişi görür, yeni sipariş alır | `reset` | — |

¹ Bildirilen kural (`TOLD_LIFE_RULES`): kuralın anlatıldığı sipariş yalnız uyarır, sonraki bütün siparişlerde can gider (bölüm 3).
² Yanlış seçim yükü başlatmaz; aynı hatanın tekrarı yalnız hatırlatır (`charged_wash_mistakes`, `_charge_wash_mistake`).

**Leke formülünün alt adımları** (`stain_step`): `0` 1. ürün → `1` 1. hareket → `2` 2. ürün → `3` 2. hareket (`action_repeats` kez) → `4` tamam. Taze kahve gibi tek adımlı lekeler doğrudan `2`'den başlar.

**Yeni leke:** `cleaned_variants` o varyantı içermiyorsa `is_new_stain()` doğrudur. Bu durumda `main.gd` tarif şeridini gösterir ve ilk adımda (`stain_progress == 0`) tarif canlandırmasını bir kez açar; anahtar sipariş tohumu + lekeli parça sırasıdır, böylece ekran yeniden çizilince tekrar açılmaz. Leke tamamen çıkınca (`_record_clean`) varyant listeye eklenir ve kayda yazılır.

**Yıkama programı** yükün içeriğine bağlıdır: yükte tek bir hassas parça (ipek, yün) varsa Hassas, yoksa Normal (`load_program`).

### Hisset: yeni kumaş, iki test, tek karar

Hisset yalnız oyuncunun henüz tanımadığı bir kumaş gelince çıkar. Lekeli parça kumaşını söylemeyen adıyla gelir (Gömlek, Bluz, Tişört, Kazak, Pantolon). Oyuncu dört testten **en fazla ikisini** kendisi seçer ve hareketi kıyafetin üstünde yapar (`fabric_probe.gd`); hareket sürerken kumaş gerçek davranışını gösterir, bitince özellik açılır.

| Test | Hareket | Pamuk | İpek | Yün | Kot kumaşı |
|---|---|---|---|---|---|
| Sık | basılı tut | ince | ince | kalın | kalın |
| Su damlat | basılı tut | emer | boncuklanır | boncuklanır | emer |
| Avuçla | biraz daha uzun basılı tut | ılık | serin | sıcak | ılık |
| Işığa tut | kaydır | mat | parlak | mat | mat |

Sık ve Su damlat birlikte her kumaşı kesin söyler, biri tek başına söylemez; Avuçla ve Işığa tut yalnız ipeği ya da yünü tek başına ayırır. Hangi iki testin seçildiği, kumaşın kesin bulunup bulunamayacağını belirler.

```mermaid
flowchart LR
    P{Lekeli parça<br/>kumaş tanınıyor mu?} -- "evet" --> F[Lekeyi Çıkar<br/>leke formülü]
    P -- "hayır" --> H[Hisset<br/>en fazla 2 test]
    H --> C{Kumaşı seç<br/>identify_fabric}
    C -- "doğru" --> K[Tanınan kumaş olur<br/>known_fabrics]
    C -- "yanlış" --> W[−5 ve 1 can<br/>gerçek kumaş söylenir]
    K --> F
    W --> F
```

- Tanınan kumaşlar `known_fabrics` listesinde tutulur ve kayda yazılır. Büyüteçli lambayla okunan kumaş da tanınmış sayılır.
- Yanlış seçimde leke gerçek kumaşa göre bakılır, ama kumaş tanınmış sayılmaz: bir sonraki sefer Hisset yine gelir. Teslim fişi "kumaş İpek, sen Pamuk dedin" yazar.
- Can sınırı geçerlidir: siparişte zaten 2 can gittiyse yanlış kumaş yalnız −5'tir.

## 3. Yüzde, ödeme ve can

- Her parça %100 başlar, cezalar yalnız o parçayı düşürür. Sipariş temizliği parçaların ortalamasıdır.
- Ödeme parça başınadır: lekeli 30, temiz 10 altın, yüzdesi kadar. Ortalama %20'nin altındaysa sipariş 0 öder.
- Can en fazla 5'tir, eksikse 30 dakikada bir ücretsiz dolar. Can 0 iken yeni sipariş başlamaz.
- Can kıyafet bozulunca, kumaş yanlış tanınınca ya da sipariş kaybedilince gider, her olayda 1:

| Olay | Yer (`game_state.gd`) | Ne zaman |
|---|---|---|
| İpek/yünde alkol ya da limon | `apply_formula` | Her zaman |
| Lekeye yanlış ürün | `apply_formula` → `_told_rule_life("product")` | Kural bildirildikten sonraki siparişlerde |
| Sıcak suyla lekeyi sabitlemek | `_penalize_wrong_move` | Her zaman (tuzak Uzman'da çıkar) |
| Hisset'te yanlış kumaş | `identify_fabric` | Her zaman |
| Hassas yükü Normal programda yıkamak | `run_wash_program` | Yük başına bir kez |
| Yanlış yerde kurutmak | `dry_current` → `_told_rule_life("drying")` | Kural bildirildikten sonraki siparişlerde |
| Siparişi %20'nin altında teslim etmek | `fold_current` | Her zaman |

- Hepsi `_lose_life` üzerinden geçer: siparişte en fazla 2 can (`MAX_LIVES_LOST_PER_ORDER`, `order_lives_lost`), can 0'ken ya da dev "Sınırsız can" açıkken can gitmez; can eksilince 30 dakikalık yenilenme sayacı başlar ve `life_lost` sinyali yayılır. Yanlış hareket, sepet ve katlama yalnız yüzdeyi düşürür; hızlı bakım işleri can götürmez.
- **Bildirilen can kuralları:** `announced_rules` kuralı, anlatıldığı siparişin `completed_orders` değeriyle tutar; `rule_armed(rule)` ancak o sipariş bittikten sonra doğrudur. Oyuncu ilk kez leke için ürün seçmeye ya da kurutmaya geldiğinde `main.gd` "Canını koru" kartını açar (`_maybe_rule_notice`); kural, oyuncu "Anladım"a dokununca kaydedilir (`_acknowledge_rule` → `announce_rule`), yani kartı göstermek oyun durumunu değiştirmez. Kart kaçırılırsa ilk hata kuralı kendisi bildirir ve "Bu seferlik uyarı" yazar.
- **Geri bildirim:** can gidince kalp sayacı kızarıp sallanır ve altından "−1" düşer (`_on_life_lost`). Ödemeli teslim konfetiyle kutlanır; %20 altı teslim hata geri bildirimi verir ve "1 can gitti" notu görünür.
- Arka arkaya iki sipariş %60'ın altında kalırsa sonraki siparişte seçenekler sessizce azalır (`order_assist`).

## 4. Yıkama ve makineler

Her yük **3 dakika** yıkanır (`WASH_DURATION_SECONDS`); ilk üç öğrenme siparişinde 15 / 45 / 90 saniye. Süreler gerçek zaman damgasıdır, oyun kapalıyken de ilerler.

Çamaşırhanede **3 makine** vardır:

| Makine | Durum | Nasıl açılır |
|---|---|---|
| Makine 1 | Sabit, oyuncunun | Her zaman açık |
| Makine 2 | Kiralık | 40 altın · 30 dk |
| Makine 3 | Kiralık | 40 altın · 30 dk, Makine 2'den bağımsız |

Bir siparişin en fazla üç yükü vardır (beyaz, renkli, koyu). Makine sayısı toplam bekleme süresini doğrudan belirler:

| Açık makine | 3 yükün yıkanması | Kira maliyeti |
|---|---|---|
| 1 | yaklaşık 9 dk (3 tur) | 0 |
| 2 | yaklaşık 6 dk (2 tur) | 40 altın / 30 dk |
| 3 | yaklaşık 3 dk (1 tur) | 80 altın / 30 dk |

### Kiralık makinenin yaşam döngüsü

Her kiralık makine (`rental_ends_at[slot]`) kendi saatiyle çalışır. Yeniden kiralama ve uzatma sınırsızdır; tek sınır, bir makinenin kalan süresinin 60 dakikayı geçmemesidir (`MACHINE_RENTAL_MAX_SECONDS`).

```mermaid
stateDiagram-v2
    [*] --> KiralikDegil
    KiralikDegil --> Kiralik: Kirala · 40 altın → 30 dk
    Kiralik --> Kiralik: Uzat · 40 altın → +30 dk (kalan ≤ 60 dk)
    Kiralik --> SonYuk: süre doldu, içinde yük var
    Kiralik --> KiralikDegil: süre doldu, makine boş
    SonYuk --> KiralikDegil: yük bitti
    KiralikDegil: Kiralık değil
    Kiralik: Kiralık · kalan süre görünür
    SonYuk: Kiralık · son yük
```

- Süre bitince makinedeki yük **yarıda kalmaz**; makine o yük bitene kadar ekranda "son yük" olarak durur, yeni yük almaz.
- Her iş hangi makinede çalıştığını tutar (`job.machine`). Bu yüzden süresi biten bir makinedeki yük, boştaki başka bir makineyi engellemez.
- **İş durumunu yalnız `refresh()` değiştirir.** `available_slots`, `running_count`, `visible_machines`, `frees_up_at` ve `order_is_ready` yalnız bitiş zamanına bakar (`is_running`), durumu değiştirmez. Böylece biten her yükü saniyelik `refresh_time` görür, `changed` yayar ve ekran yenilenir. Sorgular durumu değiştirdiğinde, yük biter bitmez arka plana geçişte bildirim planı yükü sessizce "hazır" yapıyor, yıkama ekranı boş makine varken "Yıkanıyor…" ekranında kalıyor ve gereksiz kiralama teklif ediyordu (`_test_wash_queries_do_not_finish_loads`).
- Yeni kiralama her zaman boştaki en küçük numaralı makineye gider. Yıkama ekranında yalnız kullanılabilen ya da içinde yük biten makineler çizilir; numaraları kaymaz (ör. yalnız Makine 1 ve Makine 3 görünebilir).
- **Satın alma noktaları:** Keşif aşamasından itibaren, açık makinelerin hepsi doluyken ve bekleyen yük varken yıkama ekranında "N. makineyi kirala" düğmesi çıkar (altın yetiyorsa). Çamaşır Odası'nda her kiralık makinenin kendi Kirala / Uzat düğmesi vardır.
- "Makine boşaldı" bildirimi, süresi dolmuş kiralık makinenin boşalmasını saymaz (`frees_up_at`).

### Beklerken: hızlı bakım işleri

Bir makine çalışırken (Çamaşırhane Yönetimi aşamasından itibaren) oyuncu yan leke işi alabilir. Yalnız daha önce temizlenmiş lekeler gelir, ana siparişin yüzdesini etkilemez, doz harcar ve bitince +12 altın verir. Sipariş başına kapasite `max(2, askı + katlama rafı − 1)`; açık yan iş varken yıkama bitse de kurutmaya geçilmez.

## 5. Ekonomi akışı

```mermaid
flowchart LR
    subgraph Kaynak[Altın kaynakları]
        O[Sipariş ödemesi<br/>30 / 10 × yüzde]
        Y[Hızlı bakım<br/>+12]
        M[Mağaza<br/>gold_250 · gold_700 · starter_bundle]
    end
    subgraph Harcama[Altın harcamaları]
        P[Ürün paketi<br/>8–35]
        K[Askı / katlama rafı<br/>kalıcı, 120–700]
        E[Ekipman<br/>tek sefer, 70–250]
        R[Makine kirası<br/>40 / 30 dk, tekrar tekrar]
    end
    O --> G[(Altın)]
    Y --> G
    M --> G
    G --> P
    G --> K
    G --> E
    G --> R
```

- **Tekrar eden harcamalar:** ürün paketleri (her uygulama 1 doz yer) ve makine kirası. Kalıcı olanlar askı/raf yükseltmesi ve ekipmandır.
- **Ürün bitince:** altınla paket al (her zaman görünür) → reklamla 1 doz (günde 3) → hak bitince "Mağazaya git". Haklar gece yarısı yenilenir, kalıcı kilit oluşmaz.
- **Reklamlar:** ürün dozu (günde 3) ve +1 can (sipariş başına 1, iki can reklamı arası 10 dk). Zorunlu ya da geçiş reklamı yoktur.
- **Gerçek para mağazası** üç siparişten sonra açılır; tüm ürünler tüketilebilirdir (altın, can, başlangıç paketi, her ürün için raf doldurma).

## 6. Aşamalar ve açılan alanlar

Aşama yalnız tamamlanan sipariş sayısından hesaplanır (`progression_rules.gd`).

| Aşama | Sipariş | Parça | Lekeli | Yeni açılan |
|---|---|---|---|---|
| İlk Gün · Rehberli | 0 | 1 | 1 | Cevaplar baştan vurgulanır; yanlış ürün ve kurutma kural kartları (bu sipariş yalnız uyarır); yıkama 15 sn |
| Temel Bakım | 1 | 3 | 1 | Temizlik Dolabı; yıkama 45 sn |
| Çamaşırhane Yönetimi | 2 | 5 | 1 | Çamaşır Odası, hızlı bakım işleri; yıkama 90 sn |
| Keşif | 3–7 | 5 | 1 | Mağaza, reklam teklifleri, makine kiralama teklifi; tam 3 dk yıkama; her siparişte yeni leke (tarif canlandırmasıyla) |
| Usta | 8–14 | 5 | 1–2 | Kumaş varyantları, ipek/yünde alkol-limon tuzağı |
| Uzman | 15+ | 6 | 2–3 | "Sıcak su" tuzak hareketi |

İlk üç sipariş sabittir (`order_generator.gd`); sonrası tohumlu üretilir. Aynı tohum her zaman aynı sepeti ve şık sıralarını verir, bu yüzden oyuna dönünce sipariş değişmez.

### Öğretim katmanları: leke ekranı oyuncuya nasıl yol gösterir?

```mermaid
flowchart TD
    S[Lekeli parça leke ekranında<br/>_render_formula] --> N{Bu leke türü hiç<br/>temizlendi mi?<br/>cleaned_variants}
    N -- "hayır (yeni leke)" --> D[Tarif canlandırması bir kez açılır<br/>stain_demo.gd]
    D --> T[Tarif şeridi ekranda kalır<br/>başlık adımı söyler: 'Tuz kullan'<br/>raf vurgulanmaz]
    N -- "evet" --> M[Hafıza: başlık 'Doğru ürünü seç'<br/>yönerge = ipucu kademesi]
    M --> H{Aynı kararda hata}
    H -- "1" --> Y[Yönlendirme: rafta ne aranmalı]
    H -- "2+" --> C[Cevap vurgulanır]
    T --> K[Leke Kitabı: numaralı tarif + 'Nasıl yapıldığını izle']
    M --> K
```

- **İlk sipariş** (`completed_orders == 0`) her kararda cevabı vurgular; ilk lekesi de yeni olduğu için canlandırma ve tarif şeridi de görünür.
- **İpucu kademesi** (`CareHints.level_for`): kararın hata sayısı ve gizli yardım (`order_assist`) ile ipucu → yönlendirme → cevap. Metinler `care_hints.gd` içindedir; `recipe(stain)` tarifin gerçek adımlarını, `ACTION_ICONS` hareket simgelerini verir.
- **Tarif canlandırması** (`stain_demo.gd`): her adım 2,6 sn; ürün lekeye iner, hareket (bastır-kaldır, ovma, leğende bekletme, durulama, fırçalama, macun, limon, güneş, bekleme saati) oynar, leke oyundaki ilerlemeyle aynı oranda solar (`STAIN_LEFT_AFTER_STEP`). Otomatik açılma anahtarı sipariş tohumu + lekeli parça sırasıdır; ekran yeniden çizilince tekrar açılmaz. Kıyafetin sol üstündeki oynat düğmesi ve kitap sayfası onu yeniden oynatır.
- **Kural kartları** yeni leke canlandırmasından sonra, yan yana değil sırayla açılır (bölüm 3).
- **`?` yardımı** o adımın cevabını ve nedenini gösterir; yardım almak ve kitaba bakmak ücreti düşürmez.

## 7. Kod mimarisi

```mermaid
flowchart TB
    subgraph UI[Arayüz katmanı]
        Main[main.gd<br/>ekranlar · render · girdiler]
        Helpers[station_area · care_motion · stain_demo<br/>fold_cloth · rub_surface · swipe_pad · feedback_fx · ...]
    end
    subgraph Core[Oyun durumu]
        GS[game_state.gd<br/>tek doğruluk kaynağı]
        WQ[wash_queue.gd<br/>makine işleri · kiralar]
    end
    subgraph Rules[Kurallar ve veri · durumsuz]
        ER[economy_rules.gd]
        PR[progression_rules.gd]
        SC[stain_catalog.gd]
        OG[order_generator.gd]
        CH[care_hints.gd]
    end
    subgraph Services[Servisler]
        SD[save_data.gd]
        MS[monetization_service.gd]
        NS[notification_service.gd]
        AS[app_settings.gd]
        LO[localization.gd · locale_en.gd]
        DT[dev_tools.gd]
    end
    Main -- "oyuncu hamlesi: game.select_wash_group(...)" --> GS
    GS -- "changed" --> Main
    GS -- "feedback_event" --> Main
    GS -- "life_lost" --> Main
    GS --> WQ
    GS --> Rules
    Main --> Helpers
    Main --> SD
    Main --> MS
    Main --> NS
    MS -- "grant_verified_purchase / grant_rewarded_ad" --> GS
```

**Tek yönlü veri akışı:**

1. Oyuncu bir düğmeye dokunur; `main.gd` `GameState` fonksiyonunu çağırır (ör. `game.rent_machine.bind(slot)`). Tekrar dokunuşa karşı iki koruma vardır: bakım, ayırma, kurutma ve katlama hamleleri `_run_motion` üzerinden geçer ve animasyon sürerken ikinci girişi yok sayar; yıkama sırası ve program seçimleri `_wash_choice` ile ekran yeniden çizilene kadar girdiyi kapatır.
2. `GameState` kuralı uygular, alanlarını değiştirir, `feedback` metnini yazar ve `changed` sinyali yayar. İsteğe bağlı olarak `feedback_event(success, intensity)` ses, titreşim, bilgi şeridi ve ipucu kademesini tetikler (başarısız olaylar şeritte 4,5 sn kalır, başarılılar gizlenir; `celebrate` konfeti atar). Can gerçekten gidince `life_lost` yayılır ve kalp sayacı animasyonu oynar.
3. `changed` iki yere bağlıdır: `_queue_render` (bir sonraki karede ekranı baştan çizer; bakım animasyonu sürerken bekler) ve `_save_progress` (kaydı JSON'a yazar).
4. `_render()` her seferinde içeriği temizler ve `active_view` ya da `game.phase` üzerinden ilgili `_render_*` fonksiyonunu çağırır. Ekran durumu (açık sekme, seçili ürün) `main.gd` içinde, oyun durumu yalnız `GameState` içinde tutulur.

> `save_requested` sinyali yayılıyor ama şu an hiçbir yere bağlı değil; kayıt her `changed` sinyalinde ve uygulama arka plana geçerken yapılır. `announce_rule` `changed` yaymadığı için kural kartı "Anladım" ile kapanınca `main.gd` kaydı ayrıca yazar.

### Zaman ve yaşam döngüsü

Tüm zamanlayıcılar Unix zaman damgasıdır: `next_life_at`, `job.finishes_at`, `rental_ends_at[slot]`, `last_rewarded_ad_at`; günlük reklam hakkı yerel takvim gününe (`local_day`) bağlıdır. Bu sayede süreler uygulama kapalıyken de doğru hesaplanır.

```mermaid
sequenceDiagram
    participant OS as İşletim sistemi
    participant Main as main.gd
    participant GS as GameState
    participant NS as NotificationService
    loop her 1 sn
        Main->>GS: refresh_time()
        GS-->>GS: can yenile · yükleri "ready" yap · biten kiraları kapat · yıkama→kurutma
        Main-->>Main: geri sayım etiketlerini güncelle
    end
    OS->>Main: arka plana geçti / kapanıyor
    Main->>Main: kaydet
    Main->>NS: schedule_for_game (Çamaşırlar hazır · Makine boşaldı · Canların doldu)
    OS->>Main: öne geldi
    Main->>GS: refresh_time()
    Main->>NS: deliver_due (planlananları iptal et, zamanı gelenleri göster)
```

Kayıt yüklenirken `SaveData.apply_dictionary` en sonda `refresh_time()` çağırır (gerçek saatle). Testte sahte zaman damgasıyla kurulan bir süre, kaydedilip yüklenince "bitmiş" görünür; zamanlayıcı içeren kayıt testleri gerçek saatten başlamalıdır.

### Satın alma ve reklam akışı

Arayüz asla ödülü kendisi vermez. Ödül yalnız doğrulanmış işlemden ya da tamamlanmış reklam callback'inden sonra `GameState` üzerinden verilir.

```mermaid
sequenceDiagram
    participant UI as main.gd
    participant MS as MonetizationService
    participant GS as GameState
    UI->>MS: request_purchase("gold_250")
    MS-->>UI: purchase_requested
    UI->>UI: test satın alma penceresi (gerçekte: mağaza SDK)
    UI->>MS: complete_mock_purchase
    MS->>GS: fulfill_verified_purchase(ürün, işlem kimliği)
    GS-->>GS: grant_verified_purchase · aynı işlem kimliği ikinci kez verilmez
    UI->>MS: request_rewarded_ad("life_refill")
    MS-->>UI: rewarded_ad_requested
    UI->>UI: 3 sn test reklamı (erken kapatılırsa ödül yok)
    UI->>MS: complete_mock_ad
    MS->>GS: fulfill_rewarded_ad → grant_rewarded_ad
```

Gerçek sağlayıcılar bağlanırken yalnız `complete_mock_*` çağrılarının yerine platform geri çağrıları gelir; oyun kuralları değişmez. Hangi eklentinin hangi çağrıyla bağlanacağı `docs/economy-and-liveops.md` belgesindedir.

### Kayıt dosyaları

| Dosya | İçerik |
|---|---|
| `user://little_laundry_save.json` | İlerleme (`SAVE_VERSION` 7): altın, stok, canlar ve o siparişte kaybedilen can, tanınan kumaşlar, açık sipariş (tohum, parçalar, yüzdeler, kumaş testleri ve tahminleri, bu siparişte kesilmiş yıkama hataları `charged_wash_mistakes`), aşama bilgisi, kitap sayfaları, temizlenmiş leke türleri (`cleaned_variants`), bildirilen can kuralları (`announced_rules`), Bakım Defteri kartları, istasyonlar, ekipman, yıkama kuyruğu ve makine kiraları, reklam hakları, işlenmiş satın almalar. Eski kayıtlarda temizlenmiş lekelerin tüm görülmüş türleri bilinen sayılır; bildirilmemiş kurallar kartla yeniden anlatılır |
| `user://settings.cfg` | Dil, ses, titreşim, bildirim, dev güçlendirmeleri |
| `user://mock_notifications.json` | Test modunda planlanmış bildirimler |

## 8. Kod haritası

| Dosya | Katman | Sorumluluk |
|---|---|---|
| `scripts/game_state.gd` | Durum | Sipariş akışı, parça yüzdeleri, ödeme, stok, can ve bildirilen can kuralları, yeni leke takibi, makine kiralama, reklam hakları, satın alma ödülleri |
| `scripts/wash_queue.gd` | Durum | Zaman damgalı yıkama işleri, makine başına kira süreleri, boş makine hesabı |
| `scripts/economy_rules.gd` | Kural | Fiyatlar, cezalar, süreler, istasyon bedelleri, kira sabitleri, mağaza kataloğu |
| `scripts/progression_rules.gd` | Kural | Aşamalar, zorluk, açılan alanlar, öğrenme yıkama süreleri |
| `scripts/stain_catalog.gd` | Veri | Kıyafetler, kumaşlar, lekeler ve varyantları, uyarılar, Bakım Defteri kartları, Tuzaklar (`TRAPS`), müşteriler |
| `scripts/order_generator.gd` | Kural | Tohumlu sipariş üretici |
| `scripts/care_hints.gd` | Veri | Üç kademeli öğretici ipuçları, tarif adımları (`recipe`) ve hareket ikonları |
| `scripts/save_data.gd` | Servis | Kaydı JSON'a yazma/okuma, eski kayıt dönüşümü |
| `scripts/monetization_service.gd` | Servis | Mağaza ve reklam (test modu + gerçek sağlayıcı bağlantı noktası) |
| `scripts/notification_service.gd` | Servis | Yerel bildirim planı (test modu) |
| `scripts/app_settings.gd` | Servis | Ayarlar dosyası |
| `scripts/localization.gd`, `scripts/locale_en.gd` | Servis | Dil altyapısı; anahtar Türkçe metnin kendisi |
| `scripts/dev_tools.gd` | Servis | Geliştirici alanı işlemleri (yalnız debug) |
| `scripts/main.gd` | Arayüz | Tüm ekranlar, render, girdiler, tarif şeridi ve Leke Kitabı sayfası, tarif canlandırması ve kural kartı katmanları, kalp animasyonu, test satın alma/reklam pencereleri, yaşam döngüsü |
| `scripts/station_area.gd` | Arayüz | Canlı istasyon sahnesi (bakım masası, makineler, askı, raf); yalnız çizer |
| `scripts/fabric_probe.gd` | Arayüz | Hisset testlerinin kıyafet üstündeki hareket yüzeyi; hareket sürerken kumaşın tepkisini çizer |
| `scripts/care_motion.gd`, `scripts/care_motion_view.gd` | Arayüz | Ürün, hareket, sıralama, kurutma ve katlama animasyonları |
| `scripts/stain_demo.gd` | Arayüz | Yeni leke ve Leke Kitabı için tarif canlandırması (ürün iner, hareket oynar, leke solar) |
| `scripts/rub_surface.gd`, `scripts/fold_cloth.gd`, `scripts/swipe_pad.gd` | Arayüz | Ovma yüzeyi, katlanan kumaş, kaydırma alanı |
| `scripts/draggable_garment.gd`, `scripts/drop_basket.gd` | Arayüz | Sürükle-bırak ile sepete ayırma |
| `scripts/feedback_fx.gd` | Arayüz | Ses ve titreşim geri bildirimi |
| `scripts/home_room.gd`, `scripts/room_backdrop.gd`, `scripts/ui_icon.gd` | Arayüz | Ana ekran odası, oda arka planları, kodla çizilen simgeler (hareket simgeleri: bastır, ovma, leğen, durulama, fırça, macun, damla, oynat) |
| `scripts/responsive_layout.gd` | Arayüz | Ekran boyutuna göre yerleşim ölçüleri |
| `tools/run_tests.gd` | Araç | Otomatik testler (35 kontrol grubu) |
| `tools/capture_ui.gd` | Araç | Ekran görüntüsü önizlemeleri; `demo@<sn>`, `demo=<leke>:<tür>@<sn>`, `newstain`, `book-new`, `rule-product`, `rule-dry`, `life-lost` dahil |

## 9. Sık yapılan değişiklikler

| Değişiklik | Nereye dokunulur | Unutma |
|---|---|---|
| Fiyat, süre, ceza, kira bedeli | `economy_rules.gd` | `docs/game-rules.md` tablolarını güncelle; testleri çalıştır |
| Aşama, zorluk, açılma zamanı | `progression_rules.gd` | Öğrenme akışını dev alanındaki "Aşamaya atla" ile dene |
| Kumaş özelliği ya da yeni test | `stain_catalog.gd` (`FABRICS`, `FABRIC_TESTS`), `fabric_probe.gd` çizimi | Sık ve Su damlat birlikte her kumaşı ayırmalı (`_test_fabric_traits`); İngilizce metinler |
| Yeni görünür metin | Kodda Türkçe `tr("...")` | İngilizcesini `locale_en.gd`'ye ekle; `%s`/`%d` sırası aynı kalsın. Eksik ya da kullanılmayan girdi testte hata verir |
| Yeni leke veya varyant | `stain_catalog.gd`, `care_hints.gd` | İngilizce metinler, `assets/reference` çizimi, `main.gd` içindeki leke görseli eşlemesi ve `stain_demo.gd` içindeki `STAIN_COLORS`. İpucu sırasında `clue` cevabı adıyla söylememeli (test denetler). Tarif canlandırması ve şerit `recipe()` üzerinden kendiliğinden oluşur |
| Yeni hareket | `game_state.gd` (`STAIN_ACTIONS`), `care_hints.gd` (`ACTION_NAMES`, `ACTION_NOTES`, `ACTION_ICONS`) | Gerekirse `ui_icon.gd` simgesi ve `stain_demo.gd` içindeki `_draw_action` çizimi |
| Yeni can kuralı | `game_state.gd` (`_lose_life`; bildirilecekse `TOLD_LIFE_RULES` + `_told_rule_life`), `main.gd` (`_maybe_rule_notice` kart metni) | `stain_catalog.gd` `TRAPS` satırı ve `main.gd` `_render_traps` ceza eşlemesi; `docs/game-rules.md` bölüm 3 ve `docs/economy-and-liveops.md` ilkeleri; `_test_told_life_rules` benzeri test |
| Yeni mağaza ürünü | `economy_rules.gd` (`STORE_PRODUCTS`), `monetization_service.gd` (`MOCK_PRICES`) | `game_state.grant_verified_purchase` içinde türünü işle; App Store / Play Console'da aynı kimlik |
| Yeni ekran | `main.gd` (`VIEW_TITLES`, `_render` eşlemesi, `_render_<ekran>`) | Açılma kuralı `progression_rules.feature_unlocked` |

### Komutlar

```sh
# Testler (headless)
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script tools/run_tests.gd

# Oyunu çalıştır / editörü aç (OpenGL 3 uyumluluk modu)
tools/run_game.sh
tools/open_editor.sh

# Ekran görüntüsü (ör. yıkama ekranı ve oda, İngilizce)
/Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-driver opengl3 --rendering-method gl_compatibility \
  --script tools/capture_ui.gd -- --output=/tmp/ll.png --screen=station-wash,room-rented --lang=en

# Yeni leke, tarif canlandırması (3,9. sn), kitap sayfası ve kural kartı
tools/run_game.sh --script tools/capture_ui.gd -- --output=/tmp/ll.png --screen=newstain,demo@3.9,book-new,rule-product
```

Geliştirme sürümünde ekranın sağ kenarındaki **DEV** sekmesi (oyun düzeninin dışında yüzer, `_build_dev_button`; geliştirici alanından gizlenir, Ayarlar → Geliştirici'den geri açılır, `settings.dev_button_hidden`) altın ekleme, hızlı yıkama (5 sn), reklam atlama, sınırsız can/ürün, "İstasyon + ekipman" (kiralık makineleri 60 dk açar), "Kitabı tamamen aç" (tüm lekeleri temizlenmiş sayar, bu yüzden yeni leke canlandırması artık açılmaz) ve aşamaya atlama sunar. "İlerlemeyi sıfırla" kural kartlarını ve yeni leke durumunu da sıfırlar. Yayın sürümünde bu alan yoktur.
