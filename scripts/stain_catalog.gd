class_name LaundryStainCatalog
extends RefCounted

# Garments and stains an order can be built from. Every text here is Turkish
# source text; the UI translates it when shown.

# Garment names double as art and hint keys (main.gd, care_hints.gd). "kind"
# names the garment without its fabric, for the care steps before the fabric
# is known.
const GARMENTS: Array[Dictionary] = [
	{"id": "white_shirt", "name": "Beyaz gömlek", "kind": "Gömlek", "group": "white", "fabric": "cotton", "delicate": false, "dry_method": "sun", "fold": ["left", "right", "up"], "color": Color("#eee9df")},
	{"id": "silk_blouse", "name": "İpek bluz", "kind": "Bluz", "group": "colored", "fabric": "silk", "delicate": true, "dry_method": "shade", "fold": ["left", "right", "up"], "color": Color("#d98f8b")},
	{"id": "tshirt", "name": "Tişört", "kind": "Tişört", "group": "colored", "fabric": "cotton", "delicate": false, "dry_method": "shade", "fold": ["left", "right", "up"], "color": Color("#d66b58")},
	{"id": "wool_sweater", "name": "Yün kazak", "kind": "Kazak", "group": "dark", "fabric": "wool", "delicate": true, "dry_method": "flat", "fold": ["left", "right", "up"], "color": Color("#60705a")},
	{"id": "jeans", "name": "Kot", "kind": "Pantolon", "group": "dark", "fabric": "denim", "delicate": false, "dry_method": "shade", "fold": ["right", "up", "up"], "color": Color("#587a9b")},
]

# Drying spots: white cotton bleaches in the sun, colors and silk fade there,
# and heavy wet wool stretches unless it lies flat.
const DRY_METHODS: Array[String] = ["sun", "shade", "flat"]
const DRY_NAMES := {"sun": "Güneşte as", "shade": "Gölgede as", "flat": "Düz ser"}

# Hisset: each test is a gesture on the garment and reveals one trait. Pinch
# and water each split the four fabrics two by two, so together they always
# name the fabric; palm and light single out only silk or wool.
const FABRIC_ORDER: Array[String] = ["cotton", "silk", "wool", "denim"]
const FABRIC_TESTS: Array[String] = ["pinch", "water", "palm", "light"]
const FABRIC_TEST_NAMES := {"pinch": "Sık", "water": "Su damlat", "palm": "Avuçla", "light": "Işığa tut"}
const FABRICS := {
	"cotton": {"name": "Pamuk", "traits": {"pinch": "ince", "water": "emer", "palm": "ılık", "light": "mat"}},
	"silk": {"name": "İpek", "traits": {"pinch": "ince", "water": "boncuklanır", "palm": "serin", "light": "parlak"}},
	"wool": {"name": "Yün", "traits": {"pinch": "kalın", "water": "boncuklanır", "palm": "sıcak", "light": "mat"}},
	"denim": {"name": "Kot kumaşı", "traits": {"pinch": "kalın", "water": "emer", "palm": "ılık", "light": "mat"}},
}

# Care notebook: one card per garment type, opened by delivering it spotless.
const CARE_CARDS := {
	"white_shirt": {"title": "Beyaz pamuk", "rules": ["Yalnız beyazlarla, normal program", "Cepleri boşalt, düğmeleri kapat", "Güneşte as; güneş beyazı açar"], "miss": "Tek bir renkli parça: bütün yük pembeye boyanır"},
	"silk_blouse": {"title": "İpek", "rules": ["Renkliler sepeti, hassas program", "Alkol ve limon kullanma", "Gölgede as; güneş ipeği soldurur"], "miss": "Alkol ya da limon: rengi açılır, 1 can gider"},
	"tshirt": {"title": "Renkli pamuk", "rules": ["Renkliler sepeti", "Yükte hassas parça yoksa normal program", "Gölgede as; renk solmasın"], "miss": "Beyazlarla yıkamak: boyası akar"},
	"wool_sweater": {"title": "Yün", "rules": ["Koyular sepeti, hassas program", "Asla ovma", "Düz serilerek kurut"], "miss": "Ovmak ya da asmak: keçeleşir, boyu uzar"},
	"jeans": {"title": "Kot", "rules": ["Koyular sepeti, normal program", "Fermuarı kapat, ters çevir", "Gölgede as; indigo solmasın"], "miss": "Açık fermuar: yanındaki parçayı çizer"},
}

