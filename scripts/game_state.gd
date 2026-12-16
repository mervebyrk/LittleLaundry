class_name LaundryGameState
extends RefCounted

const RewardRules = preload("res://scripts/reward_rules.gd")
const OrderGoalRules = preload("res://scripts/order_goal_rules.gd")
const PaidCare = preload("res://scripts/paid_care_rules.gd")
const PracticeLesson = preload("res://scripts/notebook_practice.gd")
const EconomyRules = preload("res://scripts/economy_rules.gd")
const WashQueue = preload("res://scripts/wash_queue.gd")
const ProgressionRules = preload("res://scripts/progression_rules.gd")
const StainCatalog = preload("res://scripts/stain_catalog.gd")
const SmallJob = preload("res://scripts/customer_small_job.gd")
const CustomerOffers = preload("res://scripts/customer_job_offers.gd")
const SockCatalog = preload("res://scripts/recovery_sock.gd")
const ChapterProgression = preload("res://scripts/chapter_progression.gd")
const OrderGenerator = preload("res://scripts/order_generator.gd")

const RegularCustomer = preload("res://scripts/regular_customer_story.gd")

const MASTERY_RECIPE := "coffee:dried"
const MASTERY_DELIVERIES := 3

signal changed
signal save_requested
signal feedback_event(success: bool, intensity: String)
signal life_lost

const PHASE_FEEL := "feel"
const PHASE_FORMULA := "formula"
const PHASE_PREPARE := "prepare"
const PHASE_SORT := "sort"
const PHASE_WASH := "wash"
const PHASE_DRY := "dry"
const PHASE_FOLD := "fold"
const PHASE_DELIVERY := "delivery"

const WASH_ORDER: Array[String] = ["white", "colored", "dark"]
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
const STAIN_ATLAS: Array[Dictionary] = StainCatalog.STAINS

# Hisset allows this many of the four fabric tests per stained piece.
const FABRIC_TEST_LIMIT := 2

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

const GARMENTS: Array[Dictionary] = StainCatalog.GARMENTS

var phase := PHASE_FEEL
var hearts := EconomyRules.MAX_LIVES
var coins := 12
var order_quality := 100
var order_mistakes := 0
var last_payment := 0
var last_delivery_accepted := true
var next_life_at := 0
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
var side_task_variant_id := ""
var side_task_step := STAIN_PRODUCT_ONE
var side_task_action_count := 0
var side_tasks_completed := 0
var stain_progress := 0
var stain_step := STAIN_PRODUCT_ONE
# Hisset tests already done on the stained piece on the table.
var fabric_tests: Array[String] = []
# Fabrics the player has named correctly (or read on a label). A stained piece
# of a known fabric skips Hisset; a new fabric always brings it.
var known_fabrics: Array[String] = []
# Lives lost in this order; capped by MAX_LIVES_LOST_PER_ORDER.
var order_lives_lost := 0
# Historical rule keys are kept for saved acknowledgements. Product notices
# are informational: harmless wrong products only spend a dose and quality.
# The existing announced drying-life rule is unchanged by the product fix.
const TOLD_LIFE_RULES: Array[String] = ["product", "drying"]
var announced_rules := {}
# Wash mistakes already charged in this order ("order:white", "program:colored").
# The wrong choice does not start the load, so tapping it again must not charge twice.
var charged_wash_mistakes: Array[String] = []
var stain_action_count := 0
var selected_product := ""
var stock := {
	# Fresh games only receive the two products used by the fixed first basket.
	# Keep every v9 key: SaveData overlays a valid saved value onto this schema.
	"lemon": 0,
	"salt": 0,
	"vinegar": 0,
	"baking_soda": 0,
	"talc": 0,
	"liquid_soap": 6,
	"alcohol": 0,
	"gall_soap": 0,
	"glycerin": 4,
	"oxygen_bleach": 0,
}
var discovered_stains: Array[String] = []
var completed_orders := 0
var chapters = ChapterProgression.new()
var save_warning := ""
var save_blocked := false
var save_replace_requested := false
var migration_info: Dictionary = {}
var legacy_free_play := false
var save_extensions: Dictionary = {}
var permanent_unlocks := {"products": [], "garments": [], "recipes": [], "features": []}
# Independent of the random seed; persisted so resume/replay keeps the same identity.
var order_job_id := ""
var delivered_order_ids: Array[String] = []
var order_objective_id := ""
var order_chapter_id := ""
var order_care := {"programs": {}, "drying": {}, "cleaned": []}
var last_chapter_change: Dictionary = {}
# The current customer order: garment type ids in basket order, and the stained
# pieces as {id, variant, piece}. Each piece keeps its own care percent.
var order_seed := 0
var order_garments: Array[String] = []
var order_stains: Array[Dictionary] = []
var stain_index := 0
var piece_quality: Array[int] = []
var order_assist := false
# "stain:variant" keys the player has met (these pages open in the stain book).
var seen_stains: Array[String] = []
# "stain:variant" keys the player has cleaned at least once. Until then the
# variant counts as new: its recipe is shown on screen and played once.
var cleaned_variants: Array[String] = []
var stain_clean_counts := {}
var recent_order_percents: Array[int] = []
var order_customer := ""
# Garment types whose care card is open (a piece of that type was delivered spotless).
var care_cards: Array[String] = []
var new_care_cards: Array[String] = []
var equipment: Array[String] = []
var lamp_used := false
var garment_index := 0
var sorted := {"white": [], "colored": [], "dark": []}
var wash_index := 0
var selected_wash_group := ""
var dry_index := 0
var fold_index := 0
var fold_step := 0
var feedback := ""

func _init() -> void:
	_start_order(randi())
	feedback = tr("Önce kumaşı hisset: kıyafette bir test yap.")

func toggle_product(product_id: String) -> void:
	if phase != PHASE_FORMULA or not PRODUCTS.has(product_id):
		return
	if stain_step != STAIN_PRODUCT_ONE and stain_step != STAIN_PRODUCT_TWO:
		return
	selected_product = "" if selected_product == product_id else product_id
	feedback = tr("Seçtin: %s") % (tr(PRODUCTS[selected_product].name) if not selected_product.is_empty() else "—")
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

	_record_order_dose(selected_product)
	_use_dose(selected_product)
	var stain := current_stain()
	var expected: String = stain.product_one if stain_step == STAIN_PRODUCT_ONE else stain.product_two
	if selected_product != expected and StainCatalog.damages_fabric(selected_product, stain.fabric):
		_penalize_piece(stained_piece(), EconomyRules.PENALTY_FABRIC_DAMAGE)
		var lost := _lose_life(_resolve_time(-1))
		feedback = tr("Eyvah, renk soldu! %s, %s için fazla sert. İpekte ve yünde alkol ya da limon kullanma.") % [tr(PRODUCTS[selected_product].name), tr(stain.garment)] + _life_note(lost)
		selected_product = ""
		changed.emit()
		save_requested.emit()
		feedback_event.emit(false, "error")
		return false
	if selected_product != expected:
		_penalize_piece(stained_piece(), EconomyRules.PENALTY_WRONG_PRODUCT)
		announce_rule("product")
		feedback = tr("%s işe yaramadı, bir doz gitti. Başka bir ürün dene.") % tr(PRODUCTS[selected_product].name)
		selected_product = ""
		changed.emit()
		feedback_event.emit(false, "error")
		return false

	if stain_step == STAIN_PRODUCT_ONE:
		stain_step = STAIN_ACTION_ONE
		stain_progress = 25
		feedback = tr("Güzel, %s lekede. Şimdi doğru hareketi seç.") % tr(PRODUCTS[expected].name)
	else:
		stain_step = STAIN_ACTION_TWO
		stain_progress = 70
		feedback = tr("%s lekede. Son bir hareket kaldı!") % tr(PRODUCTS[expected].name)
	selected_product = ""
	changed.emit()
	feedback_event.emit(true, "apply")
	return true

func perform_stain_action(action_id: String) -> bool:
	if phase != PHASE_FORMULA:
		return false
	var stain := current_stain()
	if stain_step == STAIN_ACTION_ONE:
		if action_id != stain.action_one:
			_penalize_wrong_move(action_id, stain)
			stain_progress = maxi(0, stain_progress - 10)
			changed.emit()
			feedback_event.emit(false, "error")
			return false
		stain_step = STAIN_PRODUCT_TWO
		stain_progress = 45
		feedback = tr("Harika! Sıradaki ürünü seç.")
		changed.emit()
		feedback_event.emit(true, "light")
		return true
	if stain_step == STAIN_ACTION_TWO:
		if action_id != stain.action_two:
			_penalize_wrong_move(action_id, stain)
			stain_progress = maxi(50, stain_progress - 10)
			changed.emit()
			feedback_event.emit(false, "error")
			return false
		stain_action_count += 1
		var repeats: int = stain.action_repeats
		stain_progress = mini(100, 70 + roundi(30.0 * stain_action_count / repeats))
		if stain_action_count >= repeats:
			stain_step = STAIN_COMPLETE
			if not order_care.cleaned.has(stain_index):
				order_care.cleaned.append(stain_index)
			feedback = tr("%s lekesi tamamen çıktı!") % tr(stain.name)
			_record_clean(stain.id, stain.variant)
			save_requested.emit()
		else:
			feedback = tr("Güzel, leke açılıyor! %d kez daha.") % (repeats - stain_action_count)
		changed.emit()
		feedback_event.emit(true, "complete" if stain_step == STAIN_COMPLETE else "light")
		return true
	return false

func continue_from_formula() -> bool:
	if phase != PHASE_FORMULA or stain_step != STAIN_COMPLETE:
		return false
	phase = PHASE_PREPARE
	feedback = tr("Şimdi %s parçasını yıkamaya hazırla.") % tr(current_stain().garment)
	changed.emit()
	return true

# Preparing the last stained piece moves on to sorting; otherwise the next
# stained piece of the same order comes to the care table.
func flip_garment() -> bool:
	if phase != PHASE_PREPARE:
		return false
	if stain_index + 1 < order_stains.size():
		stain_index += 1
		_begin_stain()
		var stain := current_stain()
		if _enter_stain():
			feedback = tr("Sıradaki lekeli parça: %s · %s") % [tr(stain.garment_kind), tr(stain.name)]
		else:
			feedback = tr("Sıradaki lekeli parça: %s · %s. Bu kumaşı tanıyorsun: %s.") % [tr(stain.garment_kind), tr(stain.name), tr(StainCatalog.FABRICS[stain.fabric].name)]
	else:
		phase = PHASE_SORT
		feedback = tr("%s hangi sepete ait?") % tr(active_garments()[0].name)
	changed.emit()
	return true

# Hisset comes only with a fabric the player has not named yet. They may do
# FABRIC_TEST_LIMIT of the four tests (their choice), then name the fabric. A
# wrong name costs the piece a little and a life; the real fabric is then told
# and the stain is treated for it, but the fabric stays new for next time.
func perform_fabric_test(test_id: String) -> bool:
	if phase != PHASE_FEEL or not StainCatalog.FABRIC_TEST_NAMES.has(test_id) or fabric_tests.has(test_id):
		return false
	if fabric_tests.size() >= FABRIC_TEST_LIMIT:
		feedback = tr("Testler bitti. Bulduklarına göre kumaşı seç.")
		changed.emit()
		return false
	fabric_tests.append(test_id)
	feedback = tr("%s: %s") % [tr(StainCatalog.FABRIC_TEST_NAMES[test_id]), tr(fabric_trait(test_id))]
	changed.emit()
	feedback_event.emit(true, "light")
	return true

