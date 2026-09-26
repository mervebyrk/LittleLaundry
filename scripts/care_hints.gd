class_name LaundryCareHints
extends RefCounted

# Teaching copy for every care decision. Each decision has three levels:
# 0 explains the principle, 1 narrows it down, 2 names the answer and why it works.

const LEVEL_CLUE := 0
const LEVEL_NUDGE := 1
const LEVEL_REVEAL := 2

const STAIN_HINTS := {
	"coffee": {
		"principle": "Kurumuş kahve liflere yapışır. Sıcak su ve ovmak onu kalıcı yapar; önce yumuşat, sonra soğuk suyla kaldır.",
		"steps": [
			{"clue": "Kuruyan leke önce yumuşamalı. Lekeyi yeniden çözünür yapan, koyu kıvamlı nemlendirici bir sıvı ara.", "nudge": "Eczanede de satılır; mavi damlalıklı şişede duruyor.", "why": "Kurumuş kahveyi yeniden çözünür hale getirir."},
			{"clue": "Ürün hemen etki etmez; lekeye işlemesi için ona zaman tanı.", "nudge": "Dokunma, ovma: sadece beklet.", "why": "Beklemek gliserinin lekeye işlemesini sağlar."},
			{"clue": "Yumuşayan kahveyi soğuk suda köpürtüp kaldıracak nazik bir temizleyici seç.", "nudge": "Köpüren, sıvı bir temizleyici; yeşil pompalı şişe.", "why": "Yumuşamış kahveyi soğuk suda çözer."},
			{"clue": "Ovmak kahveyi liflerin derinine iter. Lekeyi yukarı doğru kaldır.", "nudge": "Temiz bir bezle bastır, kaldır; tekrarla.", "why": "Lekeyi yaymadan beze aktarır."},
		],
	},
	"wine": {
		"principle": "Taze şarap hızla yayılır ve renk bırakır. Önce sıvıyı emdir, sonra rengi soğuk suda aç. Ovmak halkayı büyütür.",
		"steps": [
			{"clue": "Önce yayılan sıvıyı durdur: onu hızla emen, mutfakta da bulunan bir toz ara.", "nudge": "İri taneli, beyaz bir toz; benekli, ahşap kapaklı kavanozda.", "why": "Şarabı emerek yayılmasını durdurur."},
			{"clue": "Toz ancak lekenin üstünde kalırsa emebilir.", "nudge": "Tozu lekenin üstüne ser ve bekle; ovma.", "why": "Tuza rengi çekmesi için zaman verir."},
			{"clue": "Kalan kırmızılığı açmak gerek, ama beyaz bluzu yıpratmadan: klorsuz bir ağartıcı.", "nudge": "Oksijenle çalışır; beyaz, geniş kavanozda.", "why": "Rengi klor kullanmadan açar."},
			{"clue": "Ağartıcının işlemesi için leke suda kalmalı; sıcak su rengi sabitler.", "nudge": "Soğuk suya batır ve bekle.", "why": "Ağartıcıyı lekenin tamamına ulaştırır."},
		],
	},
	"grass": {
		"principle": "Çimdeki yeşil pigment alkolde çözünür. Kot dayanıklıdır; ipek ve yünde alkol rengi açar.",
		"steps": [
			{"clue": "Yeşil pigmenti çözen, hızla buharlaşan bir sıvı ara.", "nudge": "Damla etiketli, şeffaf şişe; yara temizliğinde de kullanılır.", "why": "Çimin yeşil pigmentini çözer."},
			{"clue": "Çözülen pigmenti kumaşa yaymadan dışarı almalısın.", "nudge": "Bezle bastır, kaldır.", "why": "Çözülen pigmenti beze aktarır."},
			{"clue": "Kalan yeşil gölgeyi söken, katı ve güçlü bir leke sabunu ara.", "nudge": "Sarı kalıp sabun.", "why": "Bitkisel izleri liflerden söker."},
			{"clue": "Kot dayanıklı; sabunu liflere işlemen gerekiyor ama sertçe değil.", "nudge": "Parmak uçlarınla küçük dairelerle çalış.", "why": "Sabunu kot dokusuna işler."},
		],
	},
	"oil": {
		"principle": "Yağ suyla karışmaz; önce su dökersen kumaşa yayılır. Önce yağı emdir, sonra köpürt.",
		"steps": [
			{"clue": "Su kullanma! Önce yağı emen ince bir pudra gerek.", "nudge": "Çiçek desenli pembe tenekede duruyor.", "why": "Yağı kumaştan çeker."},
			{"clue": "Pudra yağı emmek için zaman ister.", "nudge": "Lekenin üstüne ser ve 15 dakika bekle.", "why": "Pudranın yağı emmesini sağlar."},
			{"clue": "Kalan yağ kalıntısını ılık suda çözecek bir temizleyici seç.", "nudge": "Köpüren sıvı temizleyici; yeşil pompalı şişe.", "why": "Kalan yağı ılık suda çözer."},
			{"clue": "Sabunu kalan yağa ulaştırman gerek; pamuk tişört buna dayanır.", "nudge": "Küçük dairelerle, bastırmadan çalış.", "why": "Sabunu yağla buluşturur."},
		],
	},
	"ink": {
		"principle": "Mürekkep alkolde çözünür. Altına havlu koy ve dıştan içe çalış; ortadan başlarsan leke büyür.",
		"steps": [
			{"clue": "Mürekkebi çözebilen, hızla buharlaşan bir sıvı ara.", "nudge": "Damla etiketli şeffaf şişe.", "why": "Mürekkebi çözer."},
			{"clue": "Çözülen mürekkep yayılmamalı; kenardan merkeze doğru çalış.", "nudge": "Dıştan içe bastır, kaldır.", "why": "Lekeyi büyütmeden küçültür."},
			{"clue": "Çözülen mürekkebi kumaştan taşıyacak nazik bir temizleyici seç.", "nudge": "Yeşil pompalı şişe.", "why": "Çözünmüş mürekkebi bağlar."},
			{"clue": "Sabun ve mürekkep kumaştan akıp gitmeli; sıcak su mürekkebi sabitler.", "nudge": "Tersinden soğuk su akıt.", "why": "Mürekkebi kumaştan çıkarır."},
		],
	},
	"mud": {
		"principle": "Islak çamur ovulursa kumaşa işler. Önce kurusun, kabuğu fırçala, sonra kalan izi çöz.",
		"steps": [
			{"clue": "Toprak izine karşı güçlü, katı bir leke sabunu ara.", "nudge": "Sarı kalıp sabun.", "why": "Toprak izini söker."},
			{"clue": "Çamur ıslakken dokunma; kabuk kuruyunca kolay kalkar.", "nudge": "Önce kurut, sonra kabuğu kaldır.", "why": "Kurumuş çamur liflerden ayrılır."},
			{"clue": "Kalan izi hafifçe aşındıracak, suyla karışınca koyulaşan bir toz ara.", "nudge": "Mavi karton kutuda.", "why": "Toprak izini yavaşça söker."},
			{"clue": "Toz tek başına işe yaramaz; suyla birleşip lekeye tutunmalı.", "nudge": "Birkaç damla suyla koyulaştır ve sür.", "why": "Lekenin üstünde kalıp çalışır."},
		],
	},
	"sweat": {
		"principle": "Ter sarısı yaka ve koltuk altında birikir. Sıcak ütü sarıyı kalıcı yapar; önce çöz, sonra asitle durula.",
		"steps": [
			{"clue": "Sarılığı çözen ve kokuyu da alan, suyla karışınca koyulaşan beyaz bir toz.", "nudge": "Mavi karton kutu.", "why": "Ter kalıntısını çözer."},
			{"clue": "Tozun sarılığa tutunup çalışması gerek.", "nudge": "Suyla koyulaştır, 30 dakika bekle.", "why": "Sarılığın üstünde kalıp onu gevşetir."},
			{"clue": "Durulama suyuna eklenen hafif bir asit kalan sarılığı açar.", "nudge": "Mantar tıpalı amber şişe.", "why": "Kalan karbonatı ve sarılığı açar."},
			{"clue": "Asit ve kalıntı kumaştan akıp gitmeli.", "nudge": "Soğuk su akıt.", "why": "Macunu ve sarılığı birlikte alır."},
		],
	},
	"rust": {
		"principle": "Pas asitle çözülür; güneş ışığı ağartmayı hızlandırır. Limon yalnızca beyaz pamukta güvenlidir.",
		"steps": [
			{"clue": "Pası çözen doğal ve güçlü bir meyve asidi ara.", "nudge": "Yarım kesilmiş sarı meyve.", "why": "Asidi pası çözer."},
			{"clue": "Asit lekeye doğrudan ulaşmalı.", "nudge": "Suyunu lekenin üstüne damlat.", "why": "Asit pas lekesine işler."},
			{"clue": "Asidi lekenin üstünde tutacak iri taneli bir toz ara.", "nudge": "Benekli, ahşap kapaklı kavanoz.", "why": "Limonu lekede tutar ve hafifçe aşındırır."},
			{"clue": "Işık asidin ağartmasını hızlandırır.", "nudge": "Pencere önünde bir saat bırak.", "why": "Limonlu pası ağartır."},
		],
	},
}

