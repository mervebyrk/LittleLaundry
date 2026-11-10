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
func main_snapshot(game) -> Dictionary:
	var data: Dictionary = Save.to_dictionary(game)
	data.erase("coins")
	data.erase("extensions")
	# Empty objective arrays normalize on reload; compare semantic chapter state.
	data.chapters = game.chapter_summary()
	return data
func _init() -> void:
	var game = Game.new()
	game.coins = 0
	game.hearts = 0
	game.next_life_at = int(Time.get_unix_time_from_system()) + 7200
	for id in Game.PRODUCTS: game.stock[id] = 0
	var original := main_snapshot(game)
	check(game.start_recovery_job(), "Zero resources, no machine: can start")
	check(game.coins == 0 and main_snapshot(game) == original, "Starting grants nothing and preserves main order")
	check(not game.start_recovery_job(), "Active job cannot be replaced")
	var task: Dictionary = game.recovery_job()
	var id: String = task.id
	check(not game.match_recovery_sock(id, 0, (game.recovery_pattern() + 1) % 3), "Wrong match earns nothing")
	check(game.coins == 0 and game.recovery_job().step == 0, "Wrong match has no cost or progress")
	check(not game.match_recovery_sock("different", 0, game.recovery_pattern()), "Foreign identity rejected")
	for step in range(3):
		var expected: int = game.recovery_pattern()
		check(game.match_recovery_sock(id, step, expected), "Correct pair advances")
		check(not game.match_recovery_sock(id, step, expected), "Repeated old-step callback rejected")
		check(game.coins == (5 if step == 2 else 0), "Gold only on final pair")
		var copy = Game.new()
		Save.apply_dictionary(copy, JSON.parse_string(JSON.stringify(Save.to_dictionary(game))))
		check(copy.recovery_job() == game.recovery_job() and copy.coins == game.coins, "Every step/reward survives JSON reload")
		game = copy
	check(game.recovery_job().status == "completed" and game.coins == 5, "One completed job earns exactly five")
	check(main_snapshot(game) == original, "No stock, life, main order, chapter or care mutation")
	check(not game.match_recovery_sock(id, 2, 0) and game.coins == 5, "Completed callbacks cannot repay")
	check(game.start_recovery_job() and game.recovery_job().id != id, "New job requires explicit start and fresh identity")
	check(not game.match_recovery_sock(id, 0, game.recovery_pattern()), "Previous job cannot advance next job")
	# From absolute zero, ten completed jobs fund BOTH initial required packages.
	game = Game.new()
	game.coins = 0
	game.hearts = 0
	for product in Game.PRODUCTS: game.stock[product] = 0
	for index in range(10):
		check(game.start_recovery_job(), "No daily recovery cap")
		for step in range(3):
			var current: Dictionary = game.recovery_job()
			check(game.match_recovery_sock(current.id, step, game.recovery_pattern()), "Recovery completion")
	check(game.coins == 50 and game.hearts == 0, "Ten jobs earn first two packages without lives")
	check(game.buy_product("glycerin") and game.buy_product("liquid_soap"), "Recovery gold spends in real product wallet")
	check(game.coins == 0 and game.stock.glycerin == 4 and game.stock.liquid_soap == 6, "Real package quantities after recovery")
	check(game.order_material_quote().gold == 0, "First main order now has all materials")
	game.known_fabrics.assign(["cotton"])
	game.phase = Game.PHASE_FORMULA
	game.toggle_product("glycerin")
	check(game.apply_formula() and game.stock.glycerin == 3, "Existing main job continues with purchased material")
	for product_id in Game.PRODUCTS:
		var recovered = Game.new()
		recovered.legacy_free_play = true # Isolate affordability from chapter access.
		recovered.coins = 0
		recovered.hearts = 0
		recovered.stock[product_id] = 0
		var jobs := ceili(float(Game.PRODUCTS[product_id].price) / 5.0)
		for index in range(jobs):
			recovered.start_recovery_job()
			for step in range(3):
				var task_id: String = recovered.recovery_job().id
				recovered.match_recovery_sock(task_id, step, recovered.recovery_pattern())
		check(recovered.buy_product(product_id) and recovered.stock[product_id] == Game.PRODUCTS[product_id].doses, "Finite recovery jobs buy package: " + product_id)
	var corrupted: Array = [null, [], {"version":1}, {"version":1,"id":"a".repeat(32),"step":3,"status":"active","reward":5}, {"version":1,"id":"a".repeat(32),"step":0.5,"status":"active","reward":5}, {"version":1,"id":"a".repeat(32),"step":0,"status":"active","reward":500}]
	for value in corrupted:
		game.save_extensions["recovery_sock_job_v1"] = value
		check(game.recovery_job().is_empty() and not game.match_recovery_sock("a".repeat(32), 0, 0), "Malformed extension cannot grant reward")
	game.save_blocked = true
	check(not game.start_recovery_job(), "Protected save cannot create unsavable progress")
	print("Recovery job: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