func fabric_tests_left() -> int:
	return maxi(0, FABRIC_TEST_LIMIT - fabric_tests.size())

# How the real fabric answers a test ("ince", "boncuklanır", ...).
func fabric_trait(test_id: String) -> String:
	return str(StainCatalog.FABRICS[current_stain().fabric].traits.get(test_id, ""))

# Returns whether the named fabric was right. Either way the piece moves on to
# the stain formula, treated for its real fabric.
func identify_fabric(fabric_id: String) -> bool:
	if phase != PHASE_FEEL or not StainCatalog.FABRICS.has(fabric_id):
		return false
	if fabric_tests.is_empty():
		feedback = tr("Önce kıyafette bir test yap: sık, su damlat, avuçla ya da ışığa tut.")
		changed.emit()
		return false
	var real: String = current_stain().fabric
	_note_fabric(fabric_id)
	if fabric_id != real:
		_penalize_piece(stained_piece(), EconomyRules.PENALTY_WRONG_FABRIC)
		feedback = tr("Olmadı: bu %s değil, %s.") % [tr(StainCatalog.FABRICS[fabric_id].name), tr(StainCatalog.FABRICS[real].name)] + _life_note(_lose_life(_resolve_time(-1)))
		changed.emit()
		save_requested.emit()
		feedback_event.emit(false, "error")
		return false
	_learn_fabric(real)
	feedback = tr("Bildin, bu %s! Artık bu kumaşı tanıyorsun.") % tr(StainCatalog.FABRICS[real].name)
	changed.emit()
	feedback_event.emit(true, "light")
	return true

func _note_fabric(fabric_id: String) -> void:
	if not order_stains.is_empty():
		order_stains[stain_index]["guess"] = fabric_id
	phase = PHASE_FORMULA

func _learn_fabric(fabric_id: String) -> void:
	if not known_fabrics.has(fabric_id):
		known_fabrics.append(fabric_id)

# Puts the stained piece on the table into Hisset, or straight into the stain
# formula when its fabric is already known. Returns whether Hisset comes.
func _enter_stain() -> bool:
	var fabric: String = current_stain().fabric
	if known_fabrics.has(fabric):
		_note_fabric(fabric)
		return false
	phase = PHASE_FEEL
	return true

func fabric_options() -> Array[String]:
	var result: Array[String] = []
	result.assign(OrderGenerator.shuffled(StainCatalog.FABRIC_ORDER, _rng(600 + stain_index)))
	return result

func can_use_lamp() -> bool:
	return phase == PHASE_FEEL and has_equipment("magnifier_lamp") and not lamp_used

# The magnifier lamp reads the care label: the fabric is named without a guess.
func use_lamp() -> bool:
	if not can_use_lamp():
		return false
	lamp_used = true
	_note_fabric(current_stain().fabric)
	_learn_fabric(current_stain().fabric)
	feedback = tr("Etikette yazıyor: %s. Şimdi lekeye bak.") % tr(StainCatalog.FABRICS[current_stain().fabric].name)
	changed.emit()
	return true

func has_equipment(equipment_id: String) -> bool:
	return equipment.has(equipment_id)

func buy_equipment(equipment_id: String) -> bool:
	if not EconomyRules.EQUIPMENT.has(equipment_id) or has_equipment(equipment_id):
		return false
	var price := int(EconomyRules.EQUIPMENT[equipment_id].price)
	if coins < price:
		feedback = tr("Bu ekipman için %d altın daha gerekli.") % (price - coins)
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	coins -= price
	equipment.append(equipment_id)
	feedback = tr("Yeni ekipman çamaşır odasına yerleşti.")
	changed.emit()
	save_requested.emit()
	feedback_event.emit(true, "complete")
	return true

func workshop_decor() -> Dictionary:
	var raw: Variant = save_extensions.get("workshop_decor_v1", {})
	var state: Dictionary = raw.duplicate(true) if raw is Dictionary else {}
	var owned: Array[String] = []
	var raw_owned: Variant = state.get("owned", [])
	if raw_owned is Array:
		for id in raw_owned:
			if id is String and not id.is_empty() and not owned.has(id):
				owned.append(id)
	var placed: Variant = state.get("placed", "")
	state["owned"] = owned
	state["placed"] = placed if placed is String and owned.has(placed) else ""
	return state

func buy_workshop_decor(id: String) -> bool:
	if save_blocked or not EconomyRules.WORKSHOP_DECOR.has(id):
		return false
	var state := workshop_decor()
	var price := int(EconomyRules.WORKSHOP_DECOR[id].price)
	if coins < price or state.owned.has(id):
		return false
	coins -= price
	state.owned.append(id)
	save_extensions["workshop_decor_v1"] = state
	changed.emit()
	save_requested.emit()
	return true

func place_workshop_decor(id: String) -> bool:
	var state := workshop_decor()
	if save_blocked or id == state.placed:
		return false
	if not id.is_empty() and (not EconomyRules.WORKSHOP_DECOR.has(id) or not state.owned.has(id)):
		return false
	state["placed"] = id
	save_extensions["workshop_decor_v1"] = state
	changed.emit()
	save_requested.emit()
	return true

func active_garments() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for index in range(order_garments.size()):
		var garment: Dictionary = StainCatalog.garment(order_garments[index]).duplicate()
		garment["piece"] = index
		garment["stained"] = _piece_is_stained(index)
		result.append(garment)
	return result

# Replaces the order with the given basket (tests, dev tools, old saves).
func set_order(garment_ids: Array, stains: Array) -> void:
	order_job_id = Crypto.new().generate_random_bytes(16).hex_encode()
	save_extensions.erase(OrderGoalRules.SAVE_KEY)
	save_extensions["order_economy_v1"] = {"version":1,"job_id":order_job_id,"known":true,"cost":0.0,"consumed":{},"receipt":{}}
	order_care = {"programs": {}, "drying": {}, "cleaned": []}
	last_chapter_change = {}
	order_objective_id = ""
	order_chapter_id = ""
	order_garments.assign(garment_ids)
	order_stains.clear()
	for entry in stains:
		order_stains.append({"id": str(entry.id), "variant": str(entry.variant), "piece": int(entry.piece), "guess": str(entry.get("guess", ""))})
	piece_quality.clear()
	for _piece in order_garments:
		piece_quality.append(100)
	order_quality = 100
	save_extensions["reward_quote_v1"] = RewardRules.quote(order_job_id,"main",_order_stained_flags())
	stain_index = 0
	charged_wash_mistakes.clear()
	_begin_stain()

func stained_piece() -> int:
	if order_stains.is_empty():
		return 0
	return int(order_stains[clampi(stain_index, 0, order_stains.size() - 1)].piece)

func order_percent() -> int:
	return EconomyRules.average_percent(piece_quality)

# A load needs the delicate program as soon as one delicate piece is in it.
func load_program(group: String) -> String:
	for garment in active_garments():
		if garment.group == group and garment.delicate:
			return "delicate"
	return "normal"

func delicate_names_in(group: String) -> Array[String]:
	var names: Array[String] = []
	for garment in active_garments():
		if garment.group == group and garment.delicate and not names.has(garment.name):
			names.append(garment.name)
	return names

func receipt() -> Array[Dictionary]:
	var accepted := order_reward_quote()
	var final := order_reward_result() if phase == PHASE_DELIVERY else {}
	var rows: Array[Dictionary] = []
	for garment in active_garments():
		var price: int = accepted.prices[garment.piece]
		var percent: int = piece_quality[garment.piece] if garment.piece < piece_quality.size() else 100
		if not final.is_empty(): percent = int(final.percents[garment.piece])
		var amount: int = int(final.payments[garment.piece]) if not final.is_empty() else EconomyRules.piece_payment(price,percent)
		var stain_name := ""
		var wrong_guess := ""
		for entry in order_stains:
			if int(entry.piece) == garment.piece:
				stain_name = StainCatalog.stain(entry.id).name
				var guess := str(entry.get("guess", ""))
				if StainCatalog.FABRICS.has(guess) and guess != garment.fabric:
					wrong_guess = StainCatalog.FABRICS[guess].name
		rows.append({"name": garment.name, "stained": garment.stained, "stain": stain_name, "fabric": StainCatalog.FABRICS[garment.fabric].name, "wrong_guess": wrong_guess, "percent": percent, "price": price, "payment": amount})
	return rows

func full_price() -> int:
	var total := 0
	for row in receipt():
		total += int(row.price)
	return total

func seen_stain_ids() -> Array[String]:
	var ids: Array[String] = []
	for key in seen_stains:
		var stain_id := key.get_slice(":", 0)
		if not ids.has(stain_id):
			ids.append(stain_id)
	return ids

# Seeded, plausible wrong answers: related products and moves from other
# formulas, so choices cannot be memorized by position or by elimination.
func formula_product_options() -> Array[String]:
	var count := ProgressionRules.product_choice_count(completed_orders)
	if not order_chapter_id.is_empty():
		count = [3, 5, 8, 8, 10, 10][chapters.current_index()]
	if order_assist:
		count = maxi(3, count - 3)
	var traps := ProgressionRules.fabric_traps(completed_orders) if order_chapter_id.is_empty() else chapters.current_index() >= 4
	var options := product_options_for(current_stain(), stain_step, count, traps, 100 + stain_index * 10 + stain_step)
	if not order_chapter_id.is_empty():
		var allowed: Array[String] = chapters.eligible_content().products
		var filtered: Array[String] = []
		for product in options:
			if allowed.has(product):
				filtered.append(product)
		return filtered
	return options

func formula_action_options() -> Array[String]:
	var count := 3 if order_assist else ProgressionRules.action_choice_count(completed_orders)
	var hot_trap := ProgressionRules.hot_water_trap(completed_orders)
	if not order_chapter_id.is_empty():
		count = 4 if chapters.current_index() >= 4 and not order_assist else 3
		hot_trap = chapters.current_index() >= 5
	return action_options_for(current_stain(), stain_step, count, hot_trap, 200 + stain_index * 10 + stain_step)

func product_options_for(stain: Dictionary, step: int, count: int, fabric_traps: bool, salt: int) -> Array[String]:
	var needed: String = stain.product_one if step == STAIN_PRODUCT_ONE else stain.product_two
	var rng := _rng(salt)
	var plausible: Array = []
	if fabric_traps and stain.fabric in StainCatalog.SENSITIVE_FABRICS:
		plausible.append_array(StainCatalog.HARSH_PRODUCTS)
	plausible.append_array(OrderGenerator.shuffled(StainCatalog.related_products(needed), rng))
	plausible.append_array(OrderGenerator.shuffled(StainCatalog.formula_products(), rng))
	plausible.append_array(OrderGenerator.shuffled(PRODUCTS.keys(), rng))
	return _choices(needed, plausible, count, rng)

