extends "res://tools/test_gold_materials_ui.gd"
func in_rect(control: Control, area: Rect2) -> bool:
	return control != null and area.grow(1).encloses(control.get_global_rect())
func load_result(kind: String) -> void:
	main.modal_overlay.hide()
	require(Save.load_from_disk(main.game,"/tmp/ll-ui26-fixtures/"+kind+".json"),"Load actual receipt: "+kind)
	main.active_view = "game"
	main.runtime_timer.stop()
	main._queue_render()
	await wait_ui()
func _run() -> void:
	output = "/tmp/ll-ui26-results"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var extents: Array[Vector2i] = [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]
	if OS.get_cmdline_user_args().has("--flow-only"): extents.clear()
	for extent in extents:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			for kind in ["normal","unlock","final","unpaid","zero-life"]:
				await load_result(kind)
				if extent.x == 320 and language == "en":
					for node in nodes(main):
						if node is Label or node is Button:
							if not node.has_meta("ui26_base_font"):
								node.set_meta("ui26_base_font",node.get_theme_font_size("font_size"))
							node.add_theme_font_size_override("font_size",ceili(int(node.get_meta("ui26_base_font"))*1.35))
					await wait_ui()
				var viewport := Rect2(Vector2.ZERO,Vector2(extent))
				var body: Rect2 = main.content.get_parent().get_global_rect()
				var next: Control = named("ChapterUnlockContinue")
				if next == null: next = named("DeliveryContinue")
				require(in_rect(named("DeliveryResultTitle"),body),"Result title visible without scrolling")
				require(in_rect(named("DeliveryResultGold"),body),"Actual payment visible without scrolling")
				require(in_rect(next,viewport),"Primary action visible in the safe dock")
				require(not body.intersects(main.task_dock.get_global_rect()),"Scroll body does not overlap fixed actions")
				require(viewport.grow(1).encloses(main.root_layout.get_global_rect()),"Entire result layout fits viewport")
				require(not main.journey_row.visible and not main.feedback_panel.visible,"Duplicate journey and payment banners are removed")
				require(main.current_art == null,"No decorative stage pushes the receipt down")
				var before: Dictionary = Save.to_dictionary(main.game)
				await capture("%s-%s-%s" % [extent.x,language,kind])
				if kind in ["normal","unpaid"]:
					main.game.order_customer = "Uzun müşteri adı / a deliberately long customer name"
					await tap("ReceiptEconomy")
					require(main.modal_overlay.visible and named("ReceiptMaterialCost") != null,"One receipt path contains complete accounting")
					await tap("ReceiptEconomyClose")
					main.game.order_customer = before.order_customer
					require(not main.modal_overlay.visible,"Receipt closes back to result")
				require(Save.to_dictionary(main.game) == before,"Presentation and details never pay or progress")
			main.queue_free()
			await process_frame
	# Actual InputEvents complete the final folds, acknowledge and create next job.
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	await create_scene("tr")
	await load_result("before-payment")
	for direction in ["Sola katla","Sağa katla","Yukarı katla"]: await click(direction)
	require(main.game.coins == 42 and main.game.phase == "delivery","Actual last fold pays once")
	while main.care_motion.busy or main.view_transitioning: await wait_ui(0.1)
	await wait_ui(0.2)
	var button: Button = named("ChapterUnlockContinue")
	require(button != null,"Acknowledgement renders after the last fold animation")
	if button == null:
		quit(1)
		return
	var old_job: String = main.game.order_job_id
	var queued: Callable = button.pressed.get_connections()[0].callable
	var path: String = output+"/before-continue.json"
	require(Save.save_to_disk(main.game,path),"Save before presentation acknowledgement")
	await tap("ReceiptEconomy")
	queued.call()
	require(main.game.order_job_id == old_job and main.game.coins == 42,"Continue is ignored while details are open")
	await tap("ReceiptEconomyClose")
	await tap("ChapterUnlockContinue")
	var new_job: String = main.game.order_job_id
	require(new_job != old_job and main.game.phase != "delivery" and main.game.coins == 42,"Single continue starts next order without paying again")
	queued.call()
	require(main.game.order_job_id == new_job and main.game.coins == 42,"Old duplicate continue cannot skip the new basket")
	require(Save.save_to_disk(main.game,output+"/after-continue.json"),"Save after acknowledge and next order")
	var fresh = main.GameState.new()
	require(Save.load_from_disk(fresh,output+"/after-continue.json") and fresh.order_job_id == new_job and fresh.pending_chapter_notice().is_empty(),"Reload keeps new basket and acknowledgement")
	await load_result("zero-life")
	var zero_id: String = main.game.order_job_id
	var zero_gold: int = main.game.coins
	var old_details: Callable = named("ReceiptEconomy").pressed.get_connections()[0].callable
	await tap("ChapterUnlockContinue")
	require(main.active_view == "home" and main.game.order_job_id == zero_id and main.game.coins == zero_gold,"Zero-life continue safely returns home without a new order")
	old_details.call()
	require(not main.modal_overlay.visible and main.active_view == "home","Old receipt event cannot reopen a sheet after returning home")
	await tap("HomeStart")
	require(main.active_view == "home" and named("HomeStart").disabled and named("LifeCountdown") != null,"Waiting home keeps receipt acknowledged and shows life countdown")
	main.queue_free()
	await process_frame
	print("Delivery results UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
