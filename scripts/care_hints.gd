class_name LaundryCareHints
extends RefCounted

# Teaching copy for every care decision, written to the player in short,
# friendly lines. Each decision has three levels: 0 is a clue that points the
# way, 1 adds what to look for on the shelf, 2 names the answer and why it
# works.

const LEVEL_CLUE := 0
const LEVEL_NUDGE := 1
const LEVEL_REVEAL := 2

const STAIN_HINTS := {
	"coffee": {
		"principle": "Bu kahve kurumuş, kumaşa yapışmış. Önce yumuşat, sonra soğuk suyla kaldır. Sakın ovma, sıcak su da dökme!",
		"steps": [
			{"clue": "Kurumuş lekeyi önce yumuşatman lazım. Koyu kıvamlı, nemlendirici bir sıvı ara.", "nudge": "Mavi damlalıklı şişeye bak.", "why": "Kurumuş kahveyi yeniden yumuşatır."},
			{"clue": "Acele etme, ürün lekeye işlesin.", "nudge": "Dokunma, ovma; sadece beklet.", "why": "Gliserin lekeye işler, kahve gevşer."},
			{"clue": "Yumuşayan kahveyi soğuk suda köpürtecek nazik bir temizleyici seç.", "nudge": "Yeşil pompalı şişe.", "why": "Yumuşayan kahveyi soğuk suda çözer."},
			{"clue": "Ovarsan kahve kumaşın içine kaçar. Lekeyi yukarı doğru kaldır.", "nudge": "Temiz bir bezle bastır, kaldır; birkaç kez tekrarla.", "why": "Kahve yayılmadan beze geçer."},
		],
	},
	"wine": {
		"principle": "Taze şarap hızla yayılır. Önce sıvıyı emdir, sonra kalan kırmızıyı soğuk suda aç. Ovarsan halka büyür!",
		"steps": [
			{"clue": "Önce yayılmayı durdur. Sıvıyı hızla emen bir mutfak tozu ara.", "nudge": "İri taneli beyaz toz; ahşap kapaklı, benekli kavanoz.", "why": "Şarabı emer, yayılmasını durdurur."},
			{"clue": "Toz lekenin üstünde kalırsa işini yapar.", "nudge": "Lekeye ser ve bekle; ovma.", "why": "Tuz rengi kendine çeker."},
			{"clue": "Kalan kırmızıyı aç ama beyaz kumaşı yıpratma. Klorsuz bir ağartıcı ara.", "nudge": "Oksijenle çalışır; beyaz, geniş kavanoz.", "why": "Rengi klor olmadan açar."},
			{"clue": "Ağartıcı suyun içinde çalışır. Sıcak su rengi kalıcı yapar, dikkat!", "nudge": "Soğuk suya batır ve bekle.", "why": "Ağartıcı lekenin her yerine ulaşır."},
		],
	},
	"grass": {
		"principle": "Çimin yeşili alkolde çözülür. Kot buna dayanır ama ipekte ve yünde alkol rengi soldurur.",
		"steps": [
			{"clue": "Yeşili çözen, çabuk buharlaşan bir sıvı ara.", "nudge": "Damla etiketli şeffaf şişe; yara temizlerken de kullanılır.", "why": "Çimin yeşilini çözer."},
			{"clue": "Çözülen yeşili kumaşa yaymadan dışarı al.", "nudge": "Bezle bastır, kaldır.", "why": "Çözülen yeşil beze geçer."},
			{"clue": "Kalan yeşil gölge için güçlü, katı bir leke sabunu gerek.", "nudge": "Sarı kalıp sabun.", "why": "Bitki izini liflerden söker."},
			{"clue": "Sabunu kumaşa işle ama sertçe değil; kot bunu kaldırır.", "nudge": "Parmak ucunla küçük daireler çiz.", "why": "Sabun kotun dokusuna işler."},
		],
	},
	"oil": {
		"principle": "Yağ suyu sevmez; su dökersen yayılır. Önce yağı emdir, sonra sabunla köpürt.",
		"steps": [
			{"clue": "Su yok! Önce yağı emecek ince bir pudra bul.", "nudge": "Çiçekli pembe teneke.", "why": "Yağı kumaştan çeker."},
			{"clue": "Pudranın yağı emmesi biraz sürer.", "nudge": "Lekeye ser, 15 dakika bekle.", "why": "Pudra yağı içine çeker."},
			{"clue": "Kalan yağı ılık suda çözecek bir temizleyici seç.", "nudge": "Köpüren sıvı; yeşil pompalı şişe.", "why": "Kalan yağı ılık suda çözer."},
			{"clue": "Sabunu kalan yağa ulaştır; pamuk tişört buna dayanır.", "nudge": "Küçük dairelerle, bastırmadan çalış.", "why": "Sabun yağla buluşur."},
		],
	},
	"ink": {
		"principle": "Mürekkep alkolde çözülür. Kenardan ortaya doğru çalış; ortadan başlarsan leke büyür.",
		"steps": [
			{"clue": "Mürekkebi çözen, çabuk buharlaşan bir sıvı ara.", "nudge": "Damla etiketli şeffaf şişe.", "why": "Mürekkebi çözer."},
			{"clue": "Çözülen mürekkep yayılmasın; kenardan ortaya doğru çalış.", "nudge": "Dıştan içe bastır, kaldır.", "why": "Leke büyümeden küçülür."},
			{"clue": "Çözülen mürekkebi kumaştan taşıyacak nazik bir temizleyici seç.", "nudge": "Yeşil pompalı şişe.", "why": "Çözülen mürekkebi toplar."},
			{"clue": "Sabun ve mürekkep kumaştan akıp gitsin. Sıcak su mürekkebi kalıcı yapar!", "nudge": "Tersinden soğuk su akıt.", "why": "Mürekkep kumaştan akıp gider."},
		],
	},
	"mud": {
		"principle": "Islak çamuru ovarsan kumaşa işler. Önce kurusun, kabuğu fırçala, sonra kalan izi çöz.",
		"steps": [
			{"clue": "Toprak izine karşı güçlü, katı bir leke sabunu ara.", "nudge": "Sarı kalıp sabun.", "why": "Toprak izini söker."},
			{"clue": "Çamur ıslakken dokunma; kuruyunca kabuk kolayca kalkar.", "nudge": "Önce kurusun, sonra kabuğu kaldır.", "why": "Kuruyan çamur kumaştan ayrılır."},
			{"clue": "Kalan izi hafifçe ovalayacak, suyla koyulaşan bir toz ara.", "nudge": "Mavi karton kutu.", "why": "Toprak izini yavaşça söker."},
			{"clue": "Toz tek başına işe yaramaz; suyla karışıp lekeye yapışmalı.", "nudge": "Birkaç damla suyla koyulaştır, lekeye sür.", "why": "Macun lekenin üstünde kalıp çalışır."},
		],
	},
	"sweat": {
		"principle": "Ter sarısı yakada ve koltuk altında birikir. Önce sarıyı çöz, sonra hafif bir asitle durula. Sıcak ütü sarıyı kalıcı yapar!",
		"steps": [
			{"clue": "Sarılığı çözen, kokuyu da alan beyaz bir toz ara.", "nudge": "Suyla koyulaşır; mavi karton kutuda.", "why": "Ter kalıntısını çözer."},
			{"clue": "Toz sarılığın üstünde kalıp çalışmalı.", "nudge": "Suyla koyulaştır, 30 dakika beklet.", "why": "Sarılığın üstünde kalıp onu gevşetir."},
			{"clue": "Durulama suyuna biraz hafif asit ekle; kalan sarılık açılır.", "nudge": "Mantar tıpalı amber şişe.", "why": "Kalan sarılığı açar."},
			{"clue": "Asit ve kalıntı kumaştan akıp gitmeli.", "nudge": "Soğuk su akıt.", "why": "Macun ve sarılık birlikte gider."},
		],
	},
	"rust": {
		"principle": "Pas asitle çözülür, güneş de ağartmayı hızlandırır. Limonu yalnız beyaz pamukta kullan!",
		"steps": [
			{"clue": "Pası çözen, doğal ve güçlü bir meyve asidi ara.", "nudge": "Yarım kesilmiş sarı meyve.", "why": "Asidi pası çözer."},
			{"clue": "Asit doğrudan lekeye ulaşmalı.", "nudge": "Suyunu lekenin üstüne damlat.", "why": "Asit pasa işler."},
			{"clue": "Asidi lekenin üstünde tutacak iri taneli bir toz ara.", "nudge": "Ahşap kapaklı, benekli kavanoz.", "why": "Limonu lekede tutar, hafifçe ovalar."},
			{"clue": "Işık asidin ağartmasını hızlandırır.", "nudge": "Güneş alan bir pencerenin önünde bir saat bırak.", "why": "Güneş limonlu pası ağartır."},
		],
	},
}