# Variant formulas (stain_catalog.gd "hint"). Missing steps fall back to the
# base stain's steps, which match the steps a variant shares with it.
const VARIANT_HINTS := {
	"coffee_fresh": {
		"principle": "Taze kahve henüz liflere yapışmadı; yumuşatmaya gerek yok. Soğuk suyla köpürtüp bastırarak kaldırman yeter.",
	},
	"wine_set": {
		"principle": "Sıcak su şarabı liflere kilitlemiş. Tuz artık emecek sıvı bulamaz; önce gliserinle yumuşat, sonra rengi soğuk suda aç.",
		"steps": [
			{"clue": "Sabitlenmiş leke önce yeniden çözünmeli. Kurumuş lekeleri yumuşatan koyu kıvamlı sıvıyı hatırla.", "nudge": "Mavi damlalıklı şişe; kahvede de işe yaramıştı.", "why": "Sabitlenmiş şarabı yeniden çözünür yapar."},
			{"clue": "Gliserinin liflere işlemesi için zaman gerekir.", "nudge": "Dokunma, sadece beklet.", "why": "Gliserin lekeyi gevşetir."},
			{"clue": "Kalan kırmızılığı açmak gerek, ama beyaz bluzu yıpratmadan: klorsuz bir ağartıcı.", "nudge": "Oksijenle çalışır; beyaz, geniş kavanozda.", "why": "Rengi klor kullanmadan açar."},
			{"clue": "Ağartıcının işlemesi için leke suda kalmalı; sıcak su rengi sabitler.", "nudge": "Soğuk suya batır ve bekle.", "why": "Ağartıcıyı lekenin tamamına ulaştırır."},
		],
	},
	"ink_silk": {
		"principle": "İpek alkolde rengini kaybeder. Mürekkebi gliserinle nazikçe gevşet, sonra soğuk suyla al.",
		"steps": [
			{"clue": "İpekte sert çözücü kullanamazsın. Mürekkebi nazikçe gevşeten koyu kıvamlı bir sıvı ara.", "nudge": "Mavi damlalıklı şişe.", "why": "Mürekkebi ipeğe zarar vermeden gevşetir."},
			{"clue": "Gevşeyen mürekkep yayılmamalı; ovmadan çalış.", "nudge": "Temiz bezle bastır, kaldır.", "why": "Mürekkebi ipeği yıpratmadan beze alır."},
			{"clue": "Çözülen mürekkebi kumaştan taşıyacak nazik bir temizleyici seç.", "nudge": "Yeşil pompalı şişe.", "why": "Çözünmüş mürekkebi bağlar."},
			{"clue": "Sabun ve mürekkep kumaştan akıp gitmeli; sıcak su mürekkebi sabitler.", "nudge": "Tersinden soğuk su akıt.", "why": "Mürekkebi kumaştan çıkarır."},
		],
	},
	"oil_wool": {
		"principle": "Yünde de önce yağı emdir. Ama ovarsan yün keçeleşir; sabunu bastırıp kaldırarak çalış.",
		"steps": [
			{"clue": "Su kullanma! Önce yağı emen ince bir pudra gerek.", "nudge": "Çiçek desenli pembe tenekede duruyor.", "why": "Yağı kumaştan çeker."},
			{"clue": "Pudra yağı emmek için zaman ister.", "nudge": "Lekenin üstüne ser ve 15 dakika bekle.", "why": "Pudranın yağı emmesini sağlar."},
			{"clue": "Kalan yağı çözecek nazik bir temizleyici seç; yün sıcağı sevmez.", "nudge": "Köpüren sıvı temizleyici; yeşil pompalı şişe.", "why": "Kalan yağı yünü yıpratmadan çözer."},
			{"clue": "Yünü ovarsan lifleri birbirine geçer ve keçeleşir.", "nudge": "Bezle bastır, kaldır.", "why": "Sabunu yağa ulaştırır, yünü korur."},
		],
	},
}

