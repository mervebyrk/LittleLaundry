extends "res://tools/test_gold_materials_ui.gd"

func _run() -> void:
	output = "/tmp/ll-recipe-stock-warning-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(320, 568)
	root.size = Vector2i(320, 568)
	for language in ["tr", "en"]:
		await create_scene(language)
		main.game.set_order(["white_shirt", "white_shirt"], [
			{"id": "coffee", "variant": "dried", "piece": 0},
			{"id": "coffee", "variant": "dried", "piece": 1},
		])
		main.game.phase = "formula"
		main.auto_demo = false
		main.game.announced_rules = {"product": 0}
		main.game.stock.glycerin = 1
		main.game.coins = 25
		var order_id: String = main.game.order_job_id
		main._queue_render()
		await wait_ui()
		await tap("HomeStart")
		require(named("WorkInstruction").text == main.tr("Rafta %d doz · Gerekli %d") % [1, 2], "One dose warns only because the real basket reserves two")
		var package: String = main.tr("Paket: %d doz · %d altın") % [4, 30]
		await press(main.help_button)
		require(main.help_text.text.contains(package), "Help shows actual pack contents and price")
		await tap("WorkHelpClose")
		await capture(language + "-low")
		var pick := named("ProductTile_glycerin")
		require(pick != null and not pick.disabled, "Current dose is still available to choose")
		# Simulate returning to the same purchase step with the last dose missing.
		main.game.stock.glycerin = 0
		main._queue_render()
		await wait_ui()
		if language == "en":
			for node in nodes(main.task_actions):
				if node is Label or node is Button:
					node.add_theme_font_size_override("font_size", ceili(node.get_theme_font_size("font_size") * 1.35))
			await wait_ui()
		var buy: Button = named("RestockBuy_glycerin")
		require(named("WorkInstruction").text.begins_with(main.tr("Rafta %d doz · Gerekli %d") % [0, 2]), "Empty shelf reports zero and two reserved doses")
		require(named("WorkInstruction").text.contains(main.tr("Paket: %d doz") % 4) and buy.text.contains("30") and buy.disabled, "Direct purchase displays real pack size and unaffordable price")
		require(Rect2(Vector2.ZERO, Vector2(320, 568)).encloses(buy.get_global_rect()), "Buy button remains visible at 320px")
		await capture(language + "-empty")
		await tap("SupplySortEntry")
		await tap("SupplySortStart")
		for item in range(3):
			await tap("SupplySortChoice_" + main.game.supply_sort_item())
		require(main.game.coins == 30 and main.game.stock.glycerin == 0, "Shelf recovery pays gold while stock remains empty")
		await tap("SupplySortBack")
		await tap("MaterialPlanClose")
		var source: Button = named("RestockBuy_glycerin")
		var delayed: Callable = source.pressed.get_connections()[0].callable
		await tap("RestockBuy_glycerin")
		delayed.call()
		require(main.game.coins == 0 and main.game.stock.glycerin == 4, "Direct purchase and stale duplicate charge exactly one pack")
		require(main.game.order_job_id == order_id and main.game.stain_step == 0, "Purchase returns to the same order and product step")
		require(not named("WorkInstruction").text.contains(main.tr("Rafta %d doz · Gerekli %d") % [1, 2]), "Sufficient stock clears the warning")
		await tap("ProductTile_glycerin")
		await tap("WorkPrimary")
		require(main.game.order_job_id == order_id and main.game.stock.glycerin == 3 and main.game.stain_step == 1, "One real application consumes one dose and advances care")
		main.queue_free()
		await process_frame
	print("Recipe stock UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