# Variant formulas (stain_catalog.gd "hint"). Missing steps fall back to the
# base stain's steps, which match the steps a variant shares with it.
const VARIANT_HINTS := {
	"coffee_fresh": {
		"principle": "Bu kahve taze, henüz kumaşa yapışmadı. Yumuşatmaya gerek yok: soğuk suda köpürt, bastırarak kaldır.",
	},
	"wine_set": {
		"principle": "Sıcak su bu şarabı kumaşa kilitlemiş; tuz artık işe yaramaz. Önce gliserinle yumuşat, sonra rengi soğuk suda aç.",
		"steps": [
			{"clue": "Kilitlenen leke önce yumuşamalı. Kurumuş lekeleri yumuşatan koyu sıvıyı hatırla.", "nudge": "Mavi damlalıklı şişe; kahvede de işe yaramıştı.", "why": "Sabitlenmiş şarabı yeniden yumuşatır."},
			{"clue": "Ürün liflere işlesin, acele etme.", "nudge": "Dokunma, sadece beklet.", "why": "Gliserin lekeyi gevşetir."},
			{"clue": "Kalan kırmızıyı aç ama beyaz kumaşı yıpratma. Klorsuz bir ağartıcı ara.", "nudge": "Oksijenle çalışır; beyaz, geniş kavanoz.", "why": "Rengi klor olmadan açar."},
			{"clue": "Ağartıcı suyun içinde çalışır. Sıcak su rengi kalıcı yapar, dikkat!", "nudge": "Soğuk suya batır ve bekle.", "why": "Ağartıcı lekenin her yerine ulaşır."},
		],
	},
	"ink_silk": {
		"principle": "Alkol ipeğin rengini soldurur. Mürekkebi gliserinle nazikçe gevşet, sonra soğuk suyla al.",
		"steps": [
			{"clue": "İpekte sert çözücü yok! Mürekkebi nazikçe gevşeten koyu bir sıvı ara.", "nudge": "Mavi damlalıklı şişe.", "why": "Mürekkebi ipeği yıpratmadan gevşetir."},
			{"clue": "Gevşeyen mürekkep yayılmasın; ovmadan çalış.", "nudge": "Temiz bezle bastır, kaldır.", "why": "Mürekkep ipeği yıpratmadan beze geçer."},
			{"clue": "Çözülen mürekkebi kumaştan taşıyacak nazik bir temizleyici seç.", "nudge": "Yeşil pompalı şişe.", "why": "Çözülen mürekkebi toplar."},
			{"clue": "Sabun ve mürekkep kumaştan akıp gitsin. Sıcak su mürekkebi kalıcı yapar!", "nudge": "Tersinden soğuk su akıt.", "why": "Mürekkep kumaştan akıp gider."},
		],
	},
	"oil_wool": {
		"principle": "Yünde de önce yağı emdir. Ama sakın ovma, yün keçeleşir; sabunu bastırıp kaldırarak çalış.",
		"steps": [
			{"clue": "Su yok! Önce yağı emecek ince bir pudra bul.", "nudge": "Çiçekli pembe teneke.", "why": "Yağı kumaştan çeker."},
			{"clue": "Pudranın yağı emmesi biraz sürer.", "nudge": "Lekeye ser, 15 dakika bekle.", "why": "Pudra yağı içine çeker."},
			{"clue": "Kalan yağ için nazik bir temizleyici seç; yün sıcağı sevmez.", "nudge": "Köpüren sıvı; yeşil pompalı şişe.", "why": "Kalan yağı yünü yıpratmadan çözer."},
			{"clue": "Yünü ovarsan lifleri birbirine girer, keçeleşir.", "nudge": "Bezle bastır, kaldır.", "why": "Sabun yağa ulaşır, yün korunur."},
		],
	},
}

