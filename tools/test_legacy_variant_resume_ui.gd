extends "res://tools/test_gold_materials_ui.gd"
var cases := 0
func _run() -> void:
	output = "/tmp/ll-legacy-variant-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	for key in ["coffee:fresh","ink:silk","oil:wool"]:
		for language in ["tr","en"]:
			cases += 1
			await create_scene(language)
			main.game.completed_orders = 2
			for id in main.game.stock: main.game.stock[id] = 4
			await start_wash_fixture(language)
			var data: Dictionary = Save.to_dictionary(main.game)
			data.side_task_recipe_id = key
			data.side_task_stain_index = 0
			data.side_task_step = 3 if key == "oil:wool" else 0
			data.side_task_action_count = 1 if key == "oil:wool" else 0
			require(Save.apply_dictionary(main.game,data),"Accepted historic exact-variant fixture loads")
			var path: String = output+"/pending.json"
			require(Save.save_to_disk(main.game,path),"Historical variant fixture written to real disk")
			main.queue_free()
			await process_frame
			await create_scene(language)
			require(Save.load_from_disk(main.game,path),"Historical variant restores in new UI scene")
			main._queue_render()
			await wait_ui()
			await tap("HomeStart")
			await tap("LegacySideCareResume")
			require(main.game.current_side_stain().variant == key.get_slice(":",1),"Correct cloth/variant rendered after load")
			if key == "coffee:fresh": require(main.game.side_task_step == 2 and named("LegacySideProduct_liquid_soap") != null,"Fresh coffee never asks for empty first product")
			if key == "ink:silk":
				var old: Callable = named("LegacySideProduct_glycerin").pressed.get_connections()[0].callable
				main.game.side_task_variant_id = "cotton"
				old.call()
				require(main.game.stock.glycerin == 4 and main.game.side_task_step == 0,"Late event from another variant cannot consume product")
				main.game.side_task_variant_id = "silk"
				main._queue_render()
				await wait_ui()
			if key == "oil:wool":
				for job in main.game.wash_queue.jobs: job.finishes_at = int(Time.get_unix_time_from_system())+1
				await wait_ui(2.5)
				require(main.game.phase == "wash" and main.game.side_task_action_count == 1,"Old last-repeat work remains reachable after washer finishes")
			var balance: int = main.game.coins
			var quality: int = main.game.order_quality
			var hearts: int = main.game.hearts
			var goals: Dictionary = main.game.chapter_summary()
			await capture(key.replace(":","-")+"-"+language+"-restored")
			for tick in range(12):
				if main.game.current_side_stain().is_empty(): break
				var recipe: Dictionary = main.game.current_side_stain()
				if main.game.side_task_step in [0,2]: await tap("LegacySideProduct_"+(recipe.product_one if main.game.side_task_step == 0 else recipe.product_two))
				else: await tap("LegacySideAction_"+(recipe.action_one if main.game.side_task_step == 1 else recipe.action_two))
			require(main.game.current_side_stain().is_empty() and main.game.coins == balance+12,"Real UI completes historical fee without repricing")
			require(main.game.recipe_success_count(key) == 1,"Real UI credits correct variant mastery")
			require(main.game.order_quality == quality and main.game.hearts == hearts and main.game.chapter_summary() == goals,"No main quality/life/chapter changes")
			main.queue_free()
			await process_frame
	print("Legacy variant UI: %d checks, %d failures, %d cases" % [checks,failures,cases])
	quit(1 if failures else 0)
