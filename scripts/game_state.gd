class_name LaundryGameState
extends RefCounted

const EconomyRules = preload("res://scripts/economy_rules.gd")
const WashQueue = preload("res://scripts/wash_queue.gd")
const ProgressionRules = preload("res://scripts/progression_rules.gd")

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
var hearts := EconomyRules.MAX_LIVES
var coins := 12
var order_quality := 100
var order_mistakes := 0
var last_payment := 0
var last_delivery_accepted := true
var next_life_at := 0
var machine_slots := 1
var drying_slots := 2
var folding_slots := 1
var processed_transactions: Array[String] = []
var last_rewarded_ad_at := 0
var support_reward_claimed := false
var product_ad_day := -1
var product_ads_used := 0
var store_revealed := false
# Developer boosts (debug builds only, applied from the dev area; never saved with progress).
var dev_wash_seconds := 0
var dev_infinite_lives := false
var dev_infinite_stock := false
var wash_queue = WashQueue.new()
var side_task_stain_index := -1
var side_task_step := STAIN_PRODUCT_ONE
var side_task_action_count := 0
var side_tasks_completed := 0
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
var order_complexity_tier := 0
var garment_index := 0
var sorted := {"white": [], "colored": [], "dark": []}
var wash_index := 0
var selected_wash_group := ""
var dry_index := 0
var fold_index := 0
var fold_step := 0
var feedback := ""

func _init() -> void:
	feedback = tr("Lekeyi incele ve ilk bakım ürününü seç.")

func toggle_product(product_id: String) -> void:
	if phase != PHASE_FORMULA or not PRODUCTS.has(product_id):
		return
	if stain_step != STAIN_PRODUCT_ONE and stain_step != STAIN_PRODUCT_TWO:
		return
	selected_product = "" if selected_product == product_id else product_id
	feedback = tr("Seçim: %s") % (tr(PRODUCTS[selected_product].name) if not selected_product.is_empty() else "—")
	changed.emit()

func apply_formula() -> bool:
	if phase != PHASE_FORMULA or (stain_step != STAIN_PRODUCT_ONE and stain_step != STAIN_PRODUCT_TWO):
		return false
	if selected_product.is_empty():
		feedback = tr("Önce raftan bir ürün seç.")
		changed.emit()
		return false
	if stock[selected_product] <= 0:
		feedback = tr("%s bitmiş.") % tr(PRODUCTS[selected_product].name)
		changed.emit()
		feedback_event.emit(false, "error")
		return false

	_use_dose(selected_product)
	var stain := current_stain()
	var expected: String = stain.product_one if stain_step == STAIN_PRODUCT_ONE else stain.product_two
	if selected_product != expected:
		_penalize_quality(5)
		feedback = tr("%s bu adımda işe yaramadı; bir doz harcandı.") % tr(PRODUCTS[selected_product].name)
		selected_product = ""
		changed.emit()
		feedback_event.emit(false, "error")
		return false

	if stain_step == STAIN_PRODUCT_ONE:
		stain_step = STAIN_ACTION_ONE
		stain_progress = 25
		feedback = tr("%s uygulandı. Şimdi doğru hareketi yap.") % tr(PRODUCTS[expected].name)
	else:
		stain_step = STAIN_ACTION_TWO
		stain_progress = 70
		feedback = tr("%s uygulandı. Son bakım hareketini yap.") % tr(PRODUCTS[expected].name)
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
			_penalize_quality(8)
			stain_progress = maxi(0, stain_progress - 10)
			feedback = tr(stain.warning)
			changed.emit()
			feedback_event.emit(false, "error")
			return false
		stain_step = STAIN_PRODUCT_TWO
		stain_progress = 45
		feedback = tr("İlk işlem tamam. Şimdi ikinci ürünü seç.")
		changed.emit()
		feedback_event.emit(true, "light")
		return true
	if stain_step == STAIN_ACTION_TWO:
		if action_id != stain.action_two:
			_penalize_quality(8)
			stain_progress = maxi(50, stain_progress - 10)
			feedback = tr(stain.warning)
			changed.emit()
			feedback_event.emit(false, "error")
			return false
		stain_action_count += 1
		var repeats: int = stain.action_repeats
		stain_progress = mini(100, 70 + roundi(30.0 * stain_action_count / repeats))
		if stain_action_count >= repeats:
			stain_step = STAIN_COMPLETE
			feedback = tr("%s lekesi tamamen çıktı!") % tr(stain.name)
			if not discovered_stains.has(stain.id):
				discovered_stains.append(stain.id)
				save_requested.emit()
		else:
			feedback = tr("Güzel! Aynı hareketi %d kez daha yap.") % (repeats - stain_action_count)
		changed.emit()
		feedback_event.emit(true, "complete" if stain_step == STAIN_COMPLETE else "light")
		return true
	return false

