extends SceneTree

const Game = preload("res://scripts/game_state.gd")
const Save = preload("res://scripts/save_data.gd")

var checks := 0
var failures := 0

func expect(value: bool, description: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(description)

func _initialize() -> void:
	var game := Game.new()
	var catalog := game.EconomyRules.WORKSHOP_DECOR
	expect(catalog.size() == 3, "Three pilot decor items")
	expect(game.workshop_decor().owned.is_empty() and game.workshop_decor().placed == "", "Old saves can start with an empty table")
	expect(not game.buy_workshop_decor("lavender_vase") and game.coins == 12, "Insufficient gold leaves the wallet unchanged")
	expect(not game.buy_workshop_decor("unknown") and not game.place_workshop_decor("unknown"), "Unknown items cannot be bought or placed")
	expect(not game.place_workshop_decor("lavender_vase"), "An unowned item cannot be placed")

	var old_save := Save.to_dictionary(game)
	old_save.version = 7
	old_save.completed_orders = 3
	old_save.coins = 100
	old_save.equipment = ["cat_cushion", "stain_drawer"]
	old_save.erase("extensions")
	expect(Save.apply_dictionary(game, old_save), "Legacy save migrates without the decor extension")
	expect(game.has_equipment("cat_cushion") and game.has_equipment("stain_drawer"), "Legacy equipment stays owned")
	var job := game.order_job_id
	var stock := game.stock.duplicate()
	var chapters := game.chapters.to_dictionary()
	for id in catalog:
		var before := game.coins
		expect(game.buy_workshop_decor(id) and game.coins == before - int(catalog[id].price), "Each item charges its own gold price")
		expect(not game.buy_workshop_decor(id) and game.coins == before - int(catalog[id].price), "Repeated purchase cannot spend again")
		expect(game.place_workshop_decor(id) and game.workshop_decor().placed == id, "Each owned item can replace the one on the table")
		expect(not game.place_workshop_decor(id), "Placing the same item again makes no change")
	expect(game.coins == 12 and game.workshop_decor().owned.size() == 3, "All purchases use a single wallet")
	expect(game.order_job_id == job and game.stock == stock and game.chapters.to_dictionary() == chapters, "Decor does not affect active work or chapter eligibility")

	var restored := Game.new()
	var snapshot: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))
	expect(Save.apply_dictionary(restored, snapshot), "Save can restore all purchased decor")
	expect(restored.workshop_decor() == game.workshop_decor() and restored.coins == game.coins, "Owned and placed items round-trip with wallet")
	expect(restored.has_equipment("cat_cushion") and restored.has_equipment("stain_drawer"), "Decor and older rights coexist")
	expect(restored.place_workshop_decor("") and restored.workshop_decor().placed.is_empty(), "Remove clears the table")
	expect(restored.workshop_decor().owned.size() == 3 and restored.coins == game.coins, "Remove keeps ownership and does not refund gold")
	restored.save_blocked = true
	expect(not restored.place_workshop_decor("lavender_vase") and not restored.buy_workshop_decor("lavender_vase"), "Blocked saves cannot change decor")

	restored.save_extensions["workshop_decor_v1"] = {"owned": [17, "gingham_linen", "gingham_linen"], "placed": "notions_basket"}
	expect(restored.workshop_decor().owned == ["gingham_linen"] and restored.workshop_decor().placed.is_empty(), "Invalid ownership and unowned placement are ignored")
	print("Workshop decor model: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
