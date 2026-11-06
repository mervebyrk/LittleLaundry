extends SceneTree
const Chapters = preload("res://scripts/chapter_progression.gd")
const Generator = preload("res://scripts/order_generator.gd")
const Catalog = preload("res://scripts/stain_catalog.gd")
const Game = preload("res://scripts/game_state.gd")
const Dev = preload("res://scripts/dev_tools.gd")
const Save = preload("res://scripts/save_data.gd")
var failures := 0
func expect(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func receipt(order: Dictionary, id: String) -> Dictionary:
	var pieces: Array[Dictionary] = []
	for garment_id in order.garments:
		var garment: Dictionary = Catalog.garment(garment_id)
		pieces.append({"garment": garment.id, "fabric": garment.fabric, "group": garment.group,
			"program": "delicate" if garment.delicate else "normal", "dry_method": garment.dry_method})
	for entry in order.stains:
		var piece: Dictionary = pieces[entry.piece].duplicate()
		piece.recipe = Catalog.variant_key(entry.id, entry.variant)
		pieces.append(piece)
	return {"job_id": id, "kind": "main", "status": "delivered", "pieces": pieces}

func _init() -> void:
	var generated := 0
	for seed in range(200):
		var chapters := Chapters.new()
		var known_fabrics: Array[String] = []
		var counts := {}
		var cleaned: Array[String] = []
		var delivered := 0
		while not chapters.summary().finished and delivered < 20:
			var access := Generator.eligible_content(chapters)
			var order := Generator.generate_for_chapter(chapters, seed + delivered * 17, counts, known_fabrics, cleaned)
			expect(not order.is_empty(), "Every required objective has an eligible order")
			if order.is_empty():
				break
			expect(order == Generator.generate_for_chapter(chapters, seed + delivered * 17, counts, known_fabrics, cleaned), "Same chapter/state/seed gives identical basket")
			for garment in order.garments:
				expect(access.garments.has(garment), "No locked filler garment: " + garment)
			for entry in order.stains:
				expect(access.recipes.has(Catalog.variant_key(entry.id, entry.variant)), "No locked recipe")
				var recipe: Dictionary = Catalog.variant(entry.id, entry.variant)
				expect(order.garments[entry.piece] == recipe.garment_type, "Recipe points at its actual garment")
				var key: String = Catalog.variant_key(entry.id, entry.variant)
				if not cleaned.has(key):
					cleaned.append(key)
				counts[entry.id] = int(counts.get(entry.id, 0)) + 1
			for garment in order.garments:
				var fabric: String = Catalog.garment(garment).fabric
				if not known_fabrics.has(fabric):
					known_fabrics.append(fabric)
			expect(chapters.record_delivery(receipt(order, "%d-%d" % [seed, delivered])), "Guaranteed order makes actual objective progress")
			delivered += 1
			generated += 1
		expect(chapters.summary().finished and delivered <= 12, "All chapters finish in a bounded sequence")
		var free := Generator.generate_for_chapter(chapters, seed, counts, known_fabrics, cleaned)
		expect(not free.is_empty() and free.objective_id.is_empty(), "Final chapter allows repeat work without a fake objective")
	var game = Game.new()
	game.completed_orders = 999
	game.reset()
	expect(game.order_objective_id == "coffee_delivery" and game.order_garments == ["white_shirt"], "Order count alone never introduces locked content")
	var active: Dictionary = Save.to_dictionary(game)
	game.chapters.record_delivery(receipt(Generator.generate_for_chapter(game.chapters, 4, {}), "external"))
	expect(game.order_job_id == active.order_job_id and game.order_stains == active.order_stains and game.order_garments == active.order_garments, "Opening a chapter does not regenerate the active basket")
	var resumed = Game.new()
	Save.apply_dictionary(resumed, JSON.parse_string(JSON.stringify(Save.to_dictionary(game))))
	expect(resumed.order_job_id == game.order_job_id and resumed.order_objective_id == game.order_objective_id and resumed.order_stains == game.order_stains, "Resume preserves the offered order and its stable target")
	var developer = Game.new()
	var previous_job: String = developer.order_job_id
	var previous_coins: int = developer.coins
	expect(Dev.complete_chapter_objective(developer, "coffee_delivery"), "Debug completes a current objective")
	expect(developer.chapter_summary().index == 1 and developer.order_job_id == previous_job and developer.coins == previous_coins, "Debug target changes no gold and does not replace an active basket")
	Dev.jump_to_stage(developer, 5)
	expect(developer.chapter_summary().index == 5 and developer.order_objective_id == "sweat_delivery", "Developer chapter jump uses the real target-aware generator")
	var cancelled = Game.new()
	var target: String = cancelled.order_objective_id
	for _repeat in range(20):
		cancelled.reset()
		expect(cancelled.order_objective_id == target and cancelled.chapters.current_index() == 0, "New seeds cannot skip a required objective")
	print("PASS: ", generated, " guaranteed orders across 200 seeds, all chapters, access boundaries, determinism and resume" if failures == 0 else "FAIL: chapter orders")
	quit(1 if failures else 0)