func action_options_for(stain: Dictionary, step: int, count: int, hot_water_trap: bool, salt: int) -> Array[String]:
	var expected: String = stain.action_one if step == STAIN_ACTION_ONE else stain.action_two
	var rng := _rng(salt)
	var plausible: Array = []
	if hot_water_trap:
		plausible.append("hot_water")
	plausible.append_array(OrderGenerator.shuffled(StainCatalog.formula_actions(), rng))
	return _choices(expected, plausible, count, rng)

func _choices(correct: String, candidates: Array, count: int, rng: RandomNumberGenerator) -> Array[String]:
	var picked: Array = [correct]
	for candidate in candidates:
		if picked.size() >= count:
			break
		if not picked.has(candidate):
			picked.append(candidate)
	var result: Array[String] = []
	result.assign(OrderGenerator.shuffled(picked, rng))
	return result

func _rng(salt: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%d" % [order_seed, salt])
	return rng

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
		_penalize_piece(garment_index, EconomyRules.PENALTY_WRONG_BASKET)
		feedback = tr("%s bu sepete gitmez. Parça artık %%%d.") % [tr(garment.name), piece_quality[garment_index]]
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
		if _charge_wash_mistake("order:" + expected):
			_penalize_group(expected, EconomyRules.PENALTY_WASH_ORDER)
			feedback = tr("Önce açık renkler, yoksa boya akar! Sipariş artık %%%d.") % order_percent()
		else:
			feedback = tr("Önce %s yükü yıkanmalı.") % _group_name(expected)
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
	var expected := load_program(selected_wash_group)
	if program != expected:
		var program_name: String = tr("Hassas") if expected == "delicate" else tr("Normal")
		if _charge_wash_mistake("program:" + selected_wash_group):
			_penalize_group(selected_wash_group, EconomyRules.PENALTY_WRONG_PROGRAM)
			feedback = tr("Bu yük %s program istiyordu. Sipariş artık %%%d.") % [program_name, order_percent()]
			# The normal program wears silk and wool out; the reverse only costs percent.
			if expected == "delicate":
				feedback += " " + tr("Hassas parçalar yıprandı.") + _life_note(_lose_life(current_time))
		else:
			feedback = tr("Bu yük %s program istiyor.") % program_name
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	var duration := dev_wash_seconds if dev_wash_seconds > 0 else ProgressionRules.wash_duration_seconds(completed_orders)
	var job := wash_queue.start_job(completed_orders, selected_wash_group, program, current_time, duration)
	if job.is_empty():
		feedback = tr("Boş makine yok. Çalışan yükün süresini odadan takip edebilirsin.")
		changed.emit()
		return false
	order_care.programs[selected_wash_group] = program
	wash_index += 1
	selected_wash_group = ""
	if wash_index == active_wash_order().size():
		feedback = tr("Tüm yükler sırada. Son makine bitince kurutmaya geçilecek.")
	else:
		var duration_text := ProgressionRules.duration_label(duration)
		if ProgressionRules.wash_boosted(completed_orders):
			feedback = tr("Yük yıkanıyor · %s (ilk siparişlere özel hızlı). Boş makine varsa sıradaki yükü seç.") % duration_text
		else:
			feedback = tr("Yük yıkanıyor · %s. Boş makine varsa sıradaki yükü seç.") % duration_text
	changed.emit()
	save_requested.emit()
	feedback_event.emit(true, "light")
	return true

func wash_group(group: String) -> bool:
	return select_wash_group(group)

# Versioned paid variant work; independent of the legacy default-stain fields.
func _paid_state() -> Dictionary:
	return PaidCare.decode(save_extensions.get("paid_care_v1",{}))
func paid_care_count(order_id: String) -> int:
	var state := _paid_state()
	return int(state.completed.get(order_id,0)) if not state.is_empty() else 0
func paid_care_job() -> Dictionary:
	var state := _paid_state()
	return state.job.duplicate(true) if not state.is_empty() else {}
func paid_care_running(now: int = -1) -> bool:
	if save_blocked or phase != PHASE_WASH: return false
	for job in wash_queue.jobs_for_order(completed_orders):
		if job.status == "running" and int(job.finishes_at) > _resolve_time(now): return true
	return false
func _save_paid(state: Dictionary) -> void:
	save_extensions["paid_care_v1"] = state
	changed.emit()
	save_requested.emit()
func ensure_paid_care_offer(now: int = -1) -> bool:
	if not paid_care_running(now) or not ProgressionRules.feature_unlocked("side_care",completed_orders): return false
	var state := _paid_state()
	if state.is_empty() and save_extensions.has("paid_care_v1"): return false
	if state.is_empty(): state = PaidCare.initial()
	if not state.job.is_empty(): return true
	if state.sequence >= 2147483647: return false
	if paid_care_count(order_job_id)+side_tasks_completed >= side_care_limit(): return false
	var candidates: Array[String] = []
	for key in chapters.eligible_content().recipes:
		if key in cleaned_variants: candidates.append(key)
	if candidates.is_empty(): return false
	candidates.sort()
	state.sequence += 1
	var key: String = candidates[_rng(910+state.sequence).randi_range(0,candidates.size()-1)]
	var quote := PaidCare.quote(key)
	state.job = {"id":Crypto.new().generate_random_bytes(16).hex_encode(),"order_id":order_job_id,"customer":order_customer,
		"recipe":key,"status":"offered","cursor":0,"gross":quote.gross,"balance_version":1,"consumed":{}}
	_save_paid(state)
	return true
# Entering the care activity is the user's start action; no second acceptance UI.
func begin_paid_care(now: int = -1) -> bool:
	var state := _paid_state()
	if not state.is_empty() and state.job.get("status") == "offered" and state.job.get("order_id") != order_job_id and paid_care_running(now):
		# Only an unstarted proposal may be replaced. Accepted work keeps its origin.
		var old := state.duplicate(true)
		state.job = {}
		save_extensions["paid_care_v1"] = state
		if not ensure_paid_care_offer(now):
			save_extensions["paid_care_v1"] = old
			return false
	if not ensure_paid_care_offer(now): return false
	var job := paid_care_job()
	if job.get("status") == "offered": return accept_paid_care(job.id,now)
	return job.get("status") in ["accepted","completed"]

func paid_care_materials() -> Dictionary:
	var job := paid_care_job()
	if job.is_empty(): return {}
	var demand := PaidCare.remaining(job)
	var reserve := order_material_demand()
	var available := stock.duplicate()
	for id in reserve: available[id] = maxi(0,int(stock.get(id,0))-int(reserve[id]))
	var result := material_quote_for_demand(demand,available)
	result["reserve"] = reserve
	return result
func can_accept_paid_care(id: String, now: int = -1) -> bool:
	var job := paid_care_job()
	return not job.is_empty() and job.id == id and job.status == "offered" and job.order_id == order_job_id \
		and paid_care_running(now) and side_task_stain_index < 0 and recovery_job().get("status") != "active" and customer_small_job().get("status") != "active" \
		and paid_care_count(order_job_id)+side_tasks_completed < side_care_limit() and paid_care_materials().gold == 0
func accept_paid_care(id: String, now: int = -1) -> bool:
	if not can_accept_paid_care(id,now): return false
	var state := _paid_state()
	state.job.status = "accepted"
	_save_paid(state)
	return true
func decline_paid_care(id: String) -> bool:
	var state := _paid_state()
	if save_blocked or state.is_empty() or state.job.get("id") != id or state.job.get("status") != "offered": return false
	state.job.status = "declined"
	_save_paid(state)
	return true
func next_paid_care(id: String, now: int = -1) -> bool:
	var state := _paid_state()
	if not paid_care_running(now) or state.is_empty() or state.job.get("id") != id or state.job.get("status") not in ["completed","declined","cancelled"]: return false
	# If no capacity remains, keep the paid result visible instead of erasing it.
	if paid_care_count(order_job_id)+side_tasks_completed >= side_care_limit(): return false
	var old := state.duplicate(true)
	state.job = {}
	save_extensions["paid_care_v1"] = state
	if ensure_paid_care_offer(now): return true
	save_extensions["paid_care_v1"] = old
	return false
func cancel_paid_care(id: String) -> bool:
	var state := _paid_state()
	if save_blocked or state.is_empty() or state.job.get("id") != id or state.job.get("status") != "accepted": return false
	state.job.status = "cancelled"
	_save_paid(state)
	return true
func advance_paid_care(id: String, cursor: int, now: int = -1) -> bool:
	var state := _paid_state()
	if state.is_empty() or not paid_care_running(now): return false
	var job: Dictionary = state.job
	if job.get("id") != id or job.get("status") != "accepted" or job.cursor != cursor: return false
	var lesson = PracticeLesson.begin(job.recipe,[job.recipe])
	lesson.cursor = cursor
	var move: Dictionary = lesson.current()
	if move.kind == "product":
		# Recheck at consumption, not just acceptance: main work always comes first.
		if paid_care_materials().gold > 0: return false
		_use_dose(move.id)
		if not dev_infinite_stock: job.consumed[move.id] = int(job.consumed.get(move.id,0))+1
	job.cursor += 1
	if job.cursor == lesson.moves.size():
		job.status = "completed"
		coins += int(job.gross)
		state.completed[job.order_id] = int(state.completed.get(job.order_id,0))+1
		_record_clean(lesson.recipe.id,lesson.recipe.variant)
	# Cursor, real dose, payment and per-origin-order quota share one snapshot.
	_save_paid(state)
	return true

func can_start_side_care(now: int = -1) -> bool:
	return phase == PHASE_WASH \
		and ProgressionRules.feature_unlocked("side_care", completed_orders) \
		and side_task_stain_index < 0 \
		and side_tasks_completed + paid_care_count(order_job_id) < side_care_limit() \
		and paid_care_job().get("status") != "accepted" \
		and wash_queue.running_count(_resolve_time(now)) > 0

func side_care_limit() -> int:
	return EconomyRules.side_care_capacity(drying_slots, folding_slots)

func start_side_care(now: int = -1) -> bool:
	if not can_start_side_care(now):
		feedback = tr("Hızlı iş için bir makine çalışıyor olmalı ve elin boş olmalı.")
		changed.emit()
		return false
	side_task_variant_id = ""
	side_task_stain_index = _pick_side_stain()
	side_task_step = STAIN_PRODUCT_ONE
	side_task_action_count = 0
	feedback = tr("Yeni bir parça geldi: %s lekesi. Makine çalışırken temizle.") % tr(current_side_stain().name)
	changed.emit()
	feedback_event.emit(true, "light")
	return true

# Side jobs are practice: they reuse stains the player already cleaned and
# never introduce a new one before the main orders do.
func _pick_side_stain() -> int:
	var known: Array[String] = []
	for stain_id in discovered_stains:
		known.append(stain_id)
	if known.is_empty():
		known = seen_stain_ids()
	var choice: String = known[_rng(300 + side_tasks_completed).randi_range(0, known.size() - 1)] if not known.is_empty() else STAIN_ATLAS[0].id
	for index in range(STAIN_ATLAS.size()):
		if STAIN_ATLAS[index].id == choice:
			return index
	return 0

func current_side_stain() -> Dictionary:
	if side_task_stain_index < 0 or side_task_stain_index >= STAIN_ATLAS.size():
		return {}
	var stain_id: String = STAIN_ATLAS[side_task_stain_index].id
	var variant_id := side_task_variant_id if StainCatalog.has_variant(stain_id,side_task_variant_id) else StainCatalog.default_variant(stain_id)
	return StainCatalog.variant(stain_id,variant_id)

func side_product_options() -> Array[String]:
	var stain := current_side_stain()
	if stain.is_empty():
		return []
	return product_options_for(stain, side_task_step, 3, false, 400 + side_tasks_completed * 10 + side_task_step)

func side_action_options() -> Array[String]:
	var stain := current_side_stain()
	if stain.is_empty():
		return []
	return action_options_for(stain, side_task_step, 3, false, 500 + side_tasks_completed * 10 + side_task_step)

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
		feedback = tr("Bu ürün olmadı, bir doz gitti. Ana siparişin etkilenmedi.")
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	side_task_step = STAIN_ACTION_ONE if side_task_step == STAIN_PRODUCT_ONE else STAIN_ACTION_TWO
	feedback = tr("%s doğru! Şimdi hareketi seç.") % tr(PRODUCTS[product_id].name)
	changed.emit()
	feedback_event.emit(true, "apply")
	return true

func perform_side_action(action_id: String, now: int = -1) -> bool:
	if phase != PHASE_WASH or current_side_stain().is_empty():
		return false
	var stain := current_side_stain()
	if side_task_step == STAIN_ACTION_ONE:
		if action_id != stain.action_one:
			feedback = tr("Bu hareket olmadı. %s") % tr(stain.warning)
			changed.emit()
			feedback_event.emit(false, "error")
			return false
		side_task_step = STAIN_PRODUCT_TWO
		feedback = tr("Harika! Sıradaki ürünü seç.")
		changed.emit()
		feedback_event.emit(true, "light")
		return true
	if side_task_step != STAIN_ACTION_TWO:
		return false
	if action_id != stain.action_two:
		feedback = tr("Bu hareket olmadı. %s") % tr(stain.warning)
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	side_task_action_count += 1
	if side_task_action_count < int(stain.action_repeats):
		feedback = tr("Güzel, leke açılıyor! %d kez daha.") % (int(stain.action_repeats) - side_task_action_count)
		changed.emit()
		feedback_event.emit(true, "light")
		return true
	coins += EconomyRules.SIDE_CARE_REWARD
	side_tasks_completed += 1
	_record_clean(stain.id, stain.variant)
	side_task_stain_index = -1
	side_task_variant_id = ""
	side_task_step = STAIN_PRODUCT_ONE
	side_task_action_count = 0
	feedback = tr("Hızlı iş bitti: +%d altın!") % EconomyRules.SIDE_CARE_REWARD
	changed.emit()
	save_requested.emit()
	feedback_event.emit(true, "complete")
	return true

func cancel_side_care() -> bool:
	if side_task_stain_index < 0:
		return false
	side_task_stain_index = -1
	side_task_variant_id = ""
	side_task_step = STAIN_PRODUCT_ONE
	side_task_action_count = 0
	feedback = tr("Hızlı işi bıraktın. Harcanan dozlar geri gelmez.")
	changed.emit()
	return true

func dry_current(method: String) -> bool:
	var garments := active_garments()
	if phase != PHASE_DRY or dry_index >= garments.size():
		return false
	var garment: Dictionary = garments[dry_index]
	if method != garment.dry_method:
		_penalize_piece(dry_index, EconomyRules.PENALTY_WRONG_DRYING)
		feedback = tr("%s için doğrusu: %s. Parça artık %%%d.") % [tr(garment.name), tr(StainCatalog.DRY_NAMES[garment.dry_method]), piece_quality[dry_index]] + _told_rule_life("drying")
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	order_care.drying[str(dry_index)] = method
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
	if delivered_order_ids.has(order_job_id):
		var repaired := phase != PHASE_DELIVERY
		phase = PHASE_DELIVERY
		fold_index = garments.size()
		fold_step = 0
		if repaired:
			changed.emit()
			save_requested.emit()
		return false
	if phase != PHASE_FOLD or fold_index >= garments.size():
		return false
	var garment: Dictionary = garments[fold_index]
	var sequence: Array = garment.fold
	var expected: String = sequence[fold_step]
	if direction != expected:
		_penalize_piece(fold_index, EconomyRules.PENALTY_WRONG_FOLD)
		feedback = tr("Ters yöne katladın. Doğrusu: %s. Parça artık %%%d.") % [_direction_name(expected), piece_quality[fold_index]]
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
		# Every delivery is accepted; the pay follows each piece's percent.
		phase = PHASE_DELIVERY
		last_payment = calculate_payment()
		_freeze_order_economy()
		last_delivery_accepted = true
		coins += last_payment + _settle_order_goal()
		delivered_order_ids.append(order_job_id)
		_record_chapter_delivery()
		_record_regular_customer_result()
		_record_recipe_delivery()
		completed_orders += 1
		recent_order_percents.append(order_percent())
		if recent_order_percents.size() > 2:
			recent_order_percents.remove_at(0)
		_open_care_cards()
		if last_payment > 0:
			feedback = tr("Sipariş teslim edildi: %%%d temizlik, %d altın.") % [order_percent(), last_payment]
		else:
			feedback = tr("Sipariş %%%d temizlikle teslim edildi; %%%d altındaki siparişe ödeme yapılmaz.") % [order_percent(), int(order_reward_quote().minimum_percent)]
		var failed := order_percent() < int(order_reward_quote().minimum_percent)
		if failed:
			feedback += _life_note(_lose_life(_resolve_time(-1)))
		save_requested.emit()
		changed.emit()
		# An unpaid delivery is a loss, not a party: no confetti, and the life note stays visible.
		feedback_event.emit(not failed, "celebrate" if not failed else "error")
		return true
	feedback = tr("%s sırada.") % tr(garments[fold_index].name)
	changed.emit()
	feedback_event.emit(true, "complete")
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
	return int(RewardRules.settle(order_reward_quote(),piece_quality).get("gross",0))

func _order_stained_flags() -> Array:
	var flags: Array = []
	for index in range(order_garments.size()): flags.append(_piece_is_stained(index))
	return flags

func order_reward_quote() -> Dictionary:
	var accepted := RewardRules.validate_quote(save_extensions.get("reward_quote_v1"),order_job_id,"main",_order_stained_flags())
	# Older/corrupt optional snapshots cannot manufacture an agreed price.
	return accepted if not accepted.is_empty() else RewardRules.quote(order_job_id,"main",_order_stained_flags(),RewardRules.CURRENT_BALANCE_VERSION,"legacy_estimate")

func ensure_order_reward_quote() -> void:
	save_extensions["reward_quote_v1"] = order_reward_quote()

func order_goal() -> Dictionary:
	return OrderGoalRules.read(save_extensions.get(OrderGoalRules.SAVE_KEY),
		order_job_id, order_chapter_id, order_objective_id, delivered_order_ids.has(order_job_id))

func pending_order_goal() -> Dictionary:
	if phase not in [PHASE_FEEL, PHASE_FORMULA] or stain_index != 0 or stain_progress != 0 or save_blocked:
		return {}
	var goal := order_goal()
	return goal if goal.get("status") == "offered" else {}

func choose_order_goal(expected_job_id: String, accept: bool) -> bool:
	var goal := pending_order_goal()
	if goal.is_empty() or goal.job_id != expected_job_id:
		return false
	goal.status = "active" if accept else "declined"
	save_extensions[OrderGoalRules.SAVE_KEY] = goal
	changed.emit()
	save_requested.emit()
	return true

func order_goal_result() -> Dictionary:
	var goal := order_goal()
	return goal if phase == PHASE_DELIVERY and goal.get("status") in ["met", "missed"] else {}

func _settle_order_goal() -> int:
	var goal := order_goal()
	if goal.get("status") == "active":
		goal = OrderGoalRules.settle(goal, order_percent())
		save_extensions[OrderGoalRules.SAVE_KEY] = goal
		return int(goal.paid_bonus)
	if goal.get("status") == "offered":
		goal.status = "declined"
		save_extensions[OrderGoalRules.SAVE_KEY] = goal
	return 0

func order_reward_result() -> Dictionary:
	if phase != PHASE_DELIVERY: return {}
	var ledger := order_economy_ledger()
	var raw: Variant = ledger.get("receipt",{}).get("reward",{})
	var result := RewardRules.validate_result(raw,order_reward_quote(),last_payment)
	if result.is_empty(): return {}
	result["known"] = bool(ledger.known)
	if result.known:
		result["cost"] = float(ledger.cost)
		result["net"] = float(ledger.receipt.net)
	return result

func small_reward_quote(kind: String) -> Dictionary:
	var job := recovery_job() if kind == "socks" else (supply_sort_job() if kind == "supply_sort" else customer_small_job())
	if kind in SmallJob.KINDS and job.get("kind") != kind: return {}
	if job.is_empty(): return {}
	return RewardRules.quote(str(job.id),kind,[],int(job.balance_version))

func small_reward_result(kind: String) -> Dictionary:
	var job := recovery_job() if kind == "socks" else (supply_sort_job() if kind == "supply_sort" else customer_small_job())
	if kind in SmallJob.KINDS and job.get("kind") != kind: return {}
	if job.get("status") != "completed": return {}
	var result := RewardRules.settle(small_reward_quote(kind))
	result["known"] = true
	result["cost"] = 0.0
	result["net"] = float(result.gross)
	return result

func current_stain() -> Dictionary:
	if order_stains.is_empty():
		return StainCatalog.variant("coffee", "dried")
	var entry: Dictionary = order_stains[clampi(stain_index, 0, order_stains.size() - 1)]
	return StainCatalog.variant(entry.id, entry.variant)

func product_unlocked(product_id: String) -> bool:
	# ChapterProgression is the sole source of product rights. Gold refills stock;
	# it never grants content access (including calls that bypass the UI).
	return PRODUCTS.has(product_id) and (legacy_free_play or chapters.eligible_content().products.has(product_id))

func buy_product(product_id: String, expected_job_id: String = "") -> bool:
	# UI quotes bind the basket that opened them. Reject delayed events before
	# emitting anything; a protected/future save must also remain read-only.
	if save_blocked or (not expected_job_id.is_empty() and expected_job_id != order_job_id):
		return false
	if not PRODUCTS.has(product_id):
		return false
	if not product_unlocked(product_id):
		feedback = tr("Ürün ilgili bölümle açılır. Altın bölüm hedefinin yerine geçmez.")
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	var product: Dictionary = PRODUCTS[product_id]
	var package_doses: int = product.doses
	if stock[product_id] + package_doses > shelf_capacity(product_id):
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

# Free help retains the existing daily allowance stored in older saves.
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
	for slot in range(wash_queue.rental_ends_at.size()):
		if wash_queue.rental_ends_at[slot] > 0 and not wash_queue.rental_active(slot, current_time):
			wash_queue.rental_ends_at[slot] = 0
			feedback = tr("Makine %d kirası doldu. İçindeki yük yine de biter; istersen yeniden kiralayabilirsin.") % rented_machine_number(slot)
			did_change = true
	var expected_loads := active_wash_order().size()
	if phase == PHASE_WASH and side_task_stain_index < 0 and wash_index == expected_loads and wash_queue.order_is_ready(completed_orders, expected_loads, current_time):
		wash_queue.clear_order(completed_orders)
		phase = PHASE_DRY
		feedback = tr("Hepsi tertemiz! Şimdi her parçayı uygun yerde kurut.")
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
		"drying": drying_slots,
		"folding": folding_slots,
	}.get(station_id, 0)

