extends "res://tools/test_gold_materials_ui.gd"
func fit(control: Control) -> bool:
	return control != null and Rect2(Vector2.ZERO,main.get_viewport_rect().size).grow(1).encloses(control.get_global_rect())
func primary_nav() -> void:
	var visible := 0
	for key in main.nav_buttons:
		if main.nav_buttons[key].visible:
			visible += 1
			require(key in ["home","workshop","atlas"] and fit(main.nav_buttons[key]),"Only three primary targets fit")
	require(visible == 3 and main.nav_row.visible,"Three main tabs visible")
func _run() -> void:
	output = "/tmp/ll-mobile-navigation-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			var id: String = main.game.order_job_id
			var q: Dictionary = main.game.order_reward_quote()
			var goals: Dictionary = main.game.chapters.to_dictionary()
			primary_nav()
			await tap("Nav_workshop")
			require(main.active_view == "workshop","Workshop opens from primary navigation")
			primary_nav()
			for target in ["WorkshopProducts","WorkshopEquipment","WorkshopGold"]:
				require(fit(named(target)),"Workshop child fits: " + target)
			require(named("WorkshopEquipment").disabled,"Existing equipment access is not silently unlocked")
			if extent.x == 390 and language == "tr": await capture("workshop")
			await tap("WorkshopProducts")
			require(main.active_view == "closet","First chapter supplies are accessible before first delivery")
			await tap("ClosetInspect_glycerin")
			require(named("ClosetBuy_glycerin").disabled,"Unaffordable product stays disabled")
			await click("Tarifleri gör" if language == "tr" else "See recipes")
			require(main.active_view == "atlas","Product can open its free recipe book")
			await press(main.back_button)
			require(main.active_view == "closet" and named("ClosetBuy_glycerin") != null,"Back restores the originating product detail")
			await press(main.settings_button)
			await press(main.back_button)
			require(main.active_view == "closet","Settings returns to the originating child")
			await press(main.back_button)
			await press(main.back_button)
			require(main.active_view == "workshop","Product list back returns to Workshop")
			await tap("WorkshopGold")
			require(named("GoldOffer_gold_250") != null and named("GoldOffer_gold_700") != null,"Gold store lists gold packs only")
			for node in nodes(main.content):
				if node is Label or node is Button:
					require(not node.text.contains("TL") and not node.text.contains("$"),"Mock local-currency prices are not shown as live prices")
			main.monetization.store_available = true
			main._queue_render()
			await wait_ui()
			if extent.x == 390 and language == "tr": await capture("gold-test-store")
			await tap("GoldOffer_gold_250")
			await click("Vazgeç" if language == "tr" else "Cancel")
			require(main.game.coins == 12,"Cancelling a test purchase grants nothing")
			await tap("GoldOffer_gold_250")
			await click("Satın al" if language == "tr" else "Buy")
			require(main.game.coins == 262 and main.game.stock.glycerin == 4,"Test gold pack grants gold, never product stock")
			main.monetization.mock_mode = false
			main.monetization.localized_prices.clear()
			main._queue_render()
			await wait_ui()
			require(named("GoldOffer_gold_250").disabled,"Unpriced live product cannot be purchased")
			main.monetization.localized_prices["gold_250"] = "1,23 EUR"
			main._queue_render()
			await wait_ui()
			require(not named("GoldOffer_gold_250").disabled and named("GoldOffer_gold_700").disabled,"Only supplied localized pricing enables a live offer")
			# No real SDK purchase is invoked; adapters remain a later issue.
			main.monetization.mock_mode = true
			await press(main.back_button)
			await tap("WorkshopProducts")
			await tap("ClosetInspect_glycerin")
			await tap("ClosetBuy_glycerin")
			require(main.game.coins == 232 and main.game.stock.glycerin == 8,"Purchased test gold uses the same material wallet")
			await tap("Nav_home")
			await tap("HomeStart")
			require(main.active_view == "game" and not main.nav_row.visible,"Work stays focused without the main tab bar")
			require(main.game.order_job_id == id and main.game.order_reward_quote() == q and main.game.chapters.to_dictionary() == goals,"Navigation and purchase never replace or progress the active order")
			await press(main.back_button)
			require(main.active_view == "home","Work exit returns to Jobs")
			if extent.x == 390 and language == "tr": await capture("jobs")
			main.queue_free()
			await process_frame
	print("Mobile navigation UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
