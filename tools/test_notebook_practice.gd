extends "res://tools/test_recovery_job.gd"
const Practice = preload("res://scripts/notebook_practice.gd")
const Catalog = preload("res://scripts/stain_catalog.gd")
func _init() -> void:
	var game = Game.new()
	game.coins = 0
	game.hearts = 0
	for id in game.stock: game.stock[id] = 0
	var before: Dictionary = Save.to_dictionary(game)
	check(Practice.begin("wine:set",game.chapters.eligible_content().recipes) == null,"Locked recipe cannot start practice")
	check(Practice.begin("coffee:missing",["coffee:missing"]) == null,"Invalid variant cannot fall back to default")
	var all: Array = []
	for base in Catalog.STAINS:
		for variant in base.variants: all.append(Catalog.variant_key(base.id,variant.id))
	for key in all:
		var practice = Practice.begin(key,all)
		check(practice != null,"Catalog variant has exercise: "+key)
		var expected_count := (2 if practice.recipe.product_one.is_empty() else 4)+int(practice.recipe.action_repeats)-1
		check(practice.moves.size() == expected_count,"Exact variant steps/repetitions: "+key)
		if practice.recipe.product_one.is_empty(): check(practice.current().step == 2,"Single product recipe skips empty first phase")
		while not practice.completed():
			var cursor: int = practice.cursor
			var current: Dictionary = practice.current()
			check(not practice.attempt(current.kind,"invalid",cursor) and practice.cursor == cursor,"Wrong choice keeps actual step")
			check(not practice.attempt("invalid",current.id,cursor),"Wrong input kind rejected")
			check(practice.attempt(current.kind,current.id,cursor),"Correct choice advances")
			check(not practice.attempt(current.kind,current.id,cursor),"Same old event cannot repeat a move")
		check(not practice.attempt("action","dab",practice.cursor),"Finished exercise cannot advance")
		check(Save.to_dictionary(game) == before,"Zero resource exercise leaves full saved state intact")
	check(Practice.begin("coffee:dried",game.chapters.eligible_content().recipes) != null,"Fresh game recipe is free before discovery")
	print("Notebook practice: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
