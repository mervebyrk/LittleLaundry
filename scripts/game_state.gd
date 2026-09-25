class_name LaundryGameState
extends RefCounted

signal changed
signal save_requested
signal feedback_event(success: bool, intensity: String)

const PHASE_FORMULA := "formula"
const PHASE_PREPARE := "prepare"
const PHASE_SORT := "sort"
const PHASE_WASH := "wash"
const PHASE_DRY := "dry"
const PHASE_FOLD := "fold"
const PHASE_DELIVERY := "delivery"

const WASH_ORDER: Array[String] = ["white", "colored", "dark"]
const WASH_PROGRAMS := {"white": "normal", "colored": "delicate", "dark": "delicate"}
const STAIN_ACTIONS := {
	"soften": "10 DK YUMUŞAT",
	"sprinkle": "SERP VE BEKLET",
	"dab": "TAMPONLA",
	"rub": "HAFİFÇE OV",
	"soak": "SOĞUK SUDA BEKLET",
	"brush": "KURUYUNCA FIRÇALA",
	"paste": "MACUN YAP",
	"rinse": "SOĞUK SUYLA DURULA",
	"squeeze": "LİMON SIK",
	"sun": "GÜNEŞTE BEKLET",
	"hot_water": "SICAK SU UYGULA",
}
const STAIN_ATLAS: Array[Dictionary] = [
	{"id": "coffee", "name": "Kahve", "garment": "Beyaz gömlek", "garment_color": Color("#eee9df"), "product_one": "glycerin", "action_one": "soften", "product_two": "liquid_soap", "action_two": "dab", "action_repeats": 3, "formula": "Gliserin → Yumuşat → Sıvı sabun → Tamponla", "warning": "Ovmak ve sıcak su lekeyi sabitler."},
	{"id": "wine", "name": "Kırmızı şarap", "garment": "Beyaz bluz", "garment_color": Color("#f1e8dc"), "product_one": "salt", "action_one": "sprinkle", "product_two": "oxygen_bleach", "action_two": "soak", "action_repeats": 1, "formula": "Tuz → Serp → Oksijenli ağartıcı → Beklet", "warning": "Ovmak leke halkasını büyütür."},
	{"id": "grass", "name": "Çim", "garment": "Kot", "garment_color": Color("#587a9b"), "product_one": "alcohol", "action_one": "dab", "product_two": "gall_soap", "action_two": "rub", "action_repeats": 2, "formula": "Tıbbi alkol → Tamponla → Safra sabunu → Hafifçe ov", "warning": "İpek ve yünde alkol renk açar."},
	{"id": "oil", "name": "Yağ", "garment": "Tişört", "garment_color": Color("#d66b58"), "product_one": "talc", "action_one": "sprinkle", "product_two": "liquid_soap", "action_two": "rub", "action_repeats": 2, "formula": "Talk pudrası → Serp → Sıvı sabun → Hafifçe ov", "warning": "Önce su kullanmak yağı yayar."},
	{"id": "ink", "name": "Mürekkep", "garment": "Gömlek", "garment_color": Color("#d9e3e8"), "product_one": "alcohol", "action_one": "dab", "product_two": "liquid_soap", "action_two": "rinse", "action_repeats": 1, "formula": "Tıbbi alkol → Tamponla → Sıvı sabun → Durula", "warning": "Dıştan içe çalış; ortadan başlama."},
	{"id": "mud", "name": "Çamur", "garment": "Kot", "garment_color": Color("#587a9b"), "product_one": "gall_soap", "action_one": "brush", "product_two": "baking_soda", "action_two": "paste", "action_repeats": 2, "formula": "Safra sabunu → Fırçala → Karbonat → Macun yap", "warning": "Çamuru ıslakken ovma."},
	{"id": "sweat", "name": "Ter sarısı", "garment": "Beyaz gömlek", "garment_color": Color("#eee9df"), "product_one": "baking_soda", "action_one": "paste", "product_two": "vinegar", "action_two": "rinse", "action_repeats": 1, "formula": "Karbonat → Macun yap → Sirke → Durula", "warning": "Sıcak ütü sarılığı kalıcı yapar."},
	{"id": "rust", "name": "Pas", "garment": "Beyaz pamuk", "garment_color": Color("#eee9df"), "product_one": "lemon", "action_one": "squeeze", "product_two": "salt", "action_two": "sun", "action_repeats": 1, "formula": "Limon → Sık → Tuz → Güneşte beklet", "warning": "Limon yalnızca beyaz pamukta güvenli."},
]