func machine_count(now: int = -1) -> int:
	return wash_queue.machine_count(_resolve_time(now))

func machine_rental_seconds_left(slot: int, now: int = -1) -> int:
	return wash_queue.rental_seconds_left(slot, _resolve_time(now))

# The machine number players see for a rental slot ("Makine 2", "Makine 3").
func rented_machine_number(slot: int) -> int:
	return EconomyRules.OWNED_MACHINES + slot + 1

# Each rented machine runs on its own: it can be rented again once it runs out,
# or extended while it runs as long as its time left stays within
# MACHINE_RENTAL_MAX_SECONDS. Slot -1 asks for any machine that is not rented.
func can_rent_machine(slot: int = -1, now: int = -1) -> bool:
	var current_time := _resolve_time(now)
	if slot < 0:
		return wash_queue.free_rental_slot(current_time) >= 0
	if slot >= EconomyRules.RENTED_MACHINES:
		return false
	return machine_rental_seconds_left(slot, current_time) + EconomyRules.MACHINE_RENTAL_SECONDS <= EconomyRules.MACHINE_RENTAL_MAX_SECONDS

func rent_machine(slot: int = -1, now: int = -1) -> bool:
	var current_time := _resolve_time(now)
	if slot < 0:
		slot = wash_queue.free_rental_slot(current_time)
		if slot < 0:
			feedback = tr("Tüm makineler kiralık. Sürelerini Çamaşır Odası'ndan uzatabilirsin.")
			changed.emit()
			return false
	if not can_rent_machine(slot, current_time):
		feedback = tr("Bu makine zaten uzun süre senin. Süre azalınca yeniden uzatabilirsin.")
		changed.emit()
		return false
	if coins < EconomyRules.MACHINE_RENTAL_PRICE:
		feedback = tr("Makine kiralamak için %d altın daha gerekli.") % (EconomyRules.MACHINE_RENTAL_PRICE - coins)
		changed.emit()
		feedback_event.emit(false, "error")
		return false
	var extending := wash_queue.rental_active(slot, current_time)
	coins -= EconomyRules.MACHINE_RENTAL_PRICE
	wash_queue.rent_machine(slot, EconomyRules.MACHINE_RENTAL_SECONDS, current_time)
	var minutes := roundi(machine_rental_seconds_left(slot, current_time) / 60.0)
	if extending:
		feedback = tr("Makine %d kirası uzadı: %d dk kaldı.") % [rented_machine_number(slot), minutes]
	else:
		feedback = tr("Makine %d geldi: %d dk boyunca bir yükü daha aynı anda yıkayabilirsin.") % [rented_machine_number(slot), minutes]
	changed.emit()
	save_requested.emit()
	feedback_event.emit(true, "complete")
	return true

