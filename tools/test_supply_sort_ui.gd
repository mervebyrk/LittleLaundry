extends "res://tools/test_gold_materials_ui.gd"
func _run() -> void:
	output = "/tmp/ll-supply-sort-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,760)
	root.size = Vector2i(390,760)
	for language in ["tr","en"]:
		await create_scene(language)
		# This fixture tests recovery after time-dependent stock values have
		# already been established. Settle the new screen before pointer input.
		main.runtime_timer.stop()
		main.game.phase = main.game.PHASE_FORMULA
		main.game.announced_rules = {"product":0}
		main.game.coins = 0
		main.game.hearts = 0
		main.game.next_life_at = int(Time.get_unix_time_from_system()) + 7200
		main.game.product_ads_used = 3
		main.game.product_ad_day = main.game.EconomyRules.local_day(int(Time.get_unix_time_from_system()))
		for id in main.game.PRODUCTS: main.game.stock[id] = 0
		var order_id: String = main.game.order_job_id
		var chapter: Dictionary = main.game.chapter_summary()
		main._queue_render()
		await wait_ui()
		await tap("HomeMaterials")
		require(named("MaterialPlanTotal").text.contains("50"), "Zero-stock plan needs fifty gold")
		require(named("RecoveryEntry") == null, "Socks are not offered without a washer")
		await tap("SupplySortEntry")
		await tap("SupplySortStart")
		var id: String = main.game.supply_sort_job().id
		var target: String = main.game.supply_sort_item()
		await tap("SupplySortChoice_" + ("towel" if target != "towel" else "shirt"))
		require(main.game.supply_sort_job().step == 0 and main.game.coins == 0, "Wrong shelf leaves state and gold unchanged")
		await tap("SupplySortChoice_" + target)
		require(main.game.supply_sort_job().step == 1, "Correct pointer places one item")
		await capture(language + "-active")
		var path: String = output + "/" + language + "-pending.json"
		require(Save.save_to_disk(main.game,path), "Save pending sorting job to disk")
		main.queue_free()
		await process_frame
		await create_scene(language)
		main.runtime_timer.stop()
		require(Save.load_from_disk(main.game,path), "Reload pending sorting job from disk")
		main._queue_render()
		await wait_ui()
		await tap("HomeMaterials")
		await tap("SupplySortEntry")
		require(main.game.supply_sort_job().id == id and main.game.supply_sort_job().step == 1, "Reload resumes the same job and item")
		for round_index in range(10):
			var step: int = main.game.supply_sort_job().step
			for item_index in range(step,3):
				await tap("SupplySortChoice_" + main.game.supply_sort_item())
				require(main.game.supply_sort_job().step == item_index+1, "Pointer sorts exactly one item")
			require(main.game.coins == (round_index+1)*5, "Three pieces pay five gold once")
			if round_index < 9: await tap("SupplySortStart")
		require(named("SupplySortStart") == null, "Recovery ends when full package budget is affordable")
		await tap("SupplySortBack")
		await tap("MaterialPlanBuy_glycerin")
		await tap("MaterialPlanBuy_liquid_soap")
		require(main.game.coins == 0 and main.game.stock.glycerin == 4 and main.game.stock.liquid_soap == 6, "Earned gold purchases both full packages")
		require(main.game.order_job_id == order_id and main.game.chapter_summary() == chapter and main.game.hearts == 0, "Recovery preserves main basket, goals and lives")
		require(named("SupplySortEntry") == null, "Stocked basket no longer offers recovery")
		await capture(language + "-supplied")
		await tap("MaterialPlanPlay")
		if main.demo_overlay.visible: await click("Şimdi sen dene" if language == "tr" else "Your turn")
		await tap("ProductTile_glycerin")
		await click("Uygula · 1 doz" if language == "tr" else "Apply · 1 dose")
		require(main.game.stock.glycerin == 3 and main.game.stain_step == 1, "Actual care consumes earned supply and resumes stalled order")
		main.queue_free()
		await process_frame
	print("Supply sort pointer UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
