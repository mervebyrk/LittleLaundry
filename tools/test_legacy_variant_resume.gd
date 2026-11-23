extends "res://tools/test_recovery_job.gd"
func _init() -> void:
	var now := int(Time.get_unix_time_from_system())
	for index in range(Game.STAIN_ATLAS.size()):
		var base: Dictionary = Game.STAIN_ATLAS[index]
		for variant in base.variants:
			var key: String = base.id+":"+variant.id
			var recipe: Dictionary = Game.StainCatalog.variant(base.id,variant.id)
			for step in range(4):
				var game = Game.new()
				game.completed_orders = 2
				for id in game.stock: game.stock[id] = 4
				wash(game,now,120)
				var data: Dictionary = Save.to_dictionary(game)
				data.side_task_stain_index = index
				data.side_task_recipe_id = key
				data.side_task_step = step
				data.side_task_action_count = int(recipe.action_repeats)-1 if step == 3 else 0
				var loaded: bool = Save.apply_dictionary(game,JSON.parse_string(JSON.stringify(data)))
				check(loaded,"Valid historical recipe snapshot loads: "+key)
				if not loaded: continue
				var expected_step: int = 2 if recipe.product_one.is_empty() and step < 2 else step
				check(game.current_side_stain().variant == variant.id,"Historical exact variant preserved: "+key)
				check(game.side_task_step == expected_step,"Empty first recipe phase is skipped")
				check(game.side_task_action_count == int(data.side_task_action_count),"Saved final repetition count preserved")
				check(Save.to_dictionary(game).side_task_recipe_id == key,"Save roundtrip cannot rewrite variant")
				var restored = Game.new()
				check(Save.apply_dictionary(restored,JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))) and restored.current_side_stain().variant == variant.id,"Second JSON restore keeps exact recipe")
				game = restored
				var stock: Dictionary = game.stock.duplicate()
				var balance: int = game.coins
				var primary := main_snapshot(game)
				var expected_doses := {}
				for pair in [[0,recipe.product_one],[2,recipe.product_two]]:
					if int(pair[0]) >= expected_step and not str(pair[1]).is_empty(): expected_doses[pair[1]] = int(expected_doses.get(pair[1],0))+1
				for tick in range(12):
					if game.current_side_stain().is_empty(): break
					var current: Dictionary = game.current_side_stain()
					if game.side_task_step in [0,2]:
						check(game.apply_side_product(current.product_one if game.side_task_step == 0 else current.product_two,now),"Actual saved variant product applies")
					else: check(game.perform_side_action(current.action_one if game.side_task_step == 1 else current.action_two,now),"Actual saved variant action applies")
				check(game.current_side_stain().is_empty() and game.coins == balance+12,"Legacy completion keeps historical twelve-gold fee")
				for id in stock: check(game.stock[id] == stock[id]-int(expected_doses.get(id,0)),"Only remaining correct-variant doses consumed")
				check(game.recipe_success_count(key) == 1,"Mastery credits exact historical variant")
				check(game.hearts == primary.hearts and game.order_quality == primary.quality and game.order_job_id == primary.id and game.chapter_summary() == primary.chapter,"Main quality/lives/identity/goals unaffected")
	for key in ["coffee:unknown","unknown:dried","coffee:fresh:extra"]:
		var game = Game.new()
		var data: Dictionary = Save.to_dictionary(game)
		data.side_task_recipe_id = key
		var balance: int = game.coins
		check(not Save.apply_dictionary(game,data) and game.coins == balance,"Unknown/noncanonical legacy recipe still rejected atomically")
	print("Legacy variant resume: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
