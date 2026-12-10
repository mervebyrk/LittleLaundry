extends "res://tools/test_gold_materials_ui.gd"
var cases := 0
func _run() -> void:
	output = "/tmp/ll-life-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(844,390)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			cases += 1
			await create_scene(language)
			require(Save.load_from_disk(main.game,"/tmp/ll-ui26-fixtures/zero-life.json"),"Load real delivered zero-life fixture")
			# Fixture loads may already replenish hearts when its old deadline
			# has passed. Recreate the saved waiting state at today's clock.
			main.game.hearts = 0
			main.game.next_life_at = int(Time.get_unix_time_from_system())+1800
			main.active_view = "game"
			main._queue_render()
			await wait_ui()
			require(named("DeliveryLifeWait") != null and not named("DeliveryLifeWait").text.contains(":"),"Result uses short waiting state, no long footer countdown")
			require(named("LifeCountdown") != null and named("LifeCountdown").text.split(":").size() == 2 and named("LifeClock") != null,"Life badge uses clock and timer without explanatory copy")
			require(named("LifeCount").text == "0" and named("LifeRefillProgress") != null,"Heart count and refill bar convey visual state")
			await capture("%d-%s-result-wait" % [extent.x,language])
			await tap("ChapterUnlockContinue")
			require(main.active_view == "home" and named("HomeStart").disabled,"Zero lives show waiting home instead of receipt CTA")
			require(not named("HomeStart").text.contains("Fiş") and not named("HomeStart").text.contains("receipt"),"Home action never says open receipt")
			var paid: int = main.game.coins
			var old_job: String = main.game.order_job_id
			var chapter: Dictionary = main.game.chapter_summary()
			await capture("%d-%s-home-wait" % [extent.x,language])
			var path: String = output+"/pending.json"
			require(Save.save_to_disk(main.game,path),"Save waiting home with exact deadline and completed receipt")
			main.queue_free()
			await process_frame
			await create_scene(language)
			require(Save.load_from_disk(main.game,path),"Waiting state loads into new scene")
			# Clock-boundary fixture only; no life is granted by the test.
			main._queue_render()
			await wait_ui()
			var wallet_before_sheet: int = main.game.coins
			await press(main.hearts_pill)
			require(named("LifeDetailsTimer") != null and named("LifeDetailsHearts").get_child_count() == 5,"Heart button explains next life with five visual slots")
			var progress := named("LifeDetailsProgress") as ProgressBar
			require(progress != null and progress.max_value == main.EconomyRules.LIFE_REGEN_SECONDS, "The illustrated refill bar uses the actual life interval")
			var title: Label = main.modal_stack.get_child(0)
			require(title.text.begins_with("Canlar" if language == "tr" else "Lives"),"Life sheet title uses the selected language")
			await capture("%d-%s-life-details-zero" % [extent.x,language])
			main.game.next_life_at = int(Time.get_unix_time_from_system())+2
			await wait_ui(3.2)
			require(main.game.hearts == 1 and named("LifeSlot_0").color == main.RED and named("LifeSlot_1").color != main.RED,"Open sheet updates to one filled heart at live regeneration")
			require(main.game.coins == wallet_before_sheet,"Life information never spends or grants gold")
			await tap("LifeDetailsClose")
			require(main.game.hearts == 1 and not named("HomeStart").disabled,"First actual runtime tick enables play with only one life")
			require(main.game.coins == paid and main.game.order_job_id == old_job,"Recharging cannot repay or replace basket")
			require(main.game.seconds_until_next_life() > 1790 and main.game.seconds_until_next_life() <= 1800,"Next life has its own thirty-minute interval")
			if extent.x == 320 and language == "en":
				for node in nodes(main.hearts_pill):
					if node is Label: node.add_theme_font_size_override("font_size",ceili(node.get_theme_font_size("font_size")*1.35))
				await wait_ui()
			for label in [main.hearts_label,main.life_countdown]:
				require(label.size.x >= label.get_combined_minimum_size().x,"Life label is not clipped, including enlarged text")
			var screen := Rect2(Vector2.ZERO,Vector2(extent))
			require(screen.encloses(main.hearts_pill.get_global_rect()) and screen.encloses(named("LifeCountdown").get_global_rect()),"Life count and timer fit inside viewport")
			await capture("%d-%s-one-ready" % [extent.x,language])
			var late: Callable = named("HomeStart").pressed.get_connections()[0].callable
			main.help_overlay.show()
			late.call()
			require(main.game.order_job_id == old_job,"Covered home action cannot replace a basket")
			main.help_overlay.hide()
			await tap("HomeStart")
			var new_job: String = main.game.order_job_id
			require(main.active_view == "game" and main.game.phase != "delivery" and new_job != old_job,"One click resumes next basket without opening paid receipt")
			late.call()
			require(main.game.order_job_id == new_job and main.game.coins == paid and main.game.hearts == 1,"Late duplicate cannot skip/pay/consume another life")
			require(main.game.chapter_summary() == chapter,"Resume preserves chapter goals and unlocks")
			# Returning to an unfinished basket must not create a replacement.
			await press(main.back_button)
			await tap("HomeStart")
			require(main.game.order_job_id == new_job,"Active basket resumes in place")
			main.game.hearts = 5
			main.game.refresh_time()
			main._queue_render()
			await wait_ui()
			require(named("LifeCountdown") != null and named("LifeCountdown").text == ("Dolu" if language == "tr" else "Full") and main.game.next_life_at == 0,"Full lives show explicit Full status without countdown")
			await press(main.hearts_pill)
			require(named("LifeDetailsTimer") == null and named("LifeDetailsHearts").get_child_count() == 5,"Full life sheet shows all five hearts without a timer")
			await capture("%d-%s-life-details-full" % [extent.x,language])
			await tap("LifeDetailsClose")
			await capture("%d-%s-home-full" % [extent.x,language])
			main.queue_free()
			await process_frame
	print("Life regeneration UI: %d checks, %d failures, %d cases" % [checks,failures,cases])
	quit(1 if failures else 0)