func continue_from_formula() -> bool:
	if phase != PHASE_FORMULA or stain_step != STAIN_COMPLETE:
		return false
	phase = PHASE_PREPARE
	feedback = tr("%s parçasını yıkamadan önce ters çevir.") % tr(current_stain().garment)
	changed.emit()
	return true

func flip_garment() -> bool:
	if phase != PHASE_PREPARE:
		return false
	phase = PHASE_SORT
	feedback = tr("%s hangi sepete ait?") % tr(GARMENTS[0].name)
	changed.emit()
	return true

func active_garments() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for index in range(mini(ProgressionRules.garment_count_for_tier(order_complexity_tier), GARMENTS.size())):
		result.append(GARMENTS[index])
	return result

func active_wash_order() -> Array[String]:
	var result: Array[String] = []
	var garments := active_garments()
	for group in WASH_ORDER:
		for garment in garments:
			if garment.group == group:
				result.append(group)
				break
	return result

func sort_current(group: String) -> bool:
	var garments := active_garments()
	if phase != PHASE_SORT or garment_index >= garments.size():
		return false
	var garment: Dictionary = garments[garment_index]
	if garment.group != group:
		_penalize_quality(12)
		feedback = tr("%s bu sepete ait değil. Sipariş kalitesi %d.") % [tr(garment.name), order_quality]
		changed.emit()
		feedback_event.emit(false, "error")
		return false

	sorted[group].append(garment.name)
	garment_index += 1
	if garment_index >= garments.size():
		phase = PHASE_WASH
		feedback = tr("Yıkamaya en açık renkten başla.")
	else:
		feedback = tr("%s hangi sepete ait?") % tr(garments[garment_index].name)
	changed.emit()
	feedback_event.emit(true, "light")
	return true

func select_wash_group(group: String, now: int = -1) -> bool:
	var order := active_wash_order()
	if phase != PHASE_WASH or wash_index >= order.size():
		return false
	var current_time := _resolve_time(now)
	if wash_queue.available_slots(current_time) <= 0:
		feedback = tr("Tüm makineler çalışıyor. Bir yük bitince yenisini başlatabilirsin.")
		changed.emit()
		return false
	var expected := order[wash_index]
	if group != expected:
		_penalize_quality(15)
		feedback = tr("Renk akmasını önlemek için açıktan koyuya ilerle. Kalite %d.") % order_quality
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	selected_wash_group = group
	feedback = tr("%s yükü seçildi. Kumaşa uygun programı seç.") % _group_name(group)
	changed.emit()
	feedback_event.emit(true, "light")
	return true

