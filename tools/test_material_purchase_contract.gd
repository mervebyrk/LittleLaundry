extends SceneTree
const Game = preload("res://scripts/game_state.gd")
const Save = preload("res://scripts/save_data.gd")
var checks := 0
var failures := 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func state(game) -> Array:
	return [game.coins,game.stock.duplicate(),game.order_job_id,game.chapters.to_dictionary(),game.order_economy_ledger()]
func _init() -> void:
	for id in Game.PRODUCTS:
		var game := Game.new()
		game.legacy_free_play = true # All ten previously acquired rights fixture.
		var product: Dictionary = Game.PRODUCTS[id]
		var cap: int = game.shelf_capacity(id)
		game.stock[id] = cap-int(product.doses)
		game.coins = int(product.price)
		check(game.buy_product(id,game.order_job_id) and game.stock[id] == cap and game.coins == 0,"Exact capacity and exact funds: " + id)
		game.coins = 1000
		var before := state(game)
		check(not game.buy_product(id,game.order_job_id) and state(game) == before,"Full shelf remains atomic: " + id)
		game.stock[id] = cap-int(product.doses)+1
		before = state(game)
		check(not game.buy_product(id,game.order_job_id) and state(game) == before,"Whole package never partially fits: " + id)
		game.stock[id] = 0
		game.coins = int(product.price)-1
		before = state(game)
		check(not game.buy_product(id,game.order_job_id) and state(game) == before,"One gold short is atomic: " + id)
		game.coins = 1000
		before = state(game)
		check(not game.buy_product(id,"obsolete-basket") and state(game) == before,"Old quote cannot charge current basket: " + id)
		game.save_blocked = true
		check(not game.buy_product(id) and not game.buy_product(id,game.order_job_id) and state(game) == before,"Protected save refuses all purchase callers: " + id)
	var buyer := Game.new()
	buyer.stock.glycerin = 0
	buyer.coins = 100
	var old: String = buyer.order_job_id
	check(buyer.buy_product("glycerin",old),"Current basket package succeeds")
	var restored := Game.new()
	check(Save.apply_dictionary(restored,JSON.parse_string(JSON.stringify(Save.to_dictionary(buyer)))) and restored.stock.glycerin == 4 and restored.coins == 70,"Purchased pack persists without a second charge")
	buyer.phase = Game.PHASE_FORMULA
	buyer.toggle_product("glycerin")
	check(buyer.apply_formula() and buyer.stock.glycerin == 3,"Main care consumes exactly one purchased dose")
	check(buyer.reset() and buyer.stock.glycerin == 3 and buyer.coins == 70,"Cancelling a treated basket refunds neither used dose nor package")
	var unchanged := state(buyer)
	check(not buyer.buy_product("glycerin",old) and state(buyer) == unchanged,"Old purchase remains rejected after cancellation")
	for phase in [Game.PHASE_FEEL,Game.PHASE_FORMULA,Game.PHASE_PREPARE]:
		var main := Game.new()
		main.phase = phase
		main.side_task_stain_index = 0
		var stock: Dictionary = main.stock.duplicate()
		var demand: Dictionary = main.order_material_demand()
		check(not main.apply_side_product("liquid_soap") and main.stock == stock and main.order_material_demand() == demand,"Side dose cannot consume active main-care reserve")
		check(not main.start_recovery_job() and main.stock == stock,"Sock job unavailable during main care")
	var protected := Game.new()
	protected.coins = 100
	var payload := Save.to_dictionary(protected)
	payload.version = 999
	var path := "/tmp/ll-material-future-save.json"
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(payload))
	file = null
	check(not Save.load_from_disk(protected,path) and protected.save_blocked,"Real future save enters protection mode")
	var original := FileAccess.get_file_as_string(path)
	unchanged = state(protected)
	check(not protected.buy_product("glycerin") and state(protected) == unchanged,"Protected disk load cannot spend funds")
	check(not Save.save_to_disk(protected,path) and FileAccess.get_file_as_string(path) == original,"Future file stays byte-for-byte unchanged")
	print("Material purchase contract: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