const STAIN_PRODUCT_ONE := 0
const STAIN_ACTION_ONE := 1
const STAIN_PRODUCT_TWO := 2
const STAIN_ACTION_TWO := 3
const STAIN_COMPLETE := 4

const PRODUCTS := {
	"lemon": {"name": "Limon", "price": 8, "doses": 2, "color": Color("#e8c85c")},
	"salt": {"name": "Tuz", "price": 10, "doses": 6, "color": Color("#e8dfd2")},
	"vinegar": {"name": "Sirke", "price": 15, "doses": 5, "color": Color("#e8b477")},
	"baking_soda": {"name": "Karbonat", "price": 15, "doses": 5, "color": Color("#c9d9e7")},
	"talc": {"name": "Talk pudrası", "price": 18, "doses": 5, "color": Color("#e7d7cf")},
	"liquid_soap": {"name": "Sıvı sabun", "price": 20, "doses": 6, "color": Color("#8fc9b5")},
	"alcohol": {"name": "Tıbbi alkol", "price": 25, "doses": 4, "color": Color("#99c4d8")},
	"gall_soap": {"name": "Safra sabunu", "price": 28, "doses": 6, "color": Color("#d4b578")},
	"glycerin": {"name": "Gliserin", "price": 30, "doses": 4, "color": Color("#9dbed8")},
	"oxygen_bleach": {"name": "Oksijenli ağartıcı", "price": 35, "doses": 5, "color": Color("#a9cde1")},
}

const GARMENTS: Array[Dictionary] = [
	{"name": "Beyaz gömlek", "group": "white", "delicate": false, "dry_method": "hang", "fold": ["left", "right", "up"], "color": Color("#eee9df")},
	{"name": "İpek bluz", "group": "colored", "delicate": true, "dry_method": "hang", "fold": ["left", "right", "up"], "color": Color("#d98f8b")},
	{"name": "Tişört", "group": "colored", "delicate": false, "dry_method": "hang", "fold": ["left", "right", "up"], "color": Color("#d66b58")},
	{"name": "Yün kazak", "group": "dark", "delicate": true, "dry_method": "flat", "fold": ["left", "right", "up"], "color": Color("#60705a")},
	{"name": "Kot", "group": "dark", "delicate": false, "dry_method": "hang", "fold": ["right", "up", "up"], "color": Color("#587a9b")},
]

var phase := PHASE_FORMULA
var hearts := 3
var coins := 12
var stain_progress := 0
var stain_step := STAIN_PRODUCT_ONE
var stain_action_count := 0
var selected_product := ""
var stock := {
	"lemon": 2,
	"salt": 6,
	"vinegar": 5,
	"baking_soda": 5,
	"talc": 5,
	"liquid_soap": 6,
	"alcohol": 4,
	"gall_soap": 6,
	"glycerin": 4,
	"oxygen_bleach": 5,
}
var discovered_stains: Array[String] = []
var completed_orders := 0
var garment_index := 0
var sorted := {"white": [], "colored": [], "dark": []}
var wash_index := 0
var selected_wash_group := ""
var dry_index := 0
var fold_index := 0
var fold_step := 0
var feedback := "Lekeyi incele ve ilk bakım ürününü seç."

func toggle_product(product_id: String) -> void:
	if phase != PHASE_FORMULA or not PRODUCTS.has(product_id):
		return
	if stain_step != STAIN_PRODUCT_ONE and stain_step != STAIN_PRODUCT_TWO:
		return
	selected_product = "" if selected_product == product_id else product_id
	feedback = "Seçim: " + (PRODUCTS[selected_product].name if not selected_product.is_empty() else "—")
	changed.emit()

func apply_formula() -> bool:
	if phase != PHASE_FORMULA or (stain_step != STAIN_PRODUCT_ONE and stain_step != STAIN_PRODUCT_TWO):
		return false
	if selected_product.is_empty():
		feedback = "Önce raftan bir ürün seç."
		changed.emit()
		return false
	if stock[selected_product] <= 0:
		feedback = PRODUCTS[selected_product].name + " bitmiş."
		changed.emit()
		feedback_event.emit(false, "error")
		return false

	stock[selected_product] -= 1
	var stain := current_stain()
	var expected: String = stain.product_one if stain_step == STAIN_PRODUCT_ONE else stain.product_two
	if selected_product != expected:
		feedback = PRODUCTS[selected_product].name + " bu adımda işe yaramadı; bir doz harcandı."
		selected_product = ""
		changed.emit()
		feedback_event.emit(false, "error")
		return false

	if stain_step == STAIN_PRODUCT_ONE:
		stain_step = STAIN_ACTION_ONE
		stain_progress = 25
		feedback = "%s uygulandı. Şimdi doğru hareketi yap." % PRODUCTS[expected].name
	else:
		stain_step = STAIN_ACTION_TWO
		stain_progress = 70
		feedback = "%s uygulandı. Son bakım hareketini yap." % PRODUCTS[expected].name
	selected_product = ""
	changed.emit()
	feedback_event.emit(true, "light")
	return true