func grant_verified_purchase(product_id: String, transaction_id: String) -> bool:
	if save_blocked or transaction_id.is_empty() or processed_transactions.has(transaction_id):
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
	return int(PRODUCTS[product_id].doses) * shelf_packs()

func shelf_packs() -> int:
	return EconomyRules.SHELF_PACKS_WITH_DRAWER if has_equipment("stain_drawer") else EconomyRules.SHELF_PACKS

func store_purchasable(store_id: String) -> bool:
	return not save_blocked and store_id in EconomyRules.NEW_STORE_PRODUCTS

func grant_rewarded_ad(placement_id: String, now: int, completion_id: String) -> bool:
	if completion_id.is_empty() or not can_claim_rewarded_ad(placement_id, now):
		return false
	var completed: Variant = save_extensions.get("rewarded_gold_claims_v1", [])
	if not completed is Array or completed.has(completion_id):
		return false
	completed.append(completion_id)
	save_extensions["rewarded_gold_claims_v1"] = completed
	last_rewarded_ad_at = _resolve_time(now)
	coins += EconomyRules.REWARDED_AD_GOLD
	feedback = tr("Reklam ödülü · +%d altın") % EconomyRules.REWARDED_AD_GOLD
	changed.emit()
	save_requested.emit()
	return true

func can_claim_rewarded_ad(placement_id: String, now: int = -1) -> bool:
	var current_time := _resolve_time(now)
	return not save_blocked and placement_id == "gold_reward" and (
		last_rewarded_ad_at == 0 or current_time - last_rewarded_ad_at >= EconomyRules.REWARDED_AD_COOLDOWN_SECONDS)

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
	order_mistakes = 0
	last_payment = 0
	last_delivery_accepted = true
	support_reward_claimed = false
	lamp_used = false
	order_lives_lost = 0
	new_care_cards.clear()
	_start_order(randi())
	garment_index = 0
	sorted = {"white": [], "colored": [], "dark": []}
	wash_index = 0
	selected_wash_group = ""
	side_task_stain_index = -1
	side_task_variant_id = ""
	side_task_step = STAIN_PRODUCT_ONE
	side_task_action_count = 0
	side_tasks_completed = 0
	dry_index = 0
	fold_index = 0
	fold_step = 0
	if _enter_stain():
		feedback = tr("%s getirdi. Önce kumaşı hisset.") % order_customer
	else:
		feedback = tr("%s getirdi. Bu kumaşı tanıyorsun: %s. Lekeye bak.") % [order_customer, tr(StainCatalog.FABRICS[current_stain().fabric].name)]
	changed.emit()
	save_requested.emit()
	return true

func _start_order(seed: int) -> void:
	order_seed = seed
	order_assist = recent_order_percents.size() >= 2
	for percent in recent_order_percents:
		if percent >= EconomyRules.ASSIST_BELOW_PERCENT:
			order_assist = false
	var order := OrderGenerator.generate_for_chapter(chapters, seed, stain_clean_counts, known_fabrics, cleaned_variants, legacy_free_play)
	if order.is_empty():
		return
	set_order(order.garments, order.stains)
	order_objective_id = order.objective_id
	order_chapter_id = order.chapter_id
	var goal := OrderGoalRules.offer(order_job_id, order_chapter_id, order_objective_id)
	if not goal.is_empty():
		save_extensions[OrderGoalRules.SAVE_KEY] = goal
	_bind_regular_customer()
	order_customer = customer_name_for_order()

func _bind_regular_customer() -> void:
	if order_chapter_id != RegularCustomer.CHAPTER:
		return
	var story := regular_customer_story()
	if story.is_empty() and save_extensions.has(RegularCustomer.SAVE_KEY):
		return
	if order_objective_id == RegularCustomer.FIRST_OBJECTIVE and (story.is_empty() or story.first_quality < 0):
		save_extensions[RegularCustomer.SAVE_KEY] = RegularCustomer.first_visit(order_job_id)
	elif order_objective_id == RegularCustomer.RETURN_OBJECTIVE and not story.is_empty():
		if story.first_quality >= 0 and story.return_job_id.is_empty() and delivered_order_ids.has(story.first_job_id):
			story.return_job_id = order_job_id
			save_extensions[RegularCustomer.SAVE_KEY] = story

func regular_customer_story() -> Dictionary:
	var story := RegularCustomer.read(save_extensions.get(RegularCustomer.SAVE_KEY))
	if not story.is_empty() and story.first_quality >= 0 and not delivered_order_ids.has(story.first_job_id):
		return {}
	return story

func customer_name_for_order(saved_name := "") -> String:
	var story := regular_customer_story()
	if order_chapter_id == RegularCustomer.CHAPTER and RegularCustomer.visit(story, order_objective_id, order_job_id) > 0:
		return RegularCustomer.CUSTOMER_NAME
	return saved_name if saved_name in StainCatalog.CUSTOMERS else StainCatalog.CUSTOMERS[absi(order_seed) % StainCatalog.CUSTOMERS.size()]

func regular_customer_note() -> String:
	if save_blocked or order_chapter_id != RegularCustomer.CHAPTER or phase not in [PHASE_FEEL, PHASE_FORMULA] or stain_index != 0 or stain_progress != 0:
		return ""
	var story := regular_customer_story()
	var visit := RegularCustomer.visit(story, order_objective_id, order_job_id)
	return RegularCustomer.note(visit, story.first_quality) if visit > 0 else ""

func _record_regular_customer_result() -> void:
	var story := regular_customer_story()
	if order_chapter_id != RegularCustomer.CHAPTER or RegularCustomer.visit(story, order_objective_id, order_job_id) != 1 or story.first_quality >= 0:
		return
	if not delivery_objectives().any(func(goal: Dictionary) -> bool: return goal.id == RegularCustomer.FIRST_OBJECTIVE):
		return
	for stain in order_stains:
		if StainCatalog.variant_key(stain.id, stain.variant) == "oil:cotton":
			story.first_quality = piece_quality[int(stain.piece)]
			save_extensions[RegularCustomer.SAVE_KEY] = story
			return

# A garment type whose piece was delivered spotless opens its care card.
func _open_care_cards() -> void:
	new_care_cards.clear()
	for garment in active_garments():
		if piece_quality[garment.piece] >= 100 and not care_cards.has(garment.id):
			care_cards.append(garment.id)
			new_care_cards.append(garment.id)

func _begin_stain() -> void:
	var stain := current_stain()
	stain_step = STAIN_PRODUCT_TWO if str(stain.product_one).is_empty() else STAIN_PRODUCT_ONE
	stain_progress = 0
	stain_action_count = 0
	selected_product = ""
	fabric_tests.clear()
	var key := StainCatalog.variant_key(stain.id, stain.variant)
	if not seen_stains.has(key):
		seen_stains.append(key)

func _piece_is_stained(piece: int) -> bool:
	for entry in order_stains:
		if int(entry.piece) == piece:
			return true
	return false

func _record_clean(stain_id: String, variant_id: String) -> void:
	if not discovered_stains.has(stain_id):
		discovered_stains.append(stain_id)
	stain_clean_counts[stain_id] = int(stain_clean_counts.get(stain_id, 0)) + 1
	var key := StainCatalog.variant_key(stain_id, variant_id)
	var prior_successes := recipe_success_count(key)
	if not cleaned_variants.has(key):
		cleaned_variants.append(key)
	var counts: Dictionary = save_extensions.get("recipe_successes_v1", {}) if save_extensions.get("recipe_successes_v1", {}) is Dictionary else {}
	counts[key] = mini(1000000, prior_successes + 1)
	save_extensions["recipe_successes_v1"] = counts

