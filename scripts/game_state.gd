class_name LaundryGameState
extends RefCounted

signal changed

const PHASE_FORMULA := "formula"
const PHASE_PREPARE := "prepare"
const PHASE_SORT := "sort"
const PHASE_WASH := "wash"
const PHASE_DRY := "dry"
const PHASE_FOLD := "fold"
const PHASE_DELIVERY := "delivery"

const FORMULA: Array[String] = ["glycerin", "liquid_soap"]
const WASH_ORDER: Array[String] = ["white", "colored", "dark"]

const PRODUCTS := {
	"glycerin": {"name": "Gliserin", "color": Color("#9dbed8")},
	"liquid_soap": {"name": "Sıvı sabun", "color": Color("#8fc9b5")},
	"salt": {"name": "Tuz", "color": Color("#e8dfd2")},
	"vinegar": {"name": "Sirke", "color": Color("#e8b477")},
	"baking_soda": {"name": "Karbonat", "color": Color("#c9d9e7")},
	"alcohol": {"name": "Tıbbi alkol", "color": Color("#99c4d8")},
}

const GARMENTS: Array[Dictionary] = [
	{"name": "Beyaz gömlek", "group": "white", "delicate": false, "color": Color("#eee9df")},
	{"name": "İpek bluz", "group": "colored", "delicate": true, "color": Color("#d98f8b")},
	{"name": "Tişört", "group": "colored", "delicate": false, "color": Color("#d66b58")},
	{"name": "Yün kazak", "group": "dark", "delicate": true, "color": Color("#60705a")},
	{"name": "Kot", "group": "dark", "delicate": false, "color": Color("#587a9b")},
]

var phase := PHASE_FORMULA
var hearts := 3
var coins := 12
var stain_progress := 0
var selected_products: Array[String] = []
var stock := {
	"glycerin": 4,
	"liquid_soap": 6,
	"salt": 6,
	"vinegar": 5,
	"baking_soda": 5,
	"alcohol": 4,
}
var garment_index := 0
var sorted := {"white": [], "colored": [], "dark": []}
var wash_index := 0
var dry_index := 0
var fold_index := 0
var feedback := "Kurumuş kahve için iki ürünü doğru sırayla seç."

func toggle_product(product_id: String) -> void:
	if phase != PHASE_FORMULA or not PRODUCTS.has(product_id):
		return
	if selected_products.has(product_id):
		selected_products.erase(product_id)
	elif selected_products.size() < 2:
		selected_products.append(product_id)
	feedback = "Seçim: " + _selected_product_names()
	changed.emit()

func apply_formula() -> bool:
	if phase != PHASE_FORMULA or selected_products.size() != 2:
		feedback = "Uygulamak için iki ürünü sırayla seç."
		changed.emit()
		return false

	for product_id in selected_products:
		if stock[product_id] <= 0:
			feedback = PRODUCTS[product_id].name + " bitmiş."
			changed.emit()
			return false

	for product_id in selected_products:
		stock[product_id] -= 1

	if selected_products == FORMULA:
		stain_progress = 100
		feedback = "Kahve lekesi tamamen çıktı!"
		selected_products.clear()
		changed.emit()
		return true

	if selected_products.has("vinegar") and selected_products.has("baking_soda"):
		feedback = "Karışım köpürdü ama etkisizleşti. İki doz harcandı."
	else:
		feedback = "Bu sıra kahve lekesinde işe yaramadı."
	selected_products.clear()
	changed.emit()
	return false

func continue_from_formula() -> bool:
	if phase != PHASE_FORMULA or stain_progress < 100:
		return false
	phase = PHASE_PREPARE
	feedback = "Lekeli gömleği yıkamadan önce ters çevir."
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
		return false

	sorted[group].append(garment.name)
	garment_index += 1
	if garment_index >= GARMENTS.size():
		phase = PHASE_WASH
		feedback = "Yıkamaya en açık renkten başla."
	else:
		feedback = GARMENTS[garment_index].name + " hangi sepete ait?"
	changed.emit()
	return true

func wash_group(group: String) -> bool:
	if phase != PHASE_WASH or wash_index >= WASH_ORDER.size():
		return false
	var expected := WASH_ORDER[wash_index]
	if group != expected:
		hearts = maxi(0, hearts - 1)
		feedback = "Renk akmasını önlemek için açıktan koyuya ilerle."
		changed.emit()
		return false

	wash_index += 1
	if wash_index == WASH_ORDER.size():
		phase = PHASE_DRY
		feedback = "Temiz parçaları tek tek kurumaya as."
	else:
		feedback = "Sıradaki yükü seç."
	changed.emit()
	return true

func dry_current() -> bool:
	if phase != PHASE_DRY or dry_index >= GARMENTS.size():
		return false
	dry_index += 1
	if dry_index == GARMENTS.size():
		phase = PHASE_FOLD
		feedback = "Kuruyan parçaları düzgünce katla."
	else:
		feedback = GARMENTS[dry_index].name + " kurumaya hazır."
	changed.emit()
	return true

func fold_current() -> bool:
	if phase != PHASE_FOLD or fold_index >= GARMENTS.size():
		return false
	fold_index += 1
	if fold_index == GARMENTS.size():
		phase = PHASE_DELIVERY
		coins += calculate_payment()
		feedback = "Sipariş teslim edildi. Eline sağlık!"
	else:
		feedback = GARMENTS[fold_index].name + " sırada."
	changed.emit()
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

func current_garment() -> Dictionary:
	if garment_index >= GARMENTS.size():
		return {}
	return GARMENTS[garment_index]

func reset() -> void:
	phase = PHASE_FORMULA
	hearts = 3
	coins = 12
	stain_progress = 0
	selected_products.clear()
	stock = {"glycerin": 4, "liquid_soap": 6, "salt": 6, "vinegar": 5, "baking_soda": 5, "alcohol": 4}
	garment_index = 0
	sorted = {"white": [], "colored": [], "dark": []}
	wash_index = 0
	dry_index = 0
	fold_index = 0
	feedback = "Kurumuş kahve için iki ürünü doğru sırayla seç."
	changed.emit()

func _selected_product_names() -> String:
	if selected_products.is_empty():
		return "—"
	var names: Array[String] = []
	for product_id in selected_products:
		names.append(PRODUCTS[product_id].name)
	return " → ".join(names)
