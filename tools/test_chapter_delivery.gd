extends SceneTree
const Game = preload("res://scripts/game_state.gd")
const Save = preload("res://scripts/save_data.gd")
var failures := 0
func check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		push_error(message)

# Public game actions only, with an explicit clock for timed machine completion.
func finish_care(game) -> void:
	for care_tick in range(512):
		if game.phase not in [Game.PHASE_FEEL, Game.PHASE_FORMULA, Game.PHASE_PREPARE]: return
		var before := [game.phase, game.stain_index, game.stain_step, game.stain_action_count, game.stock.duplicate()]
		if game.phase == Game.PHASE_FEEL:
			game.perform_fabric_test("pinch")
			game.identify_fabric(game.current_stain().fabric)
		elif game.phase == Game.PHASE_PREPARE:
			game.flip_garment()
		else:
			var stain: Dictionary = game.current_stain()
			match game.stain_step:
				Game.STAIN_PRODUCT_ONE:
					game.toggle_product(stain.product_one)
					game.apply_formula()
				Game.STAIN_ACTION_ONE: game.perform_stain_action(stain.action_one)
				Game.STAIN_PRODUCT_TWO:
					game.toggle_product(stain.product_two)
					game.apply_formula()
				Game.STAIN_ACTION_TWO: game.perform_stain_action(stain.action_two)
				Game.STAIN_COMPLETE: game.continue_from_formula()
		var after := [game.phase, game.stain_index, game.stain_step, game.stain_action_count, game.stock.duplicate()]
		if before == after:
			check(false,"Care helper cannot progress; missing stock or invalid action: " + game.feedback)
			return
	check(false,"Care helper exceeded its finite step limit")

func finish_basket(game) -> void:
	for garment in game.active_garments():
		game.sort_current(garment.group)
	var now := int(Time.get_unix_time_from_system())
	for group in game.active_wash_order():
		game.select_wash_group(group, now)
		game.run_wash_program(game.load_program(group), now)
		game.refresh_time(now + 1000)
		now += 1001
	for garment in game.active_garments():
		game.dry_current(garment.dry_method)

func deliver(game) -> void:
	for garment in game.active_garments():
		for direction in garment.fold:
			game.fold_current(direction)

func _init() -> void:
	var game = Game.new()
	var id: String = game.order_job_id
	check(not id.is_empty(), "Fresh order has stable job identity")
	finish_care(game)
	check(game.chapter_summary().index == 0, "Cleaning alone does not unlock a chapter")
	finish_basket(game)
	check(game.chapter_summary().index == 0, "Wash/dry alone does not unlock a chapter")
	var resumed = Game.new()
	Save.apply_dictionary(resumed, JSON.parse_string(JSON.stringify(Save.to_dictionary(game))))
	check(resumed.order_job_id == id, "JSON resume preserves job identity")
	resumed.order_assist = true
	resumed.piece_quality[0] = 0
	deliver(resumed)
	check(resumed.last_payment == 0 and resumed.chapter_summary().index == 1, "Low quality assisted delivery still opens next chapter")
	check(not resumed.last_chapter_change.is_empty() and resumed.last_chapter_change.before.index == 0 and resumed.last_chapter_change.after.index == 1, "Result includes before/after chapter transition")
	var snapshot: Dictionary = resumed.chapters.to_dictionary()
	check(not resumed.fold_current("up"), "Repeated fold callback is rejected after delivery")
	check(resumed.chapters.to_dictionary() == snapshot, "Repeated callback cannot progress chapter twice")
	var reloaded = Game.new()
	Save.apply_dictionary(reloaded, JSON.parse_string(JSON.stringify(Save.to_dictionary(resumed))))
	check(reloaded.chapter_summary() == resumed.chapter_summary(), "Delivery progress survives JSON save/load")
	check(not reloaded.last_chapter_change.is_empty() and reloaded.last_chapter_change.after.chapter_id == resumed.last_chapter_change.after.chapter_id, "Receipt transition survives resume")
	reloaded.reset()
	check(reloaded.order_job_id != id and reloaded.last_chapter_change.is_empty(), "New order gets fresh identity and clears last receipt")
	check(reloaded.chapter_summary().index == 1, "New order preserves unlocked chapter")
	var abandoned = Game.new()
	finish_care(abandoned)
	abandoned.reset()
	check(abandoned.chapter_summary().index == 0, "Abandoning treated order does not count delivery")
	var skipped = Game.new()
	skipped.phase = Game.PHASE_FOLD
	deliver(skipped)
	check(skipped.chapter_summary().index == 0, "Dev-skipped treatment/wash/dry cannot count as completed content")
	var wrong = Game.new()
	wrong.set_order(["white_shirt"], [{"id": "coffee", "variant": "fresh", "piece": 0}])
	finish_care(wrong)
	finish_basket(wrong)
	deliver(wrong)
	check(wrong.chapter_summary().index == 0, "Real delivery of wrong variant does not open chapter")
	var chain = Game.new()
	# This goal-only fixture is stocked explicitly; the starter-economy test
	# separately proves real paid progression without injected supplies.
	for product_id in Game.PRODUCTS: chain.stock[product_id] = int(Game.PRODUCTS[product_id].doses)
	chain.dev_infinite_stock = true
	finish_care(chain)
	finish_basket(chain)
	deliver(chain)
	for key in ["oil:cotton", "wine:fresh", "grass:denim", "mud:denim", "ink:silk", "oil:wool"]:
		chain.reset()
		var recipe: Dictionary = chain.StainCatalog.variant(key.get_slice(":", 0), key.get_slice(":", 1))
		chain.set_order([recipe.garment_type], [{"id": key.get_slice(":", 0), "variant": key.get_slice(":", 1), "piece": 0}])
		chain.phase = Game.PHASE_FEEL
		finish_care(chain)
		finish_basket(chain)
		deliver(chain)
	check(chain.chapter_summary().index == 4 and chain.chapter_summary().completed == 2, "Actual silk program/shade and wool flat care satisfy their goals")
	chain.reset()
	chain.set_order(["white_shirt", "jeans", "silk_blouse"], [{"id": "coffee", "variant": "dried", "piece": 0}])
	chain.phase = Game.PHASE_FEEL
	finish_care(chain)
	finish_basket(chain)
	deliver(chain)
	check(chain.chapter_summary().index == 5, "Actual three-fabric basket unlocks advanced chapter")
	for key in ["sweat:cotton", "rust:cotton", "wine:set"]:
		chain.reset()
		var recipe: Dictionary = chain.StainCatalog.variant(key.get_slice(":", 0), key.get_slice(":", 1))
		chain.set_order([recipe.garment_type], [{"id": key.get_slice(":", 0), "variant": key.get_slice(":", 1), "piece": 0}])
		chain.phase = Game.PHASE_FEEL
		finish_care(chain)
		finish_basket(chain)
		deliver(chain)
	check(chain.chapter_summary().finished, "All six chapters complete through real care/delivery actions")
	print("PASS: real delivery, care evidence, resume, low quality, deduplication and cancellation" if failures == 0 else "FAIL: chapter delivery")
	quit(1 if failures else 0)
