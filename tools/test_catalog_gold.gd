extends SceneTree

const Game = preload("res://scripts/game_state.gd")
const Service = preload("res://scripts/monetization_service.gd")
const Save = preload("res://scripts/save_data.gd")
var checks := 0
var failures := 0

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)

func _init() -> void:
	var game := Game.new()
	var store := Service.new()
	var chapters := game.chapters.to_dictionary()
	var job_id := game.order_job_id
	var stock := game.stock.duplicate()
	for row in [["product", "glycerin", 30], ["equipment", "magnifier_lamp", 220], ["decor", "lavender_vase", 18]]:
		var quote := game.workshop_item_quote(row[0], row[1])
		check(quote == {"price": row[2], "balance": 12, "missing": row[2] - 12}, "Live catalog price and shortage: " + row[1])
	check(game.workshop_item_quote("product", "lemon").is_empty(), "Locked recipes do not offer a shortcut")
	check(game.workshop_item_quote("decor", "missing").is_empty(), "Unknown items cannot be quoted")
	game.stock.glycerin = game.shelf_capacity("glycerin")
	check(game.workshop_item_quote("product", "glycerin").is_empty(), "A full shelf cannot be quoted")
	game.stock = stock.duplicate()
	game.save_blocked = true
	check(game.workshop_item_quote("decor", "lavender_vase").is_empty(), "Protected save cannot start a quote")
	game.save_blocked = false

	var results: Array[Array] = []
	store.purchase_resolved.connect(func(id: String, outcome: String) -> void: results.append([id, outcome]))
	check(not store.request_purchase("gold_250"), "Disconnected provider does not start checkout")
	store.store_available = true
	check(not store.request_purchase("gold_250"), "Provider must supply a price")
	store.localized_prices["gold_250"] = "1,49 €"
	check(store.request_purchase("gold_250"), "Sandbox quote starts a priced request")
	var cancelled: String = store.purchase_request().id
	check(not store.request_purchase("gold_250"), "Repeated input cannot start a second checkout")
	check(store.resolve_purchase_failure(cancelled, true) and results.back() == [cancelled, "cancelled"], "Cancellation resolves only the active checkout")
	check(store.request_purchase("gold_250"), "A new checkout can be started")
	var failed: String = store.purchase_request().id
	check(failed != cancelled and not store.resolve_purchase_failure(cancelled, false), "Old callback cannot close the next checkout")
	check(store.resolve_purchase_failure(failed, false) and results.back() == [failed, "failed"], "Failure reports a terminal result")
	check(game.coins == 12 and game.stock == stock and game.equipment.is_empty() and game.workshop_decor().owned.is_empty(), "Cancel and failure grant nothing")
	check(store.request_purchase("gold_250"), "Success attempt requests the same pack")
	var success: String = store.purchase_request().id
	check(store.fulfill_verified_purchase(game, "gold_250", "sandbox-99-1", success), "Verified sandbox result credits the wallet")
	check(results.back() == [success, "completed"] and store.purchase_request().is_empty(), "Receipt resolves its request")
	check(not store.fulfill_verified_purchase(game, "gold_250", "sandbox-99-1", success) and results.size() == 3, "Duplicate receipt cannot pay or resolve again")
	check(game.coins == 262 and game.stock == stock and game.equipment.is_empty() and game.workshop_decor().owned.is_empty(), "Gold does not buy or award the selected item")
	check(game.chapters.to_dictionary() == chapters and game.order_job_id == job_id, "Gold does not change the active order or chapter")
	check(game.workshop_item_quote("equipment", "magnifier_lamp").missing == 0, "Funded equipment quote recomputes immediately")
	var restored := Game.new()
	check(Save.apply_dictionary(restored, JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))), "Wallet and claim ID serialize to the normal save")
	check(restored.coins == 262 and not store.fulfill_verified_purchase(restored, "gold_250", "sandbox-99-1"), "Restored wallet rejects the original receipt")
	check(restored.buy_equipment("magnifier_lamp") and restored.coins == 42, "Explicit catalog purchase uses the existing gold price")
	check(restored.workshop_item_quote("equipment", "magnifier_lamp").is_empty(), "Owned equipment is no longer quoted")
	store.free()
	print("Catalog gold: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