const PRODUCT_NOTES := {
	"lemon": "Doğal asit; pası çözer. Yalnız beyaz pamukta.",
	"salt": "Sıvıyı emer; taze şarap ve pasa.",
	"vinegar": "Hafif asit; durulamada sarılığı açar.",
	"baking_soda": "Suyla macun olur; ter ve toprak izini söker.",
	"talc": "Yağı emer; sudan önce serpilir.",
	"liquid_soap": "Soğuk ya da ılık suda köpürür; son temizlik.",
	"alcohol": "Pigment ve mürekkebi çözer. İpek ve yünde kullanılmaz.",
	"gall_soap": "Toprak ve çim izine güçlü leke sabunu.",
	"glycerin": "Kurumuş lekeyi yeniden yumuşatır.",
	"oxygen_bleach": "Klor içermez; beyazı güvenle açar.",
}

const ACTION_NOTES := {
	"soften": "Ürünü lekede bırak, işlemesini bekle",
	"sprinkle": "Tozu lekeye ser, emmesini bekle",
	"dab": "Temiz bezle bastır, kaldır",
	"rub": "Parmak ucuyla küçük daireler",
	"soak": "Soğuk suya batır, beklet",
	"brush": "Kuruyan kabuğu fırçayla kaldır",
	"paste": "Tozu birkaç damla suyla karıştır",
	"rinse": "Tersinden soğuk su akıt",
	"squeeze": "Limon suyunu lekeye damlat",
	"sun": "Güneş ışığında ağarmaya bırak",
	"hot_water": "Lekeye sıcak su dök",
}