const PRODUCT_NOTES := {
	"lemon": "Pası çözer. Yalnız beyaz pamukta kullan.",
	"salt": "Sıvıyı emer: taze şarap ve pas için.",
	"vinegar": "Durulamada sarılığı açar.",
	"baking_soda": "Suyla macun olur; ter ve toprak izini söker.",
	"talc": "Yağı emer. Sudan önce serp.",
	"liquid_soap": "Soğuk ya da ılık suda köpürür; son temizlik için.",
	"alcohol": "Çim ve mürekkebi çözer. İpekte ve yünde kullanma!",
	"gall_soap": "Toprak ve çim izine güçlü sabun.",
	"glycerin": "Kurumuş lekeyi yeniden yumuşatır.",
	"oxygen_bleach": "Klorsuz; beyazı güvenle açar.",
}

const ACTION_NOTES := {
	"soften": "Tarifte ürün lekede 10 dakika kalır. Oyunda hemen ilerleyebilirsin.",
	"sprinkle": "Tozu lekeye ser, emsin.",
	"dab": "Temiz bezle bastır, kaldır.",
	"rub": "Parmak ucunla küçük daireler çiz.",
	"soak": "Soğuk suya batır ve bekle.",
	"brush": "Kuruyan kabuğu fırçayla kaldır.",
	"paste": "Tozu birkaç damla suyla karıştır.",
	"rinse": "Tersinden soğuk su akıt.",
	"squeeze": "Limon suyunu lekeye damlat.",
	"sun": "Güneşte bırak, ağarsın.",
	"hot_water": "Lekeye sıcak su dök.",
}