# Traps the rules actually punish (penalty keys point at economy_rules.gd).
const TRAPS: Array[Dictionary] = [
	{"title": "Alkol ya da limon + ipek/yün", "result": "Renk açılır: parça -%d ve 1 can gider.", "penalty": "fabric"},
	{"title": "Sıcak su + leke", "result": "Leke liflere kilitlenir: parça -%d ve 1 can gider.", "penalty": "hot_water"},
	{"title": "Lekeye yanlış ürün", "result": "Uygun olmayan ürün 1 doz harcar ve kaliteyi %d azaltır; can eksiltmez.", "penalty": "product"},
	{"title": "Yünü ya da ıslak çamuru ovmak", "result": "Yün keçeleşir, çamur kumaşa işler: parça -%d.", "penalty": "move"},
	{"title": "Koyuyu açık renkten önce yıkamak", "result": "Boya akar: sırası gelen yükteki parçalar -%d.", "penalty": "wash_order"},
	{"title": "Hassas parçayı normal programda yıkamak", "result": "İpek ve yün yıpranır: o yükteki parçalar -%d ve 1 can gider.", "penalty": "program"},
	{"title": "Yanlış yerde kurutmak", "result": "Renk solar, yün uzar, beyaz sararır: parça -%d ve 1 can gider. İlk seferinde yalnız uyarılırsın.", "penalty": "drying"},
	{"title": "Kumaşı yanlış tanımak", "result": "Hisset'te yanlış kumaş seçmek: parça -%d ve 1 can gider.", "penalty": "fabric_guess"},
	{"title": "Çok kötü teslim", "result": "Sipariş %%%d temizliğin altında kalırsa ödeme alınmaz ve 1 can gider.", "penalty": "delivery"},
]

# Who brings the basket (shown on the delivery receipt).
const CUSTOMERS: Array[String] = ["Ayla Teyze", "Mert Bey", "Selin", "Kerem", "Defne", "Emre Amca", "Nazan Teyze", "Baran"]

# Alcohol and lemon strip color from silk and wool (costs a life).
const SENSITIVE_FABRICS: Array[String] = ["silk", "wool"]
const HARSH_PRODUCTS: Array[String] = ["alcohol", "lemon"]

# Products a player could plausibly mistake for one another.
const PRODUCT_FAMILIES: Array = [
	["salt", "talc", "baking_soda"],
	["liquid_soap", "gall_soap", "glycerin"],
	["alcohol", "vinegar", "lemon"],
	["oxygen_bleach", "baking_soda", "salt"],
]

# Each stain has variants; "stage" is the first ProgressionRules stage in which
# the variant can appear in an order. A variant with no product_one is a
# one-step formula (only the second product and move are needed).
const STAINS: Array[Dictionary] = [
	{"id": "coffee", "name": "Kahve", "variants": [
		{"id": "dried", "label": "Kurumuş", "garment": "white_shirt", "product_one": "glycerin", "action_one": "soften", "product_two": "liquid_soap", "action_two": "dab", "action_repeats": 3, "warning": "Ovma, sıcak su da dökme: leke kalıcı olur.", "stage": 0},
		{"id": "fresh", "label": "Taze", "garment": "white_shirt", "product_one": "", "action_one": "", "product_two": "liquid_soap", "action_two": "dab", "action_repeats": 2, "warning": "Sıcak su taze kahveyi de kalıcı yapar.", "hint": "coffee_fresh", "stage": 4},
	]},
	{"id": "wine", "name": "Kırmızı şarap", "variants": [
		{"id": "fresh", "label": "Taze", "garment": "white_shirt", "product_one": "salt", "action_one": "sprinkle", "product_two": "oxygen_bleach", "action_two": "soak", "action_repeats": 1, "warning": "Ovarsan şarap halkası büyür.", "stage": 0,
			"water_temperature": {"preferred": "cold", "why": "Soğuk su, şarap halkasını sabitlemeden lekeyi açar."}},
		{"id": "set", "label": "Sabitlenmiş", "garment": "white_shirt", "product_one": "glycerin", "action_one": "soften", "product_two": "oxygen_bleach", "action_two": "soak", "action_repeats": 1, "warning": "Tuz işe yaramaz; bu leke yalnız gliserinle yumuşar.", "hint": "wine_set", "stage": 5},
	]},
	{"id": "grass", "name": "Çim", "variants": [
		{"id": "denim", "label": "Kot", "garment": "jeans", "product_one": "alcohol", "action_one": "dab", "product_two": "gall_soap", "action_two": "rub", "action_repeats": 2, "warning": "İpekte ve yünde alkol rengi soldurur.", "stage": 0},
	]},
	{"id": "oil", "name": "Yağ", "variants": [
		{"id": "cotton", "label": "Pamuk", "garment": "tshirt", "product_one": "talc", "action_one": "sprinkle", "product_two": "liquid_soap", "action_two": "rub", "action_repeats": 2, "warning": "Önce su dökersen yağ yayılır.", "stage": 0},
		{"id": "wool", "label": "Yün", "garment": "wool_sweater", "product_one": "talc", "action_one": "sprinkle", "product_two": "liquid_soap", "action_two": "dab", "action_repeats": 2, "warning": "Yünü ovma; alkol ve limon da rengini soldurur.", "hint": "oil_wool", "stage": 4},
	]},
	{"id": "ink", "name": "Mürekkep", "variants": [
		{"id": "cotton", "label": "Pamuk", "garment": "white_shirt", "product_one": "alcohol", "action_one": "dab", "product_two": "liquid_soap", "action_two": "rinse", "action_repeats": 1, "warning": "Ortadan başlama; kenardan ortaya çalış.", "stage": 0},
		{"id": "silk", "label": "İpek", "garment": "silk_blouse", "product_one": "glycerin", "action_one": "dab", "product_two": "liquid_soap", "action_two": "rinse", "action_repeats": 1, "warning": "İpekte alkol ve limon rengi soldurur.", "hint": "ink_silk", "stage": 4},
	]},
	{"id": "mud", "name": "Çamur", "variants": [
		{"id": "denim", "label": "Kot", "garment": "jeans", "product_one": "gall_soap", "action_one": "brush", "product_two": "baking_soda", "action_two": "paste", "action_repeats": 2, "warning": "Çamuru ıslakken ovma.", "stage": 0},
	]},
	{"id": "sweat", "name": "Ter sarısı", "variants": [
		{"id": "cotton", "label": "Pamuk", "garment": "white_shirt", "product_one": "baking_soda", "action_one": "paste", "product_two": "vinegar", "action_two": "rinse", "action_repeats": 1, "warning": "Sıcak ütü sarılığı kalıcı yapar.", "stage": 0},
	]},
	{"id": "rust", "name": "Pas", "variants": [
		{"id": "cotton", "label": "Pamuk", "garment": "white_shirt", "product_one": "lemon", "action_one": "squeeze", "product_two": "salt", "action_two": "sun", "action_repeats": 1, "warning": "Limonu yalnız beyaz pamukta kullan.", "stage": 0},
	]},
]