func perform_stain_action(action_id: String) -> bool:
	if phase != PHASE_FORMULA:
		return false
	var stain := current_stain()
	if stain_step == STAIN_ACTION_ONE:
		if action_id != stain.action_one:
			stain_progress = maxi(0, stain_progress - 10)
			feedback = stain.warning
			changed.emit()
			feedback_event.emit(false, "error")
			return false
		stain_step = STAIN_PRODUCT_TWO
		stain_progress = 45
		feedback = "İlk işlem tamam. Şimdi ikinci ürünü seç."
		changed.emit()
		feedback_event.emit(true, "light")
		return true
	if stain_step == STAIN_ACTION_TWO:
		if action_id != stain.action_two:
			stain_progress = maxi(50, stain_progress - 10)
			feedback = stain.warning
			changed.emit()
			feedback_event.emit(false, "error")
			return false
		stain_action_count += 1
		var repeats: int = stain.action_repeats
		stain_progress = mini(100, 70 + roundi(30.0 * stain_action_count / repeats))
		if stain_action_count >= repeats:
			stain_step = STAIN_COMPLETE
			feedback = "%s lekesi tamamen çıktı!" % stain.name
			if not discovered_stains.has(stain.id):
				discovered_stains.append(stain.id)
				save_requested.emit()
		else:
			feedback = "Güzel! Aynı hareketi %d kez daha yap." % (repeats - stain_action_count)
		changed.emit()
		feedback_event.emit(true, "complete" if stain_step == STAIN_COMPLETE else "light")
		return true
	return false

func continue_from_formula() -> bool:
	if phase != PHASE_FORMULA or stain_step != STAIN_COMPLETE:
		return false
	phase = PHASE_PREPARE
	feedback = "%s parçasını yıkamadan önce ters çevir." % current_stain().garment
	changed.emit()
	return true

func flip_garment() -> bool:
	if phase != PHASE_PREPARE:
		return false
	phase = PHASE_SORT
	feedback = GARMENTS[0].name + " hangi sepete ait?"
	changed.emit()
	return true

func sort_current(group: String) -> bool:
	if phase != PHASE_SORT or garment_index >= GARMENTS.size():
		return false
	var garment: Dictionary = GARMENTS[garment_index]
	if garment.group != group:
		hearts = maxi(0, hearts - 1)
		feedback = garment.name + " bu sepete ait değil."
		changed.emit()
		feedback_event.emit(false, "error")
		return false

	sorted[group].append(garment.name)
	garment_index += 1
	if garment_index >= GARMENTS.size():
		phase = PHASE_WASH
		feedback = "Yıkamaya en açık renkten başla."
	else:
		feedback = GARMENTS[garment_index].name + " hangi sepete ait?"
	changed.emit()
	feedback_event.emit(true, "light")
	return true

func select_wash_group(group: String) -> bool:
	if phase != PHASE_WASH or wash_index >= WASH_ORDER.size():
		return false
	var expected := WASH_ORDER[wash_index]
	if group != expected:
		hearts = maxi(0, hearts - 1)
		feedback = "Renk akmasını önlemek için açıktan koyuya ilerle."
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	selected_wash_group = group
	feedback = "%s yükü seçildi. Kumaşa uygun programı seç." % _group_name(group)
	changed.emit()
	feedback_event.emit(true, "light")
	return true

func run_wash_program(program: String) -> bool:
	if phase != PHASE_WASH or selected_wash_group.is_empty():
		return false
	var expected: String = WASH_PROGRAMS[selected_wash_group]
	if program != expected:
		hearts = maxi(0, hearts - 1)
		feedback = "Bu yük %s program istiyor." % ("Hassas" if expected == "delicate" else "Normal")
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	wash_index += 1
	selected_wash_group = ""
	if wash_index == WASH_ORDER.size():
		phase = PHASE_DRY
		feedback = "Temiz parçaları tek tek kurumaya as."
	else:
		feedback = "Sıradaki yükü seç."
	changed.emit()
	feedback_event.emit(true, "complete")
	return true