# Sentence-case names; GameState labels are upper case and String.to_lower() mangles Turkish I.
const ACTION_NAMES := {
	"soften": "10 dk yumuşat",
	"sprinkle": "Serp ve beklet",
	"dab": "Tamponla",
	"rub": "Hafifçe ov",
	"soak": "Soğuk suda beklet",
	"brush": "Kuruyunca fırçala",
	"paste": "Macun yap",
	"rinse": "Soğuk suyla durula",
	"squeeze": "Limon sık",
	"sun": "Güneşte beklet",
	"hot_water": "Sıcak su uygula",
}

const GARMENT_HINTS := {
	"Beyaz gömlek": {
		"sort": ["Beyaz pamuk en çok boya kapan kumaştır; yanına tek bir renkli parça bile girmemeli.", "Rengine bak: tamamen beyaz.", "Beyazlar ayrı yıkanırsa grileşmez."],
		"dry": ["Beyaz pamuğu güneş soldurmaz; tam tersine daha da beyazlatır.", "Rengi olmayan, dayanıklı bir kumaş.", "Beyaz pamuk güneşte beyazlaşır ve çabuk kurur."],
		"fold": "Kolları sırtına katla: önce sol, sonra sağ. Ardından etekten yukarı ikiye katla.",
	},
	"İpek bluz": {
		"sort": ["Pudra pembe açık görünse de bir renktir ve boya verebilir. İpek ayrıca hassastır.", "Ne beyaz ne koyu; hassas olduğu için file torbaya girer.", "İpek olduğu için file torbaya al."],
		"dry": ["İpek hafiftir, asılabilir; ama güneşte solar ve parlaklığını kaybeder.", "Işıktan uzak bir yere as.", "İpek gölgede asılınca solmaz."],
		"fold": "Bluzu sırtüstü yatır, kolları içe katla; sonra etekten yukarı. İpeği bastırarak katlama.",
	},
	"Tişört": {
		"sort": ["Mercan kırmızısı yeni tişörtler ilk yıkamalarda boya bırakır. Beyazlara girerse onları pembeye boyar.", "Açık ve canlı bir renk.", "Kırmızı tişört beyazları pembeye boyar."],
		"dry": ["Canlı renkli pamuk güneşte hızla solar.", "Rengini korumak için güneşten uzak as.", "Renkli tişört gölgede rengini korur."],
		"fold": "Kolları içe katla: önce sol, sonra sağ. Baskı ortada kalacak şekilde alttan yukarı katla.",
	},
	"Yün kazak": {
		"sort": ["Koyu adaçayı yeşili yoğun boyalıdır; yün de hassas bir kumaştır.", "Koyu tonlar bir arada yıkanır; yün file torbaya girer.", "Yün olduğu için file torbaya al."],
		"dry": ["Islak yün çok ağırlaşır. Asılırsa kendi ağırlığıyla sarkar ve boyu uzar.", "Şeklini koruması için yatay kurumalı.", "Yün kazak asılırsa uzar; düz serilince formunu korur."],
		"fold": "Kazağı askıya değil rafa katla: kollar içe, sonra alttan yukarı. Yün askıda omuzdan sarkar.",
	},
	"Kot": {
		"sort": ["İndigo boya kot pantolondan yıllarca akar.", "Koyu mavi; en çok boya veren parça.", "Kotun indigosu açık renkleri boyar."],
		"dry": ["İndigo boya güneşte açılır; kot ağır ama asılabilir.", "Rengini korumak için güneşten uzak as.", "Kot gölgede asılınca rengini korur."],
		"fold": "Paçaları üst üste getir, sonra iki kez yukarı katla; kot rafta düzgün durur.",
	},
}

