class_name LaundrySaveData
extends RefCounted

const SAVE_PATH := "user://little_laundry_save.json"
const SAVE_VERSION := 2

static func to_dictionary(game) -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"coins": game.coins,
		"stock": game.stock.duplicate(true),
		"discovered_stains": game.discovered_stains.duplicate(),
		"completed_orders": game.completed_orders,
	}

static func apply_dictionary(game, data: Dictionary) -> void:
	game.coins = maxi(0, int(data.get("coins", game.coins)))
	game.completed_orders = maxi(0, int(data.get("completed_orders", game.completed_orders)))
	var saved_stock: Dictionary = data.get("stock", {})
	for product_id in game.PRODUCTS:
		if saved_stock.has(product_id):
			var max_doses: int = game.PRODUCTS[product_id].doses * 2
			game.stock[product_id] = clampi(int(saved_stock[product_id]), 0, max_doses)
	var saved_stains: Array = data.get("discovered_stains", [])
	game.discovered_stains.clear()
	for stain_id in saved_stains:
		if _is_known_stain(game, str(stain_id)) and not game.discovered_stains.has(str(stain_id)):
			game.discovered_stains.append(str(stain_id))

static func save_to_disk(game) -> bool:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(to_dictionary(game)))
	return true

static func load_from_disk(game) -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return false
	apply_dictionary(game, parsed)
	return true

static func _is_known_stain(game, stain_id: String) -> bool:
	for stain in game.STAIN_ATLAS:
		if stain.id == stain_id:
			return true
	return false
