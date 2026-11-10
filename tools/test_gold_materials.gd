extends SceneTree
const Game = preload("res://scripts/game_state.gd")
const Save = preload("res://scripts/save_data.gd")
var failures := 0
var checks := 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _init() -> void:
	var game = Game.new()
	var expected_starter := {"glycerin": 4, "liquid_soap": 6}
	for id in Game.PRODUCTS:
		check(game.stock.has(id) and game.stock[id] == int(expected_starter.get(id, 0)), "Fresh starter stock is explicit: " + id)
	var saved := Save.to_dictionary(game)
	saved.stock.glycerin = 19
	saved.stock.salt = 7
	var restored = Game.new()
	check(Save.apply_dictionary(restored, saved) and restored.stock.glycerin == 19 and restored.stock.salt == 7, "Valid saved stock overlays fresh defaults")
	var zero_save: Dictionary = Save.to_dictionary(game)
	for product_id in Game.PRODUCTS: zero_save.stock[product_id] = 0
	check(Save.apply_dictionary(restored, JSON.parse_string(JSON.stringify(zero_save))) and restored.stock.glycerin == 0 and restored.stock.liquid_soap == 0, "Saved zero doses are not silently replenished")
	var old_save: Dictionary = Save.to_dictionary(game)
	old_save.version = 7
	for product_id in Game.PRODUCTS: old_save.stock[product_id] = int(Game.PRODUCTS[product_id].doses)
	check(Save.apply_dictionary(restored, old_save) and restored.stock.lemon == 2 and restored.stock.oxygen_bleach == 5, "Legacy stocked products survive new starter defaults")
	var other = Game.new()
	other.stock.glycerin = 0
	check(game.stock.glycerin == 4, "Fresh instances do not share mutable stock")
	game.coins = 1000
	for id in Game.PRODUCTS:
		game.stock[id] = 0
		var accessible: bool = game.chapters.available("products").has(id)
		var before: int = game.coins
		check(game.buy_product(id) == accessible, "Chapter access: " + id)
		check(game.coins == before - (int(Game.PRODUCTS[id].price) if accessible else 0), "Gold only on accepted purchase: " + id)
		check(game.stock[id] == (int(Game.PRODUCTS[id].doses) if accessible else 0), "Stock only on accepted purchase: " + id)
	var stock: Dictionary = game.stock.duplicate()
	var balance: int = game.coins
	check(not game.buy_product("missing") and game.stock == stock and game.coins == balance, "Unknown product cannot mutate wallet")
	game.coins = 0
	game.stock.glycerin = 0
	check(not game.buy_product("glycerin") and game.stock.glycerin == 0 and game.coins == 0, "Insufficient funds atomic")
	game.coins = 100
	game.stock.glycerin = game.shelf_capacity("glycerin")
	check(not game.buy_product("glycerin") and game.coins == 100, "Full shelf purchase rejected")
	game.legacy_free_play = true
	for id in Game.PRODUCTS:
		game.stock[id] = 0
		game.coins = 1000
		check(game.buy_product(id), "Legacy preserved access: " + id)
	# Explicit completed-goal fixtures verify each chapter's ten product rights.
	game.legacy_free_play = false
	var matched := {}
	var processed: Array[String] = []
	var available: Array[String] = []
	for chapter in game.chapters.CHAPTERS:
		check(game.chapters.apply_dictionary({"version": 1, "matched_jobs": matched, "processed_jobs": processed}), "Chapter fixture accepted")
		for id in chapter.products:
			if not available.has(id): available.append(id)
		for id in Game.PRODUCTS:
			check(game.product_unlocked(id) == available.has(id), "Product access by chapter: " + str(chapter.id) + ":" + str(id))
		for objective in chapter.objectives:
			var job := "fixture-" + str(objective.id)
			matched[objective.id] = [job]
			processed.append(job)
	game.legacy_free_play = true
	# An independent recipe oracle checks all one/two-step variants and prices.
	for stain in Game.StainCatalog.STAINS:
		for variant in stain.variants:
			game.set_order([variant.garment], [{"id": stain.id, "variant": variant.id, "piece": 0}])
			game.phase = Game.PHASE_FEEL
			for id in Game.PRODUCTS: game.stock[id] = 0
			var demand := {}
			for id in [variant.product_one, variant.product_two]:
				if not str(id).is_empty(): demand[id] = int(demand.get(id, 0)) + 1
			var cost := 0
			for id in demand: cost += int(Game.PRODUCTS[id].price)
			var quote: Dictionary = game.order_material_quote()
			check(quote.items.size() == demand.size() and quote.gold == cost, "Recipe/package cost: " + str(stain.id) + ":" + str(variant.id))
			for item in quote.items:
				check(item.needed == demand[item.product_id] and item.packs == 1, "Recipe dose, no empty products")
	game.set_order(["white_shirt"], [{"id":"coffee", "variant":"dried", "piece":0}])
	game.phase = Game.PHASE_FORMULA
	game.stain_step = Game.STAIN_ACTION_ONE
	var quote: Dictionary = game.order_material_quote()
	check(quote.items.size() == 1 and quote.items[0].product_id == "liquid_soap", "Applied first dose not charged twice")
	game.stain_step = Game.STAIN_ACTION_TWO
	check(game.order_material_quote().items.is_empty(), "Applied second dose not charged twice")
	game.phase = Game.PHASE_WASH
	check(game.order_material_quote().gold == 0, "Wash has no pending main recipe costs")
	var stains: Array[Dictionary] = []
	for i in range(7): stains.append({"id":"coffee", "variant":"fresh", "piece":0})
	game.set_order(["white_shirt"], stains)
	game.phase = Game.PHASE_FEEL
	game.stock.liquid_soap = 0
	quote = game.order_material_quote()
	check(quote.items.size() == 1 and quote.items[0].needed == 7 and quote.items[0].packs == 2 and quote.gold == 40, "Seven doses need two full six-dose packs")
	check(is_equal_approx(quote.dose_value, 70.0 / 3.0), "Fractional consumption value distinct from cash")
	game.stock.liquid_soap = 6
	check(game.order_material_quote().gold == 20, "Existing stock reduces checkout cost")
	var snapshot: Dictionary = Save.to_dictionary(game)
	var resumed = Game.new()
	Save.apply_dictionary(resumed, JSON.parse_string(JSON.stringify(snapshot)))
	check(resumed.order_material_quote() == game.order_material_quote(), "Quote survives save reload without new state")
	print("Gold materials: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
