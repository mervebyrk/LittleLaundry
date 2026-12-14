extends SceneTree
const Game = preload("res://scripts/game_state.gd")
const Save = preload("res://scripts/save_data.gd")
var failures := 0
var checks := 0
func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
func snapshot(game) -> Dictionary:
	var data := Save.to_dictionary(game)
	data.erase("coins")
	data.extensions.erase("supply_sort_job_v1")
	return data
func _init() -> void:
	var game = Game.new()
	check(not game.supply_sort_available(), "Starter supplies need no recovery work")
	game.coins = 0
	game.hearts = 0
	for id in Game.PRODUCTS: game.stock[id] = 0
	game.product_ads_used = 3
	game.product_ad_day = game.EconomyRules.local_day(int(Time.get_unix_time_from_system()))
	var normal = Game.new()
	Save.apply_dictionary(normal,JSON.parse_string(JSON.stringify(Save.to_dictionary(game))))
	game = normal
	var original := snapshot(game)
	check(game.supply_sort_available(), "Zero gold, zero stock, zero hearts and no ads can recover before washing")
	var previous_id := ""
	for round_index in range(10):
		check(game.start_supply_sort(), "A finite real job starts while supplies are unaffordable")
		var task: Dictionary = game.supply_sort_job()
		var id: String = task.id
		check(id != previous_id and not game.start_supply_sort(), "Identity is fresh and pending work cannot be replaced")
		if not previous_id.is_empty(): check(not game.shelve_supply_item(previous_id,0,game.supply_sort_item()), "Old job cannot advance new work")
		var target: String = game.supply_sort_item()
		var placed: Array[String] = []
		check(game.supply_sort_placed_items() == placed, "A new rack starts empty")
		var wrong := "towel" if target != "towel" else "shirt"
		check(not game.shelve_supply_item(id,0,wrong) and game.coins == round_index*5, "Wrong shelf has no reward, cost or progress")
		for step in range(3):
			target = game.supply_sort_item()
			check(game.shelve_supply_item(id,step,target), "Correct shelf advances one piece")
			placed.append(target)
			check(game.supply_sort_placed_items() == placed, "Rack displays exactly the items accepted so far")
			check(not game.shelve_supply_item(id,step,target), "Double tap cannot advance twice or repay")
			var restored = Game.new()
			check(Save.apply_dictionary(restored,JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))) and restored.supply_sort_job() == game.supply_sort_job(), "Job and reward survive JSON reload")
			check(restored.supply_sort_placed_items() == placed, "Reload reconstructs the same filled compartments")
			game = restored
		check(game.coins == (round_index+1)*5 and game.supply_sort_job().status == "completed", "Only third correct piece pays five")
		check(snapshot(game) == original, "Main basket, stock, quality, hearts and chapter untouched")
		previous_id = id
	check(game.coins == 50 and not game.supply_sort_available() and not game.start_supply_sort(), "Ten three-piece jobs reach both packages; no endless recovery offer")
	check(game.buy_product("glycerin") and game.buy_product("liquid_soap"), "Earned gold purchases both packages with no ad or free dose")
	check(game.coins == 0 and game.order_material_quote().gold == 0, "Purchased supplies remove deadlock")
	game.stock.glycerin = 0
	check(game.supply_sort_available(), "A later shortfall can offer recovery again")
	game.save_blocked = true
	check(not game.start_supply_sort(), "Protected save cannot start a job")
	game.save_blocked = false
	var now := int(Time.get_unix_time_from_system())
	game.wash_queue.start_job(game.completed_orders,"white","normal",now,60)
	check(not game.start_supply_sort(now), "Running machine cannot offer shelf recovery")
	game.wash_queue.jobs.clear()
	for phase in [Game.PHASE_SORT,Game.PHASE_WASH,Game.PHASE_DRY,Game.PHASE_FOLD,Game.PHASE_DELIVERY]:
		game.phase = phase
		check(not game.start_supply_sort(), "No shelf work outside care: " + phase)
	game.phase = Game.PHASE_FORMULA
	check(game.start_supply_sort(), "Care shortfall can restart")
	var id: String = game.supply_sort_job().id
	game.save_blocked = true
	check(not game.shelve_supply_item(id,0,game.supply_sort_item()), "Protected save cannot progress or pay")
	game.save_blocked = false
	game.save_extensions.supply_sort_job_v1.step = 0.5
	check(game.supply_sort_job().is_empty(), "Malformed fractional saved step rejected")
	print("Supply sort: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