# Historical stain-wide totals cannot prove per-variant mastery. Old completed
# variants provide one verified success, never invented repeat completions.
func recipe_success_count(key: String) -> int:
	var counts: Variant = save_extensions.get("recipe_successes_v1", {})
	var value: Variant = counts.get(key, 0) if counts is Dictionary else 0
	var count := int(value) if (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= 1000000 else 0
	return maxi(1 if cleaned_variants.has(key) else 0, count)

func recipe_delivery_count(key: String) -> int:
	return _mastery_delivery_ids().size() if key == MASTERY_RECIPE else 0

func delivery_credit_for_mastery() -> bool:
	return phase == PHASE_DELIVERY and _mastery_delivery_ids().has(order_job_id)

func _mastery_delivery_ids() -> Array[String]:
	var ids: Array[String] = []
	var raw: Variant = save_extensions.get("recipe_mastery_deliveries_v1", {})
	if not raw is Dictionary or not raw.get(MASTERY_RECIPE) is Array:
		return ids
	for id in raw[MASTERY_RECIPE]:
		if id is String and delivered_order_ids.has(id) and not ids.has(id):
			ids.append(id)
		if ids.size() == MASTERY_DELIVERIES:
			break
	return ids

func _record_recipe_delivery() -> void:
	var credited := _mastery_delivery_ids()
	if credited.size() >= MASTERY_DELIVERIES or credited.has(order_job_id):
		return
	for index in order_care.cleaned:
		var entry: Dictionary = order_stains[index]
		if StainCatalog.variant_key(entry.id, entry.variant) != MASTERY_RECIPE:
			continue
		var garment: Dictionary = StainCatalog.garment(order_garments[int(entry.piece)])
		if order_care.programs.get(garment.group) != load_program(garment.group):
			continue
		if order_care.drying.get(str(entry.piece)) != garment.dry_method:
			continue
		credited.append(order_job_id)
		save_extensions["recipe_mastery_deliveries_v1"] = {MASTERY_RECIPE: credited}
		return

# A stain variant the player has never cleaned: the care screen shows its
# recipe and plays it once instead of sending the player to the book.
func is_new_stain(stain: Dictionary = {}) -> bool:
	var entry := stain if not stain.is_empty() else current_stain()
	return not cleaned_variants.has(StainCatalog.variant_key(entry.id, entry.variant))

func _penalize_piece(piece: int, amount: int) -> void:
	if piece >= 0 and piece < piece_quality.size():
		piece_quality[piece] = maxi(0, piece_quality[piece] - maxi(0, amount))
	order_quality = order_percent()
	order_mistakes += 1

func _penalize_group(group: String, amount: int) -> void:
	for garment in active_garments():
		if garment.group == group:
			_penalize_piece(garment.piece, amount)

# Hot water sets a stain, so it costs more than an ordinary wrong move.
func _penalize_wrong_move(action_id: String, stain: Dictionary) -> void:
	if action_id == "hot_water":
		_penalize_piece(stained_piece(), EconomyRules.PENALTY_HOT_WATER)
		feedback = tr("Eyvah, sıcak su lekeyi kumaşa kilitledi!") + _life_note(_lose_life(_resolve_time(-1)))
	else:
		_penalize_piece(stained_piece(), EconomyRules.PENALTY_WRONG_MOVE)
		feedback = tr("Bu hareket olmadı. %s") % tr(stain.warning)

# Material forecasting is deliberately pure: current work can reserve doses before
# a future chapter is costed, without changing stock, gold, or chapter access.
static func material_quote_for_demand(demand: Dictionary, owned_stock: Dictionary = {}) -> Dictionary:
	var items: Array[Dictionary] = []
	var cash := 0
	var dose_value := 0.0
	# Keep output stable rather than exposing Dictionary iteration order.
	for product_id in PRODUCTS:
		var needed := maxi(0, int(demand.get(product_id, 0)))
		if needed == 0:
			continue
		var product: Dictionary = PRODUCTS[product_id]
		var owned := maxi(0, int(owned_stock.get(product_id, 0)))
		var missing := maxi(0, needed - owned)
		var packs := ceili(float(missing) / int(product.doses))
		var price := packs * int(product.price)
		dose_value += float(needed) * int(product.price) / int(product.doses)
		cash += price
		items.append({"product_id": product_id, "needed": needed, "stock": owned,
			"missing": missing, "packs": packs, "gold": price})
	return {"items": items, "gold": cash, "dose_value": dose_value, "demand": demand.duplicate()}

static func material_demand_for_recipes(recipe_keys: Array) -> Dictionary:
	var demand := {}
	for raw_key in recipe_keys:
		var key := str(raw_key)
		if not StainCatalog.has_variant(key.get_slice(":", 0), key.get_slice(":", 1)):
			continue
		var recipe := StainCatalog.variant(key.get_slice(":", 0), key.get_slice(":", 1))
		for product_id in [str(recipe.get("product_one", "")), str(recipe.get("product_two", ""))]:
			if PRODUCTS.has(product_id):
				demand[product_id] = int(demand.get(product_id, 0)) + 1
	return demand

static func material_quote_for_recipes(recipe_keys: Array, owned_stock: Dictionary = {}) -> Dictionary:
	return material_quote_for_demand(material_demand_for_recipes(recipe_keys), owned_stock)

# Remaining material demand comes from the real recipes and persisted step.
func order_material_demand() -> Dictionary:
	var demand := {}
	if phase not in [PHASE_FEEL, PHASE_FORMULA, PHASE_PREPARE]:
		return demand
	for index in range(stain_index, order_stains.size()):
		var entry: Dictionary = order_stains[index]
		var recipe := StainCatalog.variant(str(entry.id), str(entry.variant))
		var steps: Array[String] = [str(recipe.product_one), str(recipe.product_two)]
		var first_step := 0
		if index == stain_index and phase != PHASE_FEEL:
			if stain_step > STAIN_PRODUCT_TWO:
				first_step = 2
			elif stain_step > STAIN_PRODUCT_ONE:
				first_step = 1
		for step in range(first_step, steps.size()):
			var product_id := steps[step]
			if PRODUCTS.has(product_id):
				demand[product_id] = int(demand.get(product_id, 0)) + 1
	return demand

# Cash cost rounds each missing product up to a whole shop package; consumed
# dose value stays fractional and must never be presented as the checkout cost.
func order_material_quote() -> Dictionary:
	var quote := material_quote_for_demand(order_material_demand(), stock)
	for item in quote.items:
		item["unlocked"] = product_unlocked(str(item.product_id))
	return quote

# Recipe-less sorting/program goals can share these deliveries. Multiple filters
# on the same recipe are not extra garments; count the largest required count.
static func material_demand_for_objectives(objectives: Array) -> Dictionary:
	var counts := {}
	for objective in objectives:
		if not objective is Dictionary or not objective.has("recipe"): continue
		var key := str(objective.recipe)
		counts[key] = maxi(int(counts.get(key, 0)), maxi(1, int(objective.get("count", 1))))
	var recipes: Array = []
	for key in counts:
		for repetition in range(int(counts[key])): recipes.append(key)
	return material_demand_for_recipes(recipes)

# A read-only base-recipe forecast. Current work is serviced first, including
# leftover doses from any whole packs it needs; do not charge those packs again.
# null means actual remaining main demand; an explicit {} means no reserve.
func chapter_material_quote(index: int, reserve: Variant = null) -> Dictionary:
	if index < 0 or index >= ChapterProgression.CHAPTERS.size(): return {}
	if reserve != null and not reserve is Dictionary: return {}
	var current_reserve: Dictionary = order_material_demand() if reserve == null else reserve.duplicate()
	var current_quote := material_quote_for_demand(current_reserve, stock)
	var replenishment := {}
	for item in current_quote.items:
		replenishment[item.product_id] = int(item.packs) * int(PRODUCTS[item.product_id].doses)
	var future_available := {}
	for product_id in PRODUCTS:
		future_available[product_id] = maxi(0, int(stock.get(product_id, 0)) + int(replenishment.get(product_id, 0)) - maxi(0, int(current_reserve.get(product_id, 0))))
	var chapter: Dictionary = ChapterProgression.CHAPTERS[index]
	var demand := material_demand_for_objectives(chapter.objectives)
	var quote := material_quote_for_demand(demand, future_available)
	quote["index"] = index
	quote["chapter_id"] = chapter.id
	quote["reserve"] = current_reserve.duplicate()
	quote["main_gold"] = int(current_quote.gold)
	quote["future_available"] = future_available
	for item in quote.items:
		item["current_stock"] = int(stock.get(item.product_id, 0))
		item["reserved"] = int(current_reserve.get(item.product_id, 0))
		item["planned_restock"] = int(replenishment.get(item.product_id, 0))
		item["unlocked"] = product_unlocked(item.product_id)
	return quote

func upcoming_chapter_material_quote(language: String = "tr") -> Dictionary:
	if chapters.summary().finished: return {}
	var index: int = chapters.current_index() + 1
	# After a chapter-unlocking receipt, the next playable work is in the newly
	# opened chapter. Do not accidentally preview the chapter after that one.
	if phase == PHASE_DELIVERY and order_chapter_id != str(ChapterProgression.CHAPTERS[chapters.current_index()].id):
		index = chapters.current_index()
	var quote := chapter_material_quote(index)
	if not quote.is_empty(): quote["title"] = ChapterProgression.CHAPTERS[index].get(language, ChapterProgression.CHAPTERS[index].tr)
	return quote

func _use_dose(product_id: String) -> void:
	if not dev_infinite_stock:
		stock[product_id] -= 1

# Returns whether a life actually went (none at zero, with the dev boost, or
# once this order has lost MAX_LIVES_LOST_PER_ORDER).
func _lose_life(now: int) -> bool:
	if hearts <= 0 or dev_infinite_lives or order_lives_lost >= EconomyRules.MAX_LIVES_LOST_PER_ORDER:
		return false
	hearts -= 1
	order_lives_lost += 1
	if hearts < EconomyRules.MAX_LIVES and next_life_at <= 0:
		next_life_at = now + EconomyRules.LIFE_REGEN_SECONDS
	life_lost.emit()
	return true

# Records that the player has been told a life rule (the care screen shows a
# card the first time they reach that choice).
func announce_rule(rule: String) -> void:
	if rule in TOLD_LIFE_RULES and not announced_rules.has(rule):
		announced_rules[rule] = completed_orders

# Only drying can arm a life rule; product acknowledgement stays informational.
func rule_armed(rule: String) -> bool:
	return rule == "drying" and announced_rules.has(rule) and completed_orders > int(announced_rules[rule])

# The life a told rule costs, as the note for the feedback line. Before the
# rule is armed the mistake only warns (and announces it, if the card was missed).
func _told_rule_life(rule: String) -> String:
	if rule != "drying": return ""
	if rule_armed(rule):
		return _life_note(_lose_life(_resolve_time(-1)))
	announce_rule(rule)
	return " " + tr("Bu seferlik uyarı: bundan sonra yanlış kurutma 1 can götürür.")

# Returns true the first time a wash mistake happens in this order.
func _charge_wash_mistake(key: String) -> bool:
	if charged_wash_mistakes.has(key):
		return false
	charged_wash_mistakes.append(key)
	return true

func _life_note(lost: bool) -> String:
	return " " + tr("1 can gitti.") if lost else ""

func _refresh_lives(now: int) -> bool:
	var did_change := false
	if hearts <= 0 and phase == PHASE_DELIVERY and save_extensions.get("life_wait_delivery_v1","") != order_job_id:
		save_extensions["life_wait_delivery_v1"] = order_job_id
		did_change = true
	if hearts >= EconomyRules.MAX_LIVES:
		next_life_at = 0
		return false
	if next_life_at <= 0 or next_life_at > now + EconomyRules.LIFE_REGEN_SECONDS:
		# Old/test/clock-shifted future deadlines must not make one life take
		# longer than one interval. Valid deadlines and overdue catch-up survive.
		next_life_at = now + EconomyRules.LIFE_REGEN_SECONDS
		return true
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
		"drying": "Askı alanı",
		"folding": "Katlama rafı",
	}.get(station_id, station_id))

