extends "res://tools/test_gold_materials_ui.gd"
func in_rect(control: Control, area: Rect2) -> bool:
	return control != null and area.grow(1).encloses(control.get_global_rect())
func load_result(kind: String) -> void:
	main.modal_overlay.hide()
	require(Save.load_from_disk(main.game,"/tmp/ll-ui26-fixtures/"+kind+".json"),"Load actual receipt: "+kind)
	if kind == "zero-life":
		# Keep the intended life wait when a cached fixture predates this run.
		main.game.hearts = 0
		main.game.next_life_at = int(Time.get_unix_time_from_system()) + 7200
	main.active_view = "game"
	main.runtime_timer.stop()
	main._queue_render()
	await wait_ui()
func enlarge_result() -> void:
	for node in nodes(main):
		if node is Label or node is Button:
			if not node.has_meta("ui26_base_font"):
				node.set_meta("ui26_base_font", node.get_theme_font_size("font_size"))
			node.add_theme_font_size_override("font_size", ceili(int(node.get_meta("ui26_base_font")) * 1.35))
	await wait_ui()

func _run() -> void:
	output = "/tmp/ll-ui26-results"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var extents: Array[Vector2i] = [Vector2i(320,568),Vector2i(390,844),Vector2i(568,320),Vector2i(844,390),Vector2i(768,1024)]
	if OS.get_cmdline_user_args().has("--flow-only"): extents.clear()
	for extent in extents:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			main.settings.reduced_motion = extent.y <= 390 or language == "en"
			for kind in ["normal","unlock","final","unpaid","zero-life"]:
				await load_result(kind)
				if extent.x == 320 and language == "en":
					await enlarge_result()
				var viewport := Rect2(Vector2.ZERO,Vector2(extent))
				var body: Rect2 = main.content.get_parent().get_global_rect()
				var next: Control = named("ChapterUnlockContinue")
				if next == null: next = named("DeliveryContinue")
				require(in_rect(named("DeliveryResultTitle"),body),"Result title visible without scrolling")
				require(in_rect(named("DeliveryResultGold"),body),"Actual payment visible without scrolling")
				require(in_rect(next,viewport),"Primary action visible in the safe dock")
				var receipt: Control = named("ReceiptEconomy")
				var actions: Control = named("DeliveryActions")
				require(receipt != null and next != null and actions != null and receipt.get_parent() == actions and next.get_parent() == actions and actions.get_parent() == main.task_actions, "Receipt and continue share the fixed action row")
				require(in_rect(receipt, main.task_dock.get_global_rect()) and receipt.size.x >= main.Design.TOUCH_MIN and receipt.size.y >= main.Design.TOUCH_MIN, "Receipt stays fully visible and touch sized")
				if receipt != null and next != null:
					require(next.get_global_rect().end.x < receipt.get_global_rect().position.x and is_equal_approx(next.get_global_rect().position.y, receipt.get_global_rect().position.y), "Receipt sits beside the wider primary action without overlap")
					require(is_equal_approx(next.size.y, receipt.size.y), "Both delivery buttons have the same height")
					require(next.size.x > receipt.size.x and next.find_next_valid_focus() == receipt, "Continue retains emphasis and comes before receipt in keyboard focus")
				require(not body.intersects(main.task_dock.get_global_rect()),"Scroll body does not overlap fixed actions")
				require(viewport.grow(1).encloses(main.root_layout.get_global_rect()),"Entire result layout fits viewport")
				require(not main.journey_row.visible and not main.feedback_panel.visible,"Duplicate journey and payment banners are removed")
				require(main.current_art == null,"The result does not retain the interactive folding stage")
				check_folded_delivery(body)
				var preview: Label = named("DeliveryNextOrderGoal")
				var notice: Dictionary = main.game.pending_chapter_notice()
				if not notice.is_empty() and not notice.finished:
					var target: Dictionary = main.game.chapter_summary(language).objectives[0]
					require(preview != null and preview.text == target.text and in_rect(preview, body), "Localized next objective is fully visible")
					var caption: Label = named("DeliveryNextOrderCaption")
					require(caption.text == main.tr("Sıradaki sipariş · Kalan teslim: %d") % (target.required - target.completed), "Preview uses the remaining deliveries")
				else:
					require(preview == null, "No guaranteed next objective on receipts without a chapter unlock")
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
	for language in ["tr", "en"]:
		var extent := Vector2i(320,568) if language == "en" else Vector2i(390,844)
		root.content_scale_size = extent
		root.size = extent
		await create_scene(language)
		main.settings.reduced_motion = language == "en"
		await check_unlock_flow(language)
		await check_normal_flow()
		main.queue_free()
		await process_frame
	await create_scene("tr")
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