func run_wash_program(program: String, now: int = -1) -> bool:
	if phase != PHASE_WASH or selected_wash_group.is_empty():
		return false
	var current_time := _resolve_time(now)
	var expected: String = WASH_PROGRAMS[selected_wash_group]
	if program != expected:
		_penalize_quality(18)
		feedback = tr("Bu yük %s program istiyor. Kalite %d.") % [tr("Hassas") if expected == "delicate" else tr("Normal"), order_quality]
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	var duration := dev_wash_seconds if dev_wash_seconds > 0 else ProgressionRules.wash_duration_seconds(completed_orders)
	var job := wash_queue.start_job(completed_orders, selected_wash_group, program, current_time, duration)
	if job.is_empty():
		feedback = tr("Boş makine yok. Çalışan yükün süresini odadan takip edebilirsin.")
		changed.emit()
		return false
	wash_index += 1
	selected_wash_group = ""
	if wash_index == active_wash_order().size():
		feedback = tr("Tüm yükler sırada. Son makine bitince kurutmaya geçilecek.")
	else:
		var duration_text := ProgressionRules.duration_label(duration)
		if ProgressionRules.wash_boosted(completed_orders):
			feedback = tr("Yük yıkamada · %s (öğrenme hızlandırması). Boş makine varsa sıradaki yükü seç.") % duration_text
		else:
			feedback = tr("Yük yıkamada · %s. Boş makine varsa sıradaki yükü seç.") % duration_text
	changed.emit()
	save_requested.emit()
	feedback_event.emit(true, "light")
	return true

func wash_group(group: String) -> bool:
	return select_wash_group(group)

func can_start_side_care(now: int = -1) -> bool:
	return phase == PHASE_WASH \
		and ProgressionRules.feature_unlocked("side_care", completed_orders) \
		and side_task_stain_index < 0 \
		and side_tasks_completed < side_care_limit() \
		and wash_queue.running_count(_resolve_time(now)) > 0

func side_care_limit() -> int:
	return EconomyRules.side_care_capacity(drying_slots, folding_slots)

func start_side_care(now: int = -1) -> bool:
	if not can_start_side_care(now):
		feedback = tr("Hızlı bakım işi yalnızca bir makine çalışırken ve bakım tezgâhı boşken alınabilir.")
		changed.emit()
		return false
	side_task_stain_index = (completed_orders + side_tasks_completed + 1) % STAIN_ATLAS.size()
	side_task_step = STAIN_PRODUCT_ONE
	side_task_action_count = 0
	feedback = tr("%s lekeli ek parça geldi. Makine çalışırken bakımını tamamla.") % tr(current_side_stain().name)
	changed.emit()
	feedback_event.emit(true, "light")
	return true

func current_side_stain() -> Dictionary:
	if side_task_stain_index < 0 or side_task_stain_index >= STAIN_ATLAS.size():
		return {}
	return STAIN_ATLAS[side_task_stain_index]

func side_product_options() -> Array[String]:
	var stain := current_side_stain()
	if stain.is_empty():
		return []
	var correct: String = stain.product_one if side_task_step == STAIN_PRODUCT_ONE else stain.product_two
	var result: Array[String] = [correct]
	for product_id in PRODUCTS:
		if product_id != correct:
			result.append(product_id)
		if result.size() == 3:
			break
	var correct_slot := (side_task_stain_index + side_task_step) % result.size()
	var swap := result[correct_slot]
	result[correct_slot] = result[0]
	result[0] = swap
	return result

func side_action_options() -> Array[String]:
	var stain := current_side_stain()
	if stain.is_empty():
		return []
	var correct: String = stain.action_one if side_task_step == STAIN_ACTION_ONE else stain.action_two
	var result: Array[String] = [correct]
	for action_id in STAIN_ACTIONS:
		if action_id != correct:
			result.append(action_id)
		if result.size() == 3:
			break
	var correct_slot := (side_task_stain_index + side_task_step) % result.size()
	var swap := result[correct_slot]
	result[correct_slot] = result[0]
	result[0] = swap
	return result

func apply_side_product(product_id: String, now: int = -1) -> bool:
	if phase != PHASE_WASH or current_side_stain().is_empty():
		return false
	if side_task_step != STAIN_PRODUCT_ONE and side_task_step != STAIN_PRODUCT_TWO:
		return false
	if not PRODUCTS.has(product_id) or stock[product_id] <= 0:
		feedback = tr("Bu üründen rafta doz kalmadı. Dolaptan paket alabilirsin.")
		changed.emit()
		return false
	_use_dose(product_id)
	var stain := current_side_stain()
	var expected: String = stain.product_one if side_task_step == STAIN_PRODUCT_ONE else stain.product_two
	if product_id != expected:
		feedback = tr("Yan işte yanlış ürün kullanıldı; ana sipariş kalitesi etkilenmedi ancak doz harcandı.")
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	side_task_step = STAIN_ACTION_ONE if side_task_step == STAIN_PRODUCT_ONE else STAIN_ACTION_TWO
	feedback = tr("%s doğru ürün. Şimdi uygun kumaş hareketini seç.") % tr(PRODUCTS[product_id].name)
	changed.emit()
	feedback_event.emit(true, "light")
	return true