func _group_name(group: String) -> String:
	return tr({"white": "Beyazlar", "colored": "Renkliler", "dark": "Koyular"}.get(group, group))

func _direction_name(direction: String) -> String:
	return tr({"left": "sola", "right": "sağa", "up": "yukarı", "down": "aşağı"}.get(direction, direction))

# Read-only presentation contract shared by the current screen and future chapter map.
func chapter_summary(language: String = "tr") -> Dictionary:
	return chapters.summary(language)

func delivery_objectives(language: String = "tr") -> Array[Dictionary]:
	if phase != PHASE_DELIVERY or not last_delivery_accepted or not delivered_order_ids.has(order_job_id):
		return []
	return chapters.delivery_objectives(order_job_id,language)

func _record_chapter_delivery() -> void:
	# This is called only by the final successful fold, before save/changed signals.
	if phase != PHASE_DELIVERY or fold_index != order_garments.size():
		return
	var pieces: Array[Dictionary] = []
	for garment in active_garments():
		var piece := {"garment": garment.id, "fabric": garment.fabric,
			"group": garment.group, "program": order_care.programs.get(garment.group, ""),
			"dry_method": order_care.drying.get(str(garment.piece), "")}
		# A dev-skipped/unwashed basket is not a completed content delivery.
		if piece.program.is_empty() or piece.dry_method.is_empty():
			return
		pieces.append(piece)
	for index in range(order_stains.size()):
		if not order_care.cleaned.has(index):
			return
		var stain: Dictionary = order_stains[index]
		var piece: Dictionary = pieces[int(stain.piece)].duplicate()
		piece["recipe"] = StainCatalog.variant_key(stain.id, stain.variant)
		pieces.append(piece)
	var before := chapters.summary()
	var changed_progress: bool = chapters.record_delivery({"job_id": order_job_id,
		"kind": "main", "status": "delivered", "pieces": pieces})
	if changed_progress:
		last_chapter_change = {"before": before, "after": chapters.summary()}

func set_legacy_free_play(enabled: bool) -> bool:
	if not bool(migration_info.get("legacy_access", false)):
		return false
	legacy_free_play = enabled
	changed.emit()
	save_requested.emit()
	return true

# Presentation acknowledgement is independent of rewards and objective receipts.
func pending_chapter_notice() -> Dictionary:
	if phase != PHASE_DELIVERY or last_chapter_change.is_empty(): return {}
	var before: Dictionary = last_chapter_change.get("before", {})
	var after: Dictionary = chapters.summary()
	var final_completion: bool = after.finished
	if before.get("chapter_id", "") == after.chapter_id and not final_completion: return {}
	var notice_id: String = after.chapter_id + (":finished" if final_completion else ":unlocked")
	var seen: Variant = save_extensions.get("chapter_notice_ack_v1", [])
	if seen is Array and seen.has(notice_id): return {}
	return {"id": notice_id, "index": after.index, "finished": final_completion}

func acknowledge_chapter_notice() -> bool:
	var notice := pending_chapter_notice()
	if notice.is_empty(): return false
	var seen: Array = save_extensions.get("chapter_notice_ack_v1", []).duplicate() if save_extensions.get("chapter_notice_ack_v1", []) is Array else []
	seen.append(notice.id)
	save_extensions["chapter_notice_ack_v1"] = seen
	changed.emit()
	save_requested.emit()
	return true

# Common customer offer lifecycle. Work/payment remain in their existing job model.
# Paused/completed views derive from the saved washer/job, avoiding duplicate flags.
func customer_offer(now: int = -1) -> Dictionary:
	var state := CustomerOffers.decode(save_extensions.get("customer_offers_v1", {}))
	if state.is_empty() or state.current.is_empty(): return {}
	var offer: Dictionary = state.current.duplicate(true)
	if offer.kind not in CustomerOffers.KINDS: return {}
	var balance := RewardRules.saved_balance_version(offer.balance_version)
	if balance < 0 or offer.reward != RewardRules.flat_reward(str(offer.kind),balance): return {}
	if offer.status == "accepted":
		var task := recovery_job() if offer.kind == "socks" else customer_small_job()
		if offer.kind != "socks" and task.get("kind") != offer.kind: return {}
		if task.is_empty() or offer.job_id != task.id: return {}
		if offer.reward != task.reward or offer.balance_version != task.balance_version: return {}
		offer.status = "completed" if task.status == "completed" else ("accepted" if recovery_available(now) else "paused")
	return offer

func _store_customer_offers(state: Dictionary) -> void:
	save_extensions["customer_offers_v1"] = state
	changed.emit()
	save_requested.emit()

func ensure_customer_offer(now: int = -1) -> bool:
	if not recovery_available(now): return false
	var state := CustomerOffers.decode(save_extensions.get("customer_offers_v1", {}))
	# Preserve unknown/corrupt extension data rather than silently resetting its order.
	if state.is_empty() and save_extensions.has("customer_offers_v1"): return false
	if state.is_empty(): state = CustomerOffers.initial(order_seed)
	if not state.current.is_empty() and state.current.get("kind") != "socks": return not customer_offer(now).is_empty()
	var task := recovery_job()
	if task.get("status") == "active" and state.current.get("job_id", "") != task.id:
		# Adopt an already-paid-for legacy acceptance without resetting pairs or price.
		state.last_kind = "socks"
		state.current = {"id":("legacy:"+str(task.id)).sha256_text().substr(0,32),"kind":"socks",
			"customer":order_customer,"status":"accepted","job_id":task.id,
			"reward":task.reward,"balance_version":task.balance_version}
		_store_customer_offers(state)
		return true
	if not state.current.is_empty(): return not customer_offer(now).is_empty()
	state = _next_customer_offer_state(state)
	if state.is_empty(): return false
	_store_customer_offers(state)
	return true

func accept_customer_offer(offer_id: String, now: int = -1) -> bool:
	var offer := customer_offer(now)
	if not recovery_available(now) or offer.get("id") != offer_id or offer.get("status") != "offered": return false
	if offer.kind not in eligible_customer_job_kinds(): return false
	var state := CustomerOffers.decode(save_extensions.customer_offers_v1)
	var task: Dictionary
	if offer.kind == "socks":
		if not _create_recovery_job(now,false): return false
		task = save_extensions.recovery_sock_job_v1
	else:
		if customer_small_job().get("status") == "active" or recovery_job().get("status") == "active": return false
		# Never overwrite a future/corrupt saved job to make a new proposal work.
		if save_extensions.has("customer_small_job_v1") and customer_small_job().is_empty(): return false
		task = {"version":1,"id":("small:"+str(offer.id)).sha256_text().substr(0,32),
			"kind":str(offer.kind),"step":0,"status":"active","reward":int(offer.reward),"balance_version":int(offer.balance_version)}
		save_extensions["customer_small_job_v1"] = task
	task.reward = offer.reward
	task.balance_version = offer.balance_version
	state.current.status = "accepted"
	state.current.job_id = task.id
	# Job, accepted quote and wallet share one autosave signal/snapshot.
	_store_customer_offers(state)
	return true

func decline_customer_offer(offer_id: String, now: int = -1) -> bool:
	var offer := customer_offer(now)
	if not recovery_available(now) or offer.get("id") != offer_id or offer.get("status") != "offered": return false
	var state := CustomerOffers.decode(save_extensions.customer_offers_v1)
	state.current.status = "declined"
	_store_customer_offers(state)
	return true

func next_customer_offer(offer_id: String, now: int = -1) -> bool:
	var offer := customer_offer(now)
	if not recovery_available(now) or offer.get("id") != offer_id or offer.get("status") not in ["declined","completed"]: return false
	var state := CustomerOffers.decode(save_extensions.customer_offers_v1)
	state = _next_customer_offer_state(state)
	if state.is_empty(): return false
	_store_customer_offers(state)
	return true

# Each new chapter introduces one material-free task. No equipment purchase is
# required; these jobs use the workshop tools already present on their card.
func eligible_customer_job_kinds() -> Array:
	var result: Array = ["socks"]
	for index in range(mini(chapters.current_index(),3)):
		result.append(SmallJob.KINDS[index])
	return result

func _next_customer_offer_state(state: Dictionary) -> Dictionary:
	var result := CustomerOffers.next(state,eligible_customer_job_kinds(),order_customer,RewardRules.flat_reward("socks"),RewardRules.CURRENT_BALANCE_VERSION)
	if not result.is_empty() and result.current.kind in SmallJob.KINDS:
		result.current.balance_version = RewardRules.SMALL_JOBS_BALANCE_VERSION
		result.current.reward = RewardRules.flat_reward(str(result.current.kind),RewardRules.SMALL_JOBS_BALANCE_VERSION)
	return result

func customer_small_job() -> Dictionary:
	var raw: Variant = save_extensions.get("customer_small_job_v1",{})
	if not raw is Dictionary or raw.get("version") != 1: return {}
	if not PaidCare.uuid(raw.get("id")) or raw.get("kind") not in SmallJob.KINDS: return {}
	if not CustomerOffers.whole(raw.get("step"),SmallJob.total(str(raw.kind))): return {}
	var balance := RewardRules.saved_balance_version(raw.get("balance_version"))
	if balance < 0 or RewardRules.flat_reward(str(raw.kind),balance) < 0 or raw.get("reward") != RewardRules.flat_reward(str(raw.kind),balance): return {}
	if raw.get("status") != ("completed" if int(raw.step) == SmallJob.total(str(raw.kind)) else "active"): return {}
	return {"version":1,"id":str(raw.id),"kind":str(raw.kind),"step":int(raw.step),"status":str(raw.status),"reward":int(raw.reward),"balance_version":balance}

func perform_customer_small_job(job_id: String, step: int, choice: String, now: int = -1) -> bool:
	var task := customer_small_job()
	var offer := customer_offer(now)
	if not recovery_available(now) or task.get("status") != "active" or task.id != job_id or int(task.step) != step: return false
	if offer.get("status") != "accepted" or offer.get("job_id") != job_id or offer.kind != task.kind: return false
	if choice != SmallJob.target(task): return false
	task.step += 1
	if task.step == SmallJob.total(str(task.kind)):
		task.status = "completed"
		coins += int(RewardRules.settle(RewardRules.quote(task.id,task.kind,[],task.balance_version)).gross)
	save_extensions["customer_small_job_v1"] = task
	# Completion status and gold are committed together by the existing atomic save.
	changed.emit()
	save_requested.emit()
	feedback_event.emit(true,"complete" if task.status == "completed" else "light")
	return true