func wash_group(group: String) -> bool:
	return select_wash_group(group)

func dry_current(method: String) -> bool:
	if phase != PHASE_DRY or dry_index >= GARMENTS.size():
		return false
	var garment: Dictionary = GARMENTS[dry_index]
	if method != garment.dry_method:
		hearts = maxi(0, hearts - 1)
		feedback = "%s için doğru kurutma: %s." % [garment.name, "Düz ser" if garment.dry_method == "flat" else "İpe as"]
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	dry_index += 1
	if dry_index == GARMENTS.size():
		phase = PHASE_FOLD
		feedback = "Kuruyan parçaları düzgünce katla."
	else:
		feedback = GARMENTS[dry_index].name + " kurumaya hazır."
	changed.emit()
	feedback_event.emit(true, "light")
	return true

func fold_current(direction: String) -> bool:
	if phase != PHASE_FOLD or fold_index >= GARMENTS.size():
		return false
	var garment: Dictionary = GARMENTS[fold_index]
	var sequence: Array = garment.fold
	var expected: String = sequence[fold_step]
	if direction != expected:
		hearts = maxi(0, hearts - 1)
		feedback = "Kat izi yanlış yönde. Sıradaki hareket: %s." % _direction_name(expected)
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	fold_step += 1
	if fold_step < sequence.size():
		feedback = "%s: %d / %d kat tamamlandı." % [garment.name, fold_step, sequence.size()]
		changed.emit()
		feedback_event.emit(true, "light")
		return true
	fold_index += 1
	fold_step = 0
	if fold_index == GARMENTS.size():
		phase = PHASE_DELIVERY
		coins += calculate_payment()
		completed_orders += 1
		feedback = "Sipariş teslim edildi. Eline sağlık!"
		save_requested.emit()
	else:
		feedback = GARMENTS[fold_index].name + " sırada."
	changed.emit()
	feedback_event.emit(true, "celebrate" if phase == PHASE_DELIVERY else "complete")
	return true

func current_drying_garment() -> Dictionary:
	if dry_index >= GARMENTS.size():
		return {}
	return GARMENTS[dry_index]

func current_folding_garment() -> Dictionary:
	if fold_index >= GARMENTS.size():
		return {}
	return GARMENTS[fold_index]

func calculate_payment() -> int:
	var payment := 0
	for garment in GARMENTS:
		payment += 20 if garment.name == "Beyaz gömlek" else 10
	return payment

func current_stain() -> Dictionary:
	return STAIN_ATLAS[completed_orders % STAIN_ATLAS.size()]

func buy_product(product_id: String) -> bool:
	if not PRODUCTS.has(product_id):
		return false
	var product: Dictionary = PRODUCTS[product_id]
	var package_doses: int = product.doses
	var max_doses := package_doses * 2
	if stock[product_id] + package_doses > max_doses:
		feedback = "%s rafı zaten dolu." % product.name
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	if coins < product.price:
		feedback = "%s için yeterli altının yok." % product.name
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	coins -= product.price
	stock[product_id] += package_doses
	feedback = "%s alındı: +%d doz." % [product.name, package_doses]
	changed.emit()
	save_requested.emit()
	feedback_event.emit(true, "complete")
	return true

func current_garment() -> Dictionary:
	if garment_index >= GARMENTS.size():
		return {}
	return GARMENTS[garment_index]

func reset() -> void:
	phase = PHASE_FORMULA
	hearts = 3
	stain_progress = 0
	stain_step = STAIN_PRODUCT_ONE
	stain_action_count = 0
	selected_product = ""
	garment_index = 0
	sorted = {"white": [], "colored": [], "dark": []}
	wash_index = 0
	selected_wash_group = ""
	dry_index = 0
	fold_index = 0
	fold_step = 0
	feedback = "%s lekesini incele ve ilk bakım ürününü seç." % current_stain().name
	changed.emit()

func _group_name(group: String) -> String:
	return {"white": "Beyazlar", "colored": "Renkliler", "dark": "Koyular"}.get(group, group)

func _direction_name(direction: String) -> String:
	return {"left": "sola", "right": "sağa", "up": "yukarı", "down": "aşağı"}.get(direction, direction)