func perform_side_action(action_id: String, now: int = -1) -> bool:
	if phase != PHASE_WASH or current_side_stain().is_empty():
		return false
	var stain := current_side_stain()
	if side_task_step == STAIN_ACTION_ONE:
		if action_id != stain.action_one:
			feedback = tr(stain.warning)
			changed.emit()
			feedback_event.emit(false, "error")
			return false
		side_task_step = STAIN_PRODUCT_TWO
		feedback = tr("İlk bakım tamam. İkinci ürünü seç.")
		changed.emit()
		feedback_event.emit(true, "light")
		return true
	if side_task_step != STAIN_ACTION_TWO:
		return false
	if action_id != stain.action_two:
		feedback = tr(stain.warning)
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	side_task_action_count += 1
	if side_task_action_count < int(stain.action_repeats):
		feedback = tr("Doğru hareket; %d kez daha uygula.") % (int(stain.action_repeats) - side_task_action_count)
		changed.emit()
		feedback_event.emit(true, "light")
		return true
	coins += EconomyRules.SIDE_CARE_REWARD
	side_tasks_completed += 1
	if not discovered_stains.has(stain.id):
		discovered_stains.append(stain.id)
	side_task_stain_index = -1
	side_task_step = STAIN_PRODUCT_ONE
	side_task_action_count = 0
	feedback = tr("Hızlı bakım tamamlandı: +%d altın. Ana sipariş kalitesi değişmedi.") % EconomyRules.SIDE_CARE_REWARD
	changed.emit()
	save_requested.emit()
	feedback_event.emit(true, "complete")
	return true

func cancel_side_care() -> bool:
	if side_task_stain_index < 0:
		return false
	side_task_stain_index = -1
	side_task_step = STAIN_PRODUCT_ONE
	side_task_action_count = 0
	feedback = tr("Hızlı bakım işi bırakıldı. Harcanmış dozlar geri gelmez; ana sipariş etkilenmez.")
	changed.emit()
	return true

func dry_current(method: String) -> bool:
	var garments := active_garments()
	if phase != PHASE_DRY or dry_index >= garments.size():
		return false
	var garment: Dictionary = garments[dry_index]
	if method != garment.dry_method:
		_penalize_quality(10)
		feedback = tr("%s için doğru kurutma: %s. Kalite %d.") % [tr(garment.name), tr("Düz ser") if garment.dry_method == "flat" else tr("İpe as"), order_quality]
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	dry_index += 1
	if dry_index == garments.size():
		phase = PHASE_FOLD
		feedback = tr("Kuruyan parçaları düzgünce katla.")
	else:
		feedback = tr("%s kurumaya hazır.") % tr(garments[dry_index].name)
	changed.emit()
	feedback_event.emit(true, "light")
	return true

