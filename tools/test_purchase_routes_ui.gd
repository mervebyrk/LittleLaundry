extends "res://tools/test_gold_materials_ui.gd"
func open_route(route: String) -> String:
	match route:
		"restock":
			await tap("HomeStart")
			return "RestockBuy_glycerin"
		"closet":
			await press(main.nav_buttons.workshop)
			await tap("WorkshopProducts")
			if named("ClosetBuy_glycerin") == null: await tap("ClosetInspect_glycerin")
			return "ClosetBuy_glycerin"
		_: # Focused recipe-product detail fixture, then real pointer actions.
			main._open_recipe_product("glycerin")
			await wait_ui()
			return "RecipeProductBuy_glycerin"
func prepare_route() -> void:
	main.game.completed_orders = 1
	main.game.phase = "formula"
	main.game.stock.glycerin = 0
	main.game.coins = 100
	main.game.cleaned_variants.clear()
	main.game.cleaned_variants.append("coffee:dried")
	main.game.announced_rules = {"product":0}
	main._queue_render()
	await wait_ui()
func _run() -> void:
	output = "/tmp/ll-purchase-routes-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var extent := Vector2i(320, 568) if "--compact" in OS.get_cmdline_user_args() else Vector2i(390, 760)
	root.content_scale_size = extent
	root.size = extent
	for language in ["tr","en"]:
		for route in ["restock","closet","recipe"]:
			await create_scene(language)
			await prepare_route()
			var name: String = await open_route(route)
			var buy: Button = named(name)
			require(buy != null and not buy.disabled,"Current purchase enabled: " + route)
			if buy == null:
				quit(1)
				return
			var old_id: String = main.game.order_job_id
			var delayed: Callable = buy.pressed.get_connections()[0].callable
			await press(buy)
			require(main.game.stock.glycerin == 4 and main.game.coins == 70,"Pointer buys one full pack: " + route)
			await capture(language+"-"+route+"-bought")
			if route == "restock":
				await tap("ProductTile_glycerin")
				await click("Uygula · 1 doz" if language == "tr" else "Apply · 1 dose")
				require(main.game.stock.glycerin == 3 and main.game.coins == 70,"Bought supply becomes one actual main-care dose")
			main.modal_overlay.hide()
			require(main.game.reset(),"New basket fixture replaces old order")
			main._set_active_view("home")
			await wait_ui()
			var stock: Dictionary = main.game.stock.duplicate()
			var wallet: int = main.game.coins
			delayed.call() # Inject the obsolete signal after the original UI is gone.
			await wait_ui()
			require(main.game.order_job_id != old_id and main.game.coins == wallet and main.game.stock == stock,"Old signal cannot charge new basket: " + route)
			require(not main.modal_overlay.visible,"Old recipe signal does not reopen a ghost sheet")
			await prepare_route()
			name = await open_route(route)
			buy = named(name)
			var cancelled: Callable = buy.pressed.get_connections()[0].callable
			main.modal_overlay.hide()
			main._set_active_view("home")
			await wait_ui()
			stock = main.game.stock.duplicate()
			wallet = main.game.coins
			cancelled.call()
			await wait_ui()
			require(main.game.coins == wallet and main.game.stock == stock and not main.modal_overlay.visible,"Closing a quote cancels its delayed purchase in the same basket: " + route)
			await prepare_route()
			name = await open_route(route)
			main.game.save_blocked = true
			main._queue_render()
			await wait_ui()
			if route == "recipe":
				main._open_recipe_product("glycerin")
				await wait_ui()
			buy = named(name)
			require(buy != null and buy.disabled,"Protected-save purchase disabled: " + route)
			if buy == null:
				quit(1)
				return
			stock = main.game.stock.duplicate()
			wallet = main.game.coins
			await press(buy)
			buy.pressed.get_connections()[0].callable.call() # Also test a queued signal bypassing disabled UI.
			await wait_ui()
			require(main.game.coins == wallet and main.game.stock == stock,"Protected UI and callback preserve wallet and stock: " + route)
			main.queue_free()
			await process_frame
	print("Purchase routes UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