# Sentence-case names; GameState labels are upper case and String.to_lower() mangles Turkish I.
const ACTION_NAMES := {
	"soften": "Yumuşat",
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

# The small drawn icon (ui_icon.gd) for each move. Waiting moves share the timer.
const ACTION_ICONS := {
	"soften": "timer",
	"sprinkle": "timer",
	"dab": "dab",
	"rub": "rub",
	"soak": "soak",
	"brush": "brush",
	"paste": "paste",
	"rinse": "rinse",
	"squeeze": "drop",
	"sun": "sun",
	"hot_water": "drop",
}

const GARMENT_HINTS := {
	"Beyaz gömlek": {
		"sort": ["Beyazlar renk kapar. Yanına tek bir renkli girse bile pembeleşir.", "Rengine bak: bembeyaz.", "Beyazlar ayrı yıkanınca grileşmez."],
		"dry": ["Güneş beyaz pamuğu soldurmaz, daha da beyazlatır.", "Rengi yok, kumaşı dayanıklı.", "Beyaz pamuk güneşte hem beyazlar hem çabuk kurur."],
		"fold": "Önce kolları arkaya katla: sol, sonra sağ. Sonra alttan yukarı ikiye katla.",
	},
	"İpek bluz": {
		"sort": ["Pudra pembe açık görünse de bir renk; beyazlara boya verebilir.", "Ne beyaz ne koyu: orta ton.", "Açık renkli ipek renklilerle yıkanır."],
		"dry": ["İpek hafiftir, asabilirsin; ama güneşte solar, parlaklığı gider.", "Işıktan uzak bir yere as.", "Gölgede ipek solmaz."],
		"fold": "Bluzu yüzüstü yatır, kolları içe katla, sonra alttan yukarı katla. İpeği bastırma.",
	},
	"Tişört": {
		"sort": ["Yeni kırmızı tişörtler ilk yıkamalarda boya bırakır. Beyazlara girerse onları pembeye boyar.", "Canlı ama açık bir renk.", "Kırmızı tişört beyazları pembeye boyar."],
		"dry": ["Canlı renkler güneşte çabuk solar.", "Rengi korunsun diye güneşten uzak as.", "Renkli tişört gölgede rengini korur."],
		"fold": "Kolları içe katla: önce sol, sonra sağ. Sonra baskı ortada kalsın diye alttan yukarı katla.",
	},
	"Yün kazak": {
		"sort": ["Koyu adaçayı yeşili çok boyalıdır; açık renklere boya verir.", "Koyu tonlarla birlikte yıkanır.", "Koyu yün koyularla yıkanır."],
		"dry": ["Islak yün çok ağırlaşır. Asarsan kendi ağırlığıyla sarkar, boyu uzar.", "Şekli bozulmasın diye yatay kurumalı.", "Düz serilen yün şeklini korur."],
		"fold": "Kazağı askıya değil rafa katla: kolları içe, sonra alttan yukarı. Askıda omuzları sarkar.",
	},
	"Kot": {
		"sort": ["Kotun indigo boyası yıllarca akar.", "Koyu mavi; en çok boya veren parça.", "Kotun indigosu açık renkleri boyar."],
		"dry": ["İndigo güneşte açılır; kot ağırdır ama asılabilir.", "Rengi korunsun diye güneşten uzak as.", "Kot gölgede rengini korur."],
		"fold": "Paçaları üst üste getir, sonra iki kez yukarı katla.",
	},
}

const WASH_GROUP_HINTS := {
	"white": ["Hiç boya vermeyen ama en çok boya kapan yükle başla.", "En açık renkli sepet.", "Temiz makinede önce beyazlar yıkanır."],
	"colored": ["Beyazlar bitti. Sırada az boya veren orta tonlar var.", "Pembe, kırmızı ve pastel yük.", "Renkliler koyulardan önce yıkanır."],
	"dark": ["Geriye en çok boya veren yük kaldı.", "Koyu mavi ve koyu yeşil yük.", "En çok boya veren yük en sona kalır."],
}

# Program hints follow what is actually in the load, not the basket color.
const DELICATE_LOAD_HINTS := ["Bu yükte %s var. Tek bir hassas parça bile olsa programı ona göre seç.", "Hassas kumaşı koruyan, yavaş dönen program.", "Hassas parça hızlı dönüşte yıpranır."]
const STURDY_LOAD_HINTS := ["Bu yükte ipek ya da yün yok; hepsi dayanıklı.", "Yükte hassas parça yok.", "Dayanıklı kumaş normal programı kaldırır."]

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
	"pockets": {"title": "Cepleri boşalt", "why": "Cepte unutulan mendil bütün yükü tüy yapar, kalem mürekkep akıtır."},
	"fasten": {"title": "Düğmeleri kapat", "why": "Açık düğmeler tamburda diğer kıyafetlere takılır."},
	"zip": {"title": "Fermuarı kapat", "why": "Açık fermuar tamburda diğer kıyafetleri çizer."},
	"label": {"title": "Bakım etiketini oku", "why": "Etiketteki işaretler doğru sıcaklığı ve kurutmayı söyler."},
	"flip": {"title": "Ters çevir", "why": "Ters çevirince renk ve baskı içte kalır, yıpranmaz."},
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

# The steps a variant really has, in order: {"step": 0-3, "kind": "product" or
# "action", "id": product or action id}. One-step formulas start at step 2.
static func recipe(stain: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var ids := [stain.product_one, stain.action_one, stain.product_two, stain.action_two]
	for step in range(4):
		if str(ids[step]).is_empty():
			continue
		result.append({"step": step, "kind": "product" if step % 2 == 0 else "action", "id": str(ids[step])})
	return result

static func formula_hint(stain: Dictionary, step: int, level: int, answer_name: String) -> String:
	var steps := steps_for(stain)
	if step < 0 or step >= steps.size():
		return principle_for(stain)
	var hint: Dictionary = steps[step]
	if level >= LEVEL_REVEAL:
		var is_product := step % 2 == 0
		if is_product:
			return _t("%s seç, sonra Uygula'ya dokun. %s") % [answer_name, _t(hint.why)]
		return _t("“%s” seç. %s") % [answer_name, _t(hint.why)]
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