func fold_current(direction: String) -> bool:
	var garments := active_garments()
	if phase != PHASE_FOLD or fold_index >= garments.size():
		return false
	var garment: Dictionary = garments[fold_index]
	var sequence: Array = garment.fold
	var expected: String = sequence[fold_step]
	if direction != expected:
		_penalize_quality(5)
		feedback = tr("Kat izi yanlış yönde. Sıradaki hareket: %s. Kalite %d.") % [_direction_name(expected), order_quality]
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	fold_step += 1
	if fold_step < sequence.size():
		feedback = tr("%s: %d / %d kat tamamlandı.") % [tr(garment.name), fold_step, sequence.size()]
		changed.emit()
		feedback_event.emit(true, "light")
		return true
	fold_index += 1
	fold_step = 0
	if fold_index == garments.size():
		phase = PHASE_DELIVERY
		last_payment = calculate_payment()
		last_delivery_accepted = order_quality >= EconomyRules.BAD_DELIVERY_THRESHOLD
		if last_delivery_accepted:
			coins += last_payment
			completed_orders += 1
			feedback = tr("Sipariş kabul edildi. Kalite %d, kazanç %d altın.") % [order_quality, last_payment]
		else:
			_lose_life(_resolve_time(-1))
			feedback = tr("Sipariş kalite kontrolünden geçmedi. 1 can gitti; sepeti yeniden hazırlayabilirsin.")
		save_requested.emit()
	else:
		feedback = tr("%s sırada.") % tr(garments[fold_index].name)
	changed.emit()
	feedback_event.emit(true, "celebrate" if phase == PHASE_DELIVERY else "complete")
	return true

func current_drying_garment() -> Dictionary:
	var garments := active_garments()
	if dry_index >= garments.size():
		return {}
	return garments[dry_index]

func current_folding_garment() -> Dictionary:
	var garments := active_garments()
	if fold_index >= garments.size():
		return {}
	return garments[fold_index]

func calculate_payment() -> int:
	return EconomyRules.payment_for_quality(order_quality)

func current_stain() -> Dictionary:
	return STAIN_ATLAS[completed_orders % STAIN_ATLAS.size()]

func buy_product(product_id: String) -> bool:
	if not PRODUCTS.has(product_id):
		return false
	var product: Dictionary = PRODUCTS[product_id]
	var package_doses: int = product.doses
	var max_doses := package_doses * 2
	if stock[product_id] + package_doses > max_doses:
		feedback = tr("%s rafı zaten dolu.") % tr(product.name)
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	if coins < product.price:
		feedback = tr("%s için yeterli altının yok.") % tr(product.name)
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	coins -= product.price
	stock[product_id] += package_doses
	feedback = tr("%s alındı: +%d doz.") % [tr(product.name), package_doses]
	changed.emit()
	save_requested.emit()
	feedback_event.emit(true, "complete")
	return true

# Fallback when no rewarded-ad provider is available; it shares the daily
# product-help limit with rewarded ads so the store nudge stays consistent.
func claim_emergency_dose(product_id: String, now: int = -1) -> bool:
	var current_time := _resolve_time(now)
	if not PRODUCTS.has(product_id) or stock[product_id] > 0 or product_ads_left(current_time) <= 0:
		return false
	var product: Dictionary = PRODUCTS[product_id]
	if coins >= int(product.price):
		feedback = tr("Altının varken acil doz yerine paketi dolaptan alabilirsin.")
		changed.emit()
		return false
	stock[product_id] = 1
	_use_product_ad(current_time)
	feedback = tr("%s için komşu çamaşırhaneden 1 doz geldi.") % tr(product.name)
	changed.emit()
	save_requested.emit()
	return true

func product_ads_left(now: int = -1) -> int:
	if EconomyRules.local_day(_resolve_time(now)) != product_ad_day:
		return EconomyRules.PRODUCT_AD_DAILY_LIMIT
	return maxi(0, EconomyRules.PRODUCT_AD_DAILY_LIMIT - product_ads_used)

func _use_product_ad(now: int) -> void:
	var day := EconomyRules.local_day(now)
	if day != product_ad_day:
		product_ad_day = day
		product_ads_used = 0
	product_ads_used += 1

# Once the daily ad help is used up the store is revealed early for this player.
func reveal_store() -> void:
	if store_revealed:
		return
	store_revealed = true
	save_requested.emit()

func refresh_time(now: int = -1) -> bool:
	var current_time := _resolve_time(now)
	var did_change := _refresh_lives(current_time)
	if wash_queue.refresh(current_time):
		did_change = true
	var expected_loads := active_wash_order().size()
	if phase == PHASE_WASH and side_task_stain_index < 0 and wash_index == expected_loads and wash_queue.order_is_ready(completed_orders, expected_loads, current_time):
		wash_queue.clear_order(completed_orders)
		phase = PHASE_DRY
		feedback = tr("Tüm yükler temiz. Parçaları uygun yöntemle kurut.")
		did_change = true
		feedback_event.emit(true, "complete")
	if did_change:
		changed.emit()
		save_requested.emit()
	return did_change