static func garment(type_id: String) -> Dictionary:
	for entry in GARMENTS:
		if entry.id == type_id:
			return entry
	return {}

static func garment_ids() -> Array[String]:
	var ids: Array[String] = []
	for entry in GARMENTS:
		ids.append(entry.id)
	return ids

static func stain(stain_id: String) -> Dictionary:
	for entry in STAINS:
		if entry.id == stain_id:
			return entry
	return {}

static func has_variant(stain_id: String, variant_id: String) -> bool:
	for entry in stain(stain_id).get("variants", []):
		if entry.id == variant_id:
			return true
	return false

static func default_variant(stain_id: String) -> String:
	var variants: Array = stain(stain_id).get("variants", [])
	return variants[0].id if not variants.is_empty() else ""

# One flat dictionary per stain variant, shaped like the old single-formula
# stain entries so care steps, hints and art keep a single code path.
static func variant(stain_id: String, variant_id: String) -> Dictionary:
	var base := stain(stain_id)
	if base.is_empty():
		return {}
	var chosen: Dictionary = base.variants[0]
	for entry in base.variants:
		if entry.id == variant_id:
			chosen = entry
	var worn_by := garment(chosen.garment)
	return {
		"id": base.id,
		"name": base.name,
		"variant": chosen.id,
		"variant_label": chosen.label,
		"garment_type": chosen.garment,
		"garment": worn_by.name,
		"garment_kind": worn_by.kind,
		"fabric": worn_by.fabric,
		"product_one": chosen.product_one,
		"action_one": chosen.action_one,
		"product_two": chosen.product_two,
		"action_two": chosen.action_two,
		"action_repeats": chosen.action_repeats,
		"water_temperature": chosen.get("water_temperature", {}),
		"warning": chosen.warning,
		"hint": chosen.get("hint", base.id),
		"stage": chosen.stage,
	}

static func variant_key(stain_id: String, variant_id: String) -> String:
	return "%s:%s" % [stain_id, variant_id]

static func damages_fabric(product_id: String, fabric: String) -> bool:
	return product_id in HARSH_PRODUCTS and fabric in SENSITIVE_FABRICS

static func formula_products() -> Array[String]:
	var result: Array[String] = []
	for entry in STAINS:
		for option in entry.variants:
			for product_id in [option.product_one, option.product_two]:
				if not product_id.is_empty() and not result.has(product_id):
					result.append(product_id)
	return result

static func formula_actions() -> Array[String]:
	var result: Array[String] = []
	for entry in STAINS:
		for option in entry.variants:
			for action_id in [option.action_one, option.action_two]:
				if not action_id.is_empty() and not result.has(action_id):
					result.append(action_id)
	return result

static func related_products(product_id: String) -> Array[String]:
	var result: Array[String] = []
	for family in PRODUCT_FAMILIES:
		if product_id in family:
			for member in family:
				if member != product_id and not result.has(member):
					result.append(member)
	return result