const WASH_GROUP_HINTS := {
	"white": ["Hiç boya vermeyen, en çok boya kapan yük hangisi? Onunla başla.", "En açık renkli sepet.", "Temiz makinede önce beyazlar yıkanır."],
	"colored": ["Beyazlar makinede. Sırada az boya veren orta tonlar var.", "Pembe, mercan ve pastel yük.", "Renkliler koyulardan önce yıkanmalı."],
	"dark": ["Geriye en çok boya veren yük kaldı.", "Koyu mavi ve koyu yeşil yük.", "En çok boya veren yük en sona kalır."],
}

# Program hints follow what is actually in the load, not the basket color.
const DELICATE_LOAD_HINTS := ["Bu yükte %s var. Yükte tek bir hassas parça bile olsa program ona göre seçilir.", "Hassas kumaşı koruyan, düşük devirli program.", "Hassas parça yüksek devirde yıpranır."]
const STURDY_LOAD_HINTS := ["Bu yükteki parçaların hepsi dayanıklı pamuk ya da kot.", "Yükte hassas parça yok.", "Dayanıklı kumaş normal programı kaldırır."]

const PROGRAM_NOTES := {
	"normal": "Pamuk ve kot · 40° · yüksek devir",
	"delicate": "İpek ve yün · soğuk · düşük devir",
}

const DRY_NOTES := {
	"sun": "Beyaz pamuk: güneş beyazı açar",
	"shade": "Renkliler, ipek ve kot: renk solmasın",
	"flat": "Islakken ağırlaşan, esneyen kumaşlar",
}

const PREP_STEPS := {
	"pockets": {"title": "Cepleri boşalt", "why": "Cepte unutulan mendil tüm yükü tüy yapar, kalem mürekkep akıtır."},
	"fasten": {"title": "Düğmeleri kapat", "why": "Açık düğme ve fermuar tamburda diğer kumaşları çizer."},
	"zip": {"title": "Fermuarı kapat", "why": "Açık fermuar dişleri tamburda diğer kumaşları çizer."},
	"label": {"title": "Bakım etiketini oku", "why": "Etiketteki sıcaklık ve kurutma işaretleri doğru programı söyler."},
	"flip": {"title": "Ters çevir", "why": "Renk ve baskı iç yüzde kalır, tambur sürtünmesinden korunur."},
}

