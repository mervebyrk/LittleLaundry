extends "res://tools/test_gold_materials_ui.gd"
func _run() -> void:
	output = "/tmp/ll-fix29-stale-buy-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,760)
	root.size = Vector2i(390,760)
	for language in ["tr","en"]:
		await create_scene(language)
		main.game.stock.glycerin = 0
		main.game.stock.liquid_soap = 0
		main.game.coins = 50
		await tap("HomeMaterials")
		var old_id: String = main.game.order_job_id
		var buy: Button = named("MaterialPlanBuy_glycerin")
		var delayed: Callable = buy.pressed.get_connections()[0].callable
		await tap("MaterialPlanClose")
		require(main.game.reset(),"A new main job can replace the old cancelled basket")
		var current_id: String = main.game.order_job_id
		var stock: Dictionary = main.game.stock.duplicate()
		require(current_id != old_id,"New basket has a different identity")
		await wait_ui()
		delayed.call() # A queued event from the old sheet arrives after reset.
		await wait_ui()
		require(main.game.coins == 50 and main.game.stock == stock,"Old basket callback cannot purchase for a new basket")
		require(main.game.order_job_id == current_id and not main.modal_overlay.visible,"Stale event cannot reopen the old material sheet")
		if failures:
			print("Stale material purchase UI: %d checks, %d failures" % [checks,failures])
			quit(1)
			return
		await tap("HomeMaterials")
		await tap("MaterialPlanBuy_glycerin")
		require(main.game.coins == 20 and main.game.stock.glycerin == 4,"Current basket pointer purchase still works")
		var pending: Callable = named("MaterialPlanBuy_liquid_soap").pressed.get_connections()[0].callable
		await tap("MaterialPlanClose")
		var current_stock: Dictionary = main.game.stock.duplicate()
		pending.call()
		await wait_ui()
		require(main.game.coins == 20 and main.game.stock == current_stock,"Closing current plan cancels pending purchase without charge")
		require(not main.modal_overlay.visible,"Cancelled plan cannot reopen itself")
		await capture(language+"-current-basket")
		main.queue_free()
		await process_frame
	print("Stale material purchase UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