func seconds_until_next_life(now: int = -1) -> int:
	if hearts >= EconomyRules.MAX_LIVES or next_life_at <= 0:
		return 0
	return maxi(0, next_life_at - _resolve_time(now))

func upgrade_station(station_id: String) -> bool:
	var current_slots := station_slots(station_id)
	var cost := EconomyRules.upgrade_cost(station_id, current_slots)
	if cost < 0:
		feedback = tr("Bu istasyon en yüksek kapasitede.")
		changed.emit()
		return false
	if coins < cost:
		feedback = tr("%s yükseltmesi için %d altın daha gerekli.") % [_station_name(station_id), cost - coins]
		changed.emit()
		return false
	coins -= cost
	match station_id:
		"machine":
			machine_slots += 1
			wash_queue.configure(machine_slots)
		"drying":
			drying_slots += 1
		"folding":
			folding_slots += 1
	feedback = tr("%s kapasitesi %d oldu.") % [_station_name(station_id), station_slots(station_id)]
	changed.emit()
	save_requested.emit()
	feedback_event.emit(true, "complete")
	return true

func station_slots(station_id: String) -> int:
	return {
		"machine": machine_slots,
		"drying": drying_slots,
		"folding": folding_slots,
	}.get(station_id, 0)

func grant_verified_purchase(product_id: String, transaction_id: String) -> bool:
	if transaction_id.is_empty() or processed_transactions.has(transaction_id):
		return false
	if not EconomyRules.STORE_PRODUCTS.has(product_id):
		return false
	var product: Dictionary = EconomyRules.STORE_PRODUCTS[product_id]
	match product.kind:
		"coins":
			coins += int(product.amount)
		"lives":
			hearts = EconomyRules.MAX_LIVES
			next_life_at = 0
		"bundle":
			coins += int(product.coins)
			hearts = int(product.lives)
			next_life_at = 0
		"product_shelf":
			var shelf_product := str(product.product_id)
			if not PRODUCTS.has(shelf_product):
				return false
			stock[shelf_product] = shelf_capacity(shelf_product)
		_:
			return false
	processed_transactions.append(transaction_id)
	if product.kind == "product_shelf":
		feedback = tr("%s rafı doldu: %d doz.") % [tr(PRODUCTS[product.product_id].name), stock[product.product_id]]
	else:
		feedback = tr("Satın alma tamamlandı ve hesabına eklendi.")
	changed.emit()
	save_requested.emit()
	return true

func shelf_capacity(product_id: String) -> int:
	return int(PRODUCTS[product_id].doses) * 2

# Real-money items that would have no effect are not sold.
func store_purchasable(store_id: String) -> bool:
	if not EconomyRules.STORE_PRODUCTS.has(store_id):
		return false
	var product: Dictionary = EconomyRules.STORE_PRODUCTS[store_id]
	match product.kind:
		"lives":
			return hearts < EconomyRules.MAX_LIVES
		"product_shelf":
			var product_id := str(product.product_id)
			return PRODUCTS.has(product_id) and stock[product_id] < shelf_capacity(product_id)
	return true

func grant_rewarded_ad(placement_id: String, now: int) -> bool:
	if not can_claim_rewarded_ad(placement_id, now):
		return false
	if placement_id == "life_refill":
		hearts += 1
		if hearts >= EconomyRules.MAX_LIVES:
			next_life_at = 0
		support_reward_claimed = true
		last_rewarded_ad_at = now
		feedback = tr("Reklam ödülü: +1 can. Can desteği bu siparişte bir kez kullanılabilir.")
	elif placement_id.begins_with("product_refill:"):
		var product_id := placement_id.trim_prefix("product_refill:")
		stock[product_id] = mini(shelf_capacity(product_id), int(stock[product_id]) + 1)
		_use_product_ad(now)
		feedback = tr("Reklam ödülü: +1 doz %s.") % tr(PRODUCTS[product_id].name)
	else:
		return false
	changed.emit()
	save_requested.emit()
	return true