# Hint copy is written in Turkish and translated at the point it is returned.
static func _t(text: String) -> String:
	return String(TranslationServer.translate(text))

static func level_for(misses: int, revealed: bool) -> int:
	return LEVEL_REVEAL if revealed else clampi(misses, LEVEL_CLUE, LEVEL_REVEAL)

static func stain_principle(stain_id: String) -> String:
	return _t(STAIN_HINTS.get(stain_id, {}).get("principle", ""))

# Principle for a stain variant (a stain_catalog.gd variant dictionary).
static func principle_for(stain: Dictionary) -> String:
	var variant_hint: Dictionary = VARIANT_HINTS.get(stain.get("hint", ""), {})
	if variant_hint.has("principle"):
		return _t(variant_hint.principle)
	return stain_principle(stain.id)

static func steps_for(stain: Dictionary) -> Array:
	var variant_hint: Dictionary = VARIANT_HINTS.get(stain.get("hint", ""), {})
	if variant_hint.has("steps"):
		return variant_hint.steps
	return STAIN_HINTS.get(stain.id, {}).get("steps", [])

static func stain_step_why(stain: Dictionary, step: int) -> String:
	var steps := steps_for(stain)
	return _t(steps[step].why) if step >= 0 and step < steps.size() else ""

static func formula_hint(stain: Dictionary, step: int, level: int, answer_name: String) -> String:
	var steps := steps_for(stain)
	if step < 0 or step >= steps.size():
		return principle_for(stain)
	var hint: Dictionary = steps[step]
	if level >= LEVEL_REVEAL:
		var is_product := step % 2 == 0
		if is_product:
			return _t("%s seç ve UYGULA'ya bas. %s") % [answer_name, _t(hint.why)]
		return _t("“%s” hareketini seç. %s") % [answer_name, _t(hint.why)]
	if level == LEVEL_NUDGE:
		return "%s %s" % [_t(hint.clue), _t(hint.nudge)]
	return _t(hint.clue)

static func garment_hint(garment_name: String, topic: String, level: int, answer_text: String) -> String:
	var lines: Array = GARMENT_HINTS.get(garment_name, {}).get(topic, [])
	if lines.size() < 3:
		return answer_text
	if level >= LEVEL_REVEAL:
		return "%s. %s" % [answer_text, _t(lines[2])]
	if level == LEVEL_NUDGE:
		return "%s %s" % [_t(lines[0]), _t(lines[1])]
	return _t(lines[0])

static func wash_hint(group: String, level: int, answer_text: String) -> String:
	var lines: Array = WASH_GROUP_HINTS.get(group, [])
	if lines.size() < 3:
		return answer_text
	if level >= LEVEL_REVEAL:
		return "%s. %s" % [answer_text, _t(lines[2])]
	if level == LEVEL_NUDGE:
		return "%s %s" % [_t(lines[0]), _t(lines[1])]
	return _t(lines[0])

static func program_hint(delicate_names: Array, level: int, answer_text: String) -> String:
	var lines: Array = STURDY_LOAD_HINTS
	var first := _t(STURDY_LOAD_HINTS[0])
	if not delicate_names.is_empty():
		lines = DELICATE_LOAD_HINTS
		var names: Array[String] = []
		for garment_name in delicate_names:
			names.append(_t(garment_name))
		first = _t(DELICATE_LOAD_HINTS[0]) % ", ".join(names)
	if level >= LEVEL_REVEAL:
		return "%s. %s" % [answer_text, _t(lines[2])]
	if level == LEVEL_NUDGE:
		return "%s %s" % [first, _t(lines[1])]
	return first

static func fold_tip(garment_name: String) -> String:
	return _t(GARMENT_HINTS.get(garment_name, {}).get("fold", "Kat izlerini sırayla takip et."))

static func prep_steps_for(garment_name: String) -> Array[String]:
	var steps: Array[String] = ["label", "flip"]
	if garment_name.contains("Kot"):
		steps = ["pockets", "zip", "flip"]
	elif garment_name.contains("ömlek") or garment_name.contains("bluz"):
		steps = ["pockets", "fasten", "flip"]
	return steps