# Optional material-free job, available only during this order's active wash.
# Coins and the completed status share the same atomic save snapshot (#6).
func recovery_job() -> Dictionary:
	var raw: Variant = save_extensions.get("recovery_sock_job_v1", {})
	if not raw is Dictionary or raw.is_empty(): return {}
	if raw.get("version") != 1 or not raw.get("id") is String or str(raw.id).length() != 32: return {}
	if not raw.get("step") is int and not raw.get("step") is float: return {}
	var step := int(raw.step)
	if float(raw.step) != step or step < 0 or step > 3: return {}
	var balance := RewardRules.saved_balance_version(raw.get("balance_version",1))
	if balance < 0 or raw.get("reward") != RewardRules.flat_reward("socks",balance): return {}
	if raw.get("status") != ("completed" if step == 3 else "active"): return {}
	return {"version": 1, "id": str(raw.id), "step": step, "status": str(raw.status), "reward": int(raw.reward),"balance_version":balance}

func recovery_available(now: int = -1) -> bool:
	if save_blocked or phase != PHASE_WASH or paid_care_job().get("status") == "accepted": return false
	var current_time := _resolve_time(now)
	for job in wash_queue.jobs_for_order(completed_orders):
		if str(job.status) == "running" and int(job.finishes_at) > current_time: return true
	return false

func start_recovery_job(now: int = -1) -> bool:
	return _create_recovery_job(now, true)

func _create_recovery_job(now: int, notify: bool) -> bool:
	if not recovery_available(now) or recovery_job().get("status") == "active" or customer_small_job().get("status") == "active": return false
	save_extensions["recovery_sock_job_v1"] = {"version": 1,
		"id": Crypto.new().generate_random_bytes(16).hex_encode(), "step": 0,
		"status": "active", "reward": RewardRules.flat_reward("socks"), "balance_version":RewardRules.CURRENT_BALANCE_VERSION}
	if notify:
		changed.emit()
		save_requested.emit()
	return true

# The UUID and saved step determine visuals and choice order. Existing v1 jobs
# retain their identity, progress and reward; expanding art never resets them.
func recovery_sock_id() -> String:
	var task := recovery_job()
	if task.get("status") != "active": return ""
	var ids := SockCatalog.ids()
	return ids[(str(task.id).hash() + int(task.step) * 3) % ids.size()]

func recovery_sock_options() -> Array[String]:
	var task := recovery_job()
	if task.get("status") != "active": return []
	var ids := SockCatalog.ids()
	var target := recovery_sock_id()
	var index := ids.find(target)
	var result: Array[String] = [target, ids[(index + 1) % ids.size()], ids[(index + 4) % ids.size()]]
	var rotation := (str(task.id).hash() + int(task.step)) % 3
	for turn in range(rotation): result.push_back(result.pop_front())
	return result

# Bind both identity and expected step to buttons: an old double-tap must not
# advance a new pair or grant a second reward, even across reload/new jobs.
func match_recovery_sock(job_id: String, expected_step: int, sock_id: String, now: int = -1) -> bool:
	var task := recovery_job()
	var offer := customer_offer(now)
	if not offer.is_empty() and offer.get("status") in ["accepted","paused"] and offer.kind != "socks": return false
	if not recovery_available(now) or task.get("status") != "active" or task.id != job_id or int(task.step) != expected_step: return false
	if sock_id != recovery_sock_id(): return false
	task.step = int(task.step) + 1
	if int(task.step) == 3:
		task.status = "completed"
		coins += int(RewardRules.settle(RewardRules.quote(str(task.id),"socks",[],int(task.balance_version))).gross)
	save_extensions["recovery_sock_job_v1"] = task
	changed.emit()
	save_requested.emit()
	feedback_event.emit(true, "complete" if int(task.step) == 3 else "light")
	return true

# Material-free recovery work; payment and completion share an atomic snapshot.
func supply_sort_job() -> Dictionary:
	var raw: Variant = save_extensions.get("supply_sort_job_v1", {})
	if not raw is Dictionary or raw.get("version") != 1: return {}
	if not raw.get("id") is String or str(raw.id).length() != 32 or not str(raw.id).is_valid_hex_number(false): return {}
	if not raw.get("step") is int and not raw.get("step") is float: return {}
	var step := int(raw.step)
	if float(raw.step) != step or step < 0 or step > 3: return {}
	var balance := RewardRules.saved_balance_version(raw.get("balance_version",1))
	if balance < 0 or raw.get("reward") != RewardRules.flat_reward("supply_sort",balance): return {}
	if raw.get("status") != ("completed" if step == 3 else "active"): return {}
	var result := {"version": 1, "id": str(raw.id), "step": step, "reward": int(raw.reward), "status": str(raw.status),"balance_version":balance}
	if raw.has("recovery_for_paid"):
		if not PaidCare.uuid(raw.recovery_for_paid): return {}
		result["recovery_for_paid"] = str(raw.recovery_for_paid)
	return result

# One whole-pack budget for the current main reservation plus unfinished paid care.
# This is an actual shortage budget, never the analytical dose/net value.
func paid_care_recovery_quote() -> Dictionary:
	var job := paid_care_job()
	if job.is_empty() or job.status not in ["offered","accepted"]: return {}
	if job.status == "offered" and job.order_id != order_job_id: return {}
	if int(paid_care_materials().get("gold",0)) <= 0: return {}
	var demand := order_material_demand()
	var remaining := PaidCare.remaining(job)
	for id in remaining: demand[id] = int(demand.get(id,0))+int(remaining[id])
	var quote := material_quote_for_demand(demand,stock)
	quote["paid_job_id"] = job.id
	return quote

func supply_sort_available(now: int = -1) -> bool:
	if save_blocked: return false
	var active := supply_sort_job()
	# A recovery already earned in this context may finish after the customer
	# is cancelled, stock arrives or the washer ends; it cannot start a repeat.
	if active.get("status") == "active" and active.has("recovery_for_paid"): return true
	var paid_quote := paid_care_recovery_quote()
	if not paid_quote.is_empty():
		for item in paid_quote.items:
			if int(item.missing) > 0 and not product_unlocked(item.product_id): return false
		if active.get("status") == "active" or int(paid_quote.gold) > coins: return true
	# Preserve the original main-only recovery policy outside paid shortages.
	if phase not in [PHASE_FEEL, PHASE_FORMULA, PHASE_PREPARE]: return false
	for job in wash_queue.jobs:
		if str(job.status) == "running" and int(job.finishes_at) > _resolve_time(now): return false
	if active.get("status") == "active": return true
	var quote := order_material_quote()
	if int(quote.gold) <= coins: return false
	for item in quote.items:
		if int(item.missing) > 0 and not product_unlocked(item.product_id): return false
	return not quote.items.is_empty()

func start_supply_sort(now: int = -1) -> bool:
	if not supply_sort_available(now) or supply_sort_job().get("status") == "active": return false
	save_extensions["supply_sort_job_v1"] = {"version": 1,
		"id": Crypto.new().generate_random_bytes(16).hex_encode(), "step": 0,
		"status": "active", "reward": RewardRules.flat_reward("supply_sort"), "balance_version":RewardRules.CURRENT_BALANCE_VERSION}
	var paid_quote := paid_care_recovery_quote()
	if not paid_quote.is_empty(): save_extensions.supply_sort_job_v1["recovery_for_paid"] = str(paid_quote.paid_job_id)
	changed.emit()
	save_requested.emit()
	return true

func supply_sort_item() -> String:
	var job := supply_sort_job()
	if job.get("status") != "active": return ""
	return _supply_sort_item_at(job.id, job.step)

func supply_sort_placed_items() -> Array[String]:
	var job := supply_sort_job()
	var items: Array[String] = []
	for step in range(int(job.get("step", 0))):
		items.append(_supply_sort_item_at(job.id, step))
	return items

func _supply_sort_item_at(job_id: String, step: int) -> String:
	return ["shirt", "towel", "trousers"][(job_id.hash() + step) % 3]

func shelve_supply_item(job_id: String, expected_step: int, shelf: String, now: int = -1) -> bool:
	var job := supply_sort_job()
	if not supply_sort_available(now) or job.get("status") != "active" or job.id != job_id or int(job.step) != expected_step: return false
	if shelf != supply_sort_item(): return false
	job.step = int(job.step) + 1
	if int(job.step) == 3:
		job.status = "completed"
		coins += int(RewardRules.settle(RewardRules.quote(str(job.id),"supply_sort",[],int(job.balance_version))).gross)
	save_extensions["supply_sort_job_v1"] = job
	changed.emit()
	save_requested.emit()
	feedback_event.emit(true, "complete" if int(job.step) == 3 else "light")
	return true

# Cost is an analytical dose value, not another wallet deduction. New orders
# start known; older saves without a ledger remain explicitly incomplete.
func order_economy_ledger() -> Dictionary:
	var raw: Variant = save_extensions.get("order_economy_v1", {})
	if not raw is Dictionary or raw.get("version") != 1 or raw.get("job_id") != order_job_id: return {}
	if not raw.get("known") is bool or not raw.get("consumed") is Dictionary or not raw.get("receipt") is Dictionary: return {}
	var cost: Variant = raw.get("cost")
	if (not cost is int and not cost is float) or not is_finite(float(cost)) or float(cost) < 0: return {}
	for product_id in raw.consumed:
		var count: Variant = raw.consumed[product_id]
		if not PRODUCTS.has(product_id) or (not count is int and not count is float): return {}
		if not is_finite(float(count)) or float(count) < 0 or float(count) != floorf(float(count)): return {}
	var receipt: Dictionary = raw.receipt
	if not receipt.is_empty():
		if receipt.get("known") != raw.known or receipt.get("gross") != last_payment: return {}
		for key in ["cost","net"]:
			if not receipt.get(key) is float and not receipt.get(key) is int: return {}
			if not is_finite(float(receipt[key])): return {}
		if not is_equal_approx(float(receipt.cost),float(cost)) or not is_equal_approx(float(receipt.net),EconomyRules.net_reward(last_payment,float(cost))): return {}
	return raw.duplicate(true)

func _record_order_dose(product_id: String) -> void:
	if dev_infinite_stock: return
	var ledger := order_economy_ledger()
	if ledger.is_empty():
		ledger = {"version":1,"job_id":order_job_id,"known":false,"cost":0.0,"consumed":{},"receipt":{}}
	ledger.cost = float(ledger.cost) + float(PRODUCTS[product_id].price) / int(PRODUCTS[product_id].doses)
	ledger.consumed[product_id] = int(ledger.consumed.get(product_id,0)) + 1
	save_extensions["order_economy_v1"] = ledger

func _freeze_order_economy() -> void:
	var ledger := order_economy_ledger()
	if ledger.is_empty():
		ledger = {"version":1,"job_id":order_job_id,"known":false,"cost":0.0,"consumed":{},"receipt":{}}
	ledger.receipt = {"known":ledger.known,"gross":last_payment,"cost":float(ledger.cost),"net":EconomyRules.net_reward(last_payment,float(ledger.cost)),"reward":RewardRules.settle(order_reward_quote(),piece_quality)}
	save_extensions["order_economy_v1"] = ledger

func order_economy_receipt() -> Dictionary:
	var ledger := order_economy_ledger()
	if phase != PHASE_DELIVERY or ledger.is_empty(): return {}
	return ledger.receipt.duplicate(true)