func can_claim_rewarded_ad(placement_id: String, now: int = -1) -> bool:
	var current_time := _resolve_time(now)
	if placement_id == "life_refill":
		if support_reward_claimed or current_time - last_rewarded_ad_at < EconomyRules.REWARDED_AD_COOLDOWN_SECONDS:
			return false
		return hearts < EconomyRules.MAX_LIVES
	if placement_id.begins_with("product_refill:"):
		var product_id := placement_id.trim_prefix("product_refill:")
		return PRODUCTS.has(product_id) and stock[product_id] <= 0 and product_ads_left(current_time) > 0
	return false

func current_garment() -> Dictionary:
	var garments := active_garments()
	if garment_index >= garments.size():
		return {}
	return garments[garment_index]

func reset(now: int = -1) -> bool:
	refresh_time(now)
	if hearts <= 0:
		feedback = tr("Yeni sipariş için bir can yenilenmesini bekle veya isteğe bağlı ödül kullan.")
		changed.emit()
		return false
	var starts_new_customer_order := last_delivery_accepted
	phase = PHASE_FORMULA
	order_quality = 100
	order_mistakes = 0
	last_payment = 0
	last_delivery_accepted = true
	if starts_new_customer_order:
		support_reward_claimed = false
		order_complexity_tier = mini(2, ProgressionRules.stage_for(completed_orders))
	stain_progress = 0
	stain_step = STAIN_PRODUCT_ONE
	stain_action_count = 0
	selected_product = ""
	garment_index = 0
	sorted = {"white": [], "colored": [], "dark": []}
	wash_index = 0
	selected_wash_group = ""
	side_task_stain_index = -1
	side_task_step = STAIN_PRODUCT_ONE
	side_task_action_count = 0
	side_tasks_completed = 0
	dry_index = 0
	fold_index = 0
	fold_step = 0
	feedback = tr("%s lekesini incele ve ilk bakım ürününü seç.") % tr(current_stain().name)
	changed.emit()
	save_requested.emit()
	return true

func _penalize_quality(amount: int) -> void:
	order_quality = maxi(0, order_quality - maxi(0, amount))
	order_mistakes += 1

func _use_dose(product_id: String) -> void:
	if not dev_infinite_stock:
		stock[product_id] -= 1

func _lose_life(now: int) -> void:
	if hearts <= 0 or dev_infinite_lives:
		return
	hearts -= 1
	if hearts < EconomyRules.MAX_LIVES and next_life_at <= 0:
		next_life_at = now + EconomyRules.LIFE_REGEN_SECONDS

func _refresh_lives(now: int) -> bool:
	if hearts >= EconomyRules.MAX_LIVES:
		next_life_at = 0
		return false
	if next_life_at <= 0:
		next_life_at = now + EconomyRules.LIFE_REGEN_SECONDS
		return true
	var did_change := false
	while hearts < EconomyRules.MAX_LIVES and now >= next_life_at:
		hearts += 1
		did_change = true
		if hearts < EconomyRules.MAX_LIVES:
			next_life_at += EconomyRules.LIFE_REGEN_SECONDS
		else:
			next_life_at = 0
	return did_change

func _resolve_time(now: int) -> int:
	return now if now >= 0 else int(Time.get_unix_time_from_system())

func _station_name(station_id: String) -> String:
	return tr({
		"machine": "Çamaşır makinesi",
		"drying": "Askı alanı",
		"folding": "Katlama rafı",
	}.get(station_id, station_id))

func _group_name(group: String) -> String:
	return tr({"white": "Beyazlar", "colored": "Renkliler", "dark": "Koyular"}.get(group, group))

func _direction_name(direction: String) -> String:
	return tr({"left": "sola", "right": "sağa", "up": "yukarı", "down": "aşağı"}.get(direction, direction))