func check_unlock_flow(language: String) -> void:
	await load_result("before-payment")
	for direction in ["Sola katla","Sağa katla","Yukarı katla"]: await click(main.tr(direction))
	require(main.game.coins == 42 and main.game.phase == "delivery","Actual last fold pays once")
	while main.care_motion.busy or main.view_transitioning: await wait_ui(0.1)
	await wait_ui(0.2)
	check_folded_delivery(main.content.get_parent().get_global_rect())
	var button: Button = named("ChapterUnlockContinue")
	require(button != null,"Acknowledgement renders after the last fold animation")
	if button == null:
		quit(1)
		return
	if language == "en": await enlarge_result()
	var target: Dictionary = main.game.chapter_summary(language).objectives[0]
	var preview: Label = named("DeliveryNextOrderGoal")
	require(preview != null and preview.text == target.text and in_rect(preview, main.content.get_parent().get_global_rect()), "Actual chapter unlock visibly previews its next objective")
	await capture(language + "-next-order-preview")
	var old_job: String = main.game.order_job_id
	var queued: Callable = button.pressed.get_connections()[0].callable
	var path: String = output+"/before-continue.json"
	require(Save.save_to_disk(main.game,path),"Save before presentation acknowledgement")
	await tap("ReceiptEconomy")
	queued.call()
	require(main.game.order_job_id == old_job and main.game.coins == 42,"Continue is ignored while details are open")
	await tap("ReceiptEconomyClose")
	await tap("NavigationBack")
	await tap("HomeStart")
	require(main.game.order_job_id == old_job and main.game.coins == 42 and not main.game.pending_chapter_notice().is_empty(), "Back and resume preserve the pending notice and settled payment")
	require(Save.load_from_disk(main.game, path), "Reload the receipt before acknowledging it")
	main._queue_render()
	await wait_ui()
	if language == "en": await enlarge_result()
	require(named("DeliveryNextOrderGoal") != null and named("DeliveryNextOrderGoal").text == target.text, "Reload keeps the exact next objective visible")
	var duplicate: Callable = named("ChapterUnlockContinue").pressed.get_connections()[0].callable
	await tap("ChapterUnlockContinue")
	var new_job: String = main.game.order_job_id
	require(new_job != old_job and main.game.phase != "delivery" and main.game.coins == 42,"Single continue starts next order without paying again")
	require(main.game.order_objective_id == target.id, "The actual next order targets the objective shown on the receipt")
	await capture(language + "-next-order-start")
	duplicate.call()
	require(main.game.order_job_id == new_job and main.game.coins == 42,"Old duplicate continue cannot skip the new basket")
	require(Save.save_to_disk(main.game,output+"/after-continue.json"),"Save after acknowledge and next order")
	var fresh = main.GameState.new()
	require(Save.load_from_disk(fresh,output+"/after-continue.json") and fresh.order_job_id == new_job and fresh.pending_chapter_notice().is_empty(),"Reload keeps new basket and acknowledgement")


func check_folded_delivery(body: Rect2) -> void:
	var tray := named("DeliveryFoldedPieces")
	if not main.game.last_delivery_accepted:
		require(tray == null, "A rejected result cannot depict a completed delivery")
		return
	require(in_rect(tray, body), "Folded delivery is visible without scrolling")
	var garments: Array[Dictionary] = main.game.active_garments()
	for index in range(mini(garments.size(), 3)):
		var cloth := named("DeliveryFoldedPiece_%d" % index)
		require(cloth != null and cloth.garment_id == garments[index].id, "The folded tray shows a garment from the settled order")
		if cloth == null:
			continue
		require(cloth.completed_folds == garments[index].fold.size() and cloth.frame_folded, "The tray uses the same last pose as folding")

func check_normal_flow() -> void:
	await load_result("normal")
	var order: String = main.game.order_job_id
	var wallet: int = main.game.coins
	var old_next: Callable = named("DeliveryContinue").pressed.get_connections()[0].callable
	await tap("ReceiptEconomy")
	await tap("ReceiptEconomyClose")
	await tap("DeliveryContinue")
	var next: String = main.game.order_job_id
	old_next.call()
	require(next != order and main.game.order_job_id == next and main.game.coins == wallet,
		"Normal delivery starts the next order once with its settled wallet")
