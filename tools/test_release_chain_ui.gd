extends "res://tools/test_gold_materials_ui.gd"
# Actual native pointer flow. Only animation/washer time is accelerated; stock,
# money, generated baskets, progress and deliveries use the shipped game rules.
func require(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
		quit(1)
		assert(ok,message)
	else: print("PASS: ",message)
func wait_ui(seconds: float = 0.12) -> void:
	await create_timer(minf(seconds,0.12)).timeout
	for frame in range(3): await process_frame
func ready_ui() -> void:
	for tick in range(100):
		if not main.care_motion.busy and not main.view_transitioning: break
		await wait_ui()
	await wait_ui()
func clear_teaching() -> void:
	await ready_ui()
	if named("OrderGoalDecline") != null:
		await tap("OrderGoalDecline")
		await ready_ui()
	if main.demo_overlay.visible: await click("Şimdi sen dene")
	await ready_ui()
	if main.modal_overlay.visible: await click("Anladım")
	await ready_ui()
func buy_required() -> void:
	if main.game.order_material_quote().gold == 0: return
	await clear_teaching()
	if main.active_view != "home": await press(main.back_button)
	await ready_ui()
	require(main.active_view == "home","Materials route returns home after teaching")
	await tap("HomeMaterials")
	for tick in range(30):
		var quote: Dictionary = main.game.order_material_quote()
		if quote.gold == 0: break
		var selected := ""
		for item in quote.items:
			if item.packs > 0:
				selected = str(item.product_id)
				break
		require(not selected.is_empty(),"Missing material has a purchasable package")
		var buy: Button = named("MaterialPlanBuy_" + selected)
		require(buy != null and not buy.disabled,"Main income can buy required package")
		if buy == null or buy.disabled: return
		await press(buy)
	require(main.game.order_material_quote().gold == 0,"Paid package plan covers order")
	await tap("MaterialPlanPlay")

func select_recipe_product(product: String) -> void:
	var target := "ProductTile_" + product
	while named(target) == null:
		var next := named("ProductPageNext") as Button
		if next == null or next.disabled:
			break
		var page: int = main.product_page
		await press(next)
		if main.product_page == page:
			break
	await tap(target)

func play_one_step() -> void:
	await clear_teaching()
	var game = main.game
	match game.phase:
		"feel":
			await click("Sık")
			var probe: Control
			for node in nodes(main):
				if node.get_script() == Probe: probe = node
			require(probe != null,"New fabric has real test surface")
			await press(probe,0.85)
			await click(main.StainCatalog.FABRICS[game.current_stain().fabric].name)
		"formula":
			var stain: Dictionary = game.current_stain()
			match game.stain_step:
				game.STAIN_PRODUCT_ONE,game.STAIN_PRODUCT_TWO:
					var product: String = stain.product_one if game.stain_step == game.STAIN_PRODUCT_ONE else stain.product_two
					require(game.stock[product] > 0,"Main recipe stock remains available")
					await select_recipe_product(product)
					await click("Uygula · 1 doz")
				game.STAIN_ACTION_ONE,game.STAIN_ACTION_TWO:
					var action: String = stain.action_one if game.stain_step == game.STAIN_ACTION_ONE else stain.action_two
					await click(main.CareHints.ACTION_NAMES[action])
				game.STAIN_COMPLETE: await click("Hazırla")
		"prepare":
			var steps: Array[String] = main.CareHints.prep_steps_for(game.current_stain().garment)
			await click(main.CareHints.PREP_STEPS[steps[mini(main.prep_done.size(),steps.size()-1)]].title)
		"sort": await click(main.GROUP_NAMES[game.current_garment().group])
		"wash":
			var now := int(Time.get_unix_time_from_system())
			if game.wash_index < game.active_wash_order().size() and game.wash_queue.available_slots(now) > 0:
				if game.selected_wash_group.is_empty():
					await click(main.GROUP_NAMES[game.active_wash_order()[game.wash_index]])
				else: await click("Hassas" if game.load_program(game.selected_wash_group) == "delicate" else "Normal")
			else: await wait_ui()
		"dry": await click(main.StainCatalog.DRY_NAMES[game.current_drying_garment().dry_method])
		"fold":
			var garment: Dictionary = game.current_folding_garment()
			var labels := {"left":"Sola katla","right":"Sağa katla","up":"Yukarı katla","down":"Aşağı katla"}
			await click(labels[garment.fold[game.fold_step]])
		_: require(false,"Unexpected phase: " + game.phase)
func _run() -> void:
	output = "/tmp/ll-release-chain-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	await create_scene("tr")
	main.settings.reduced_motion = true
	main.care_motion.duration_scale = 0.1
	main.game.dev_wash_seconds = 1
	await create_timer(0.8).timeout
	await ready_ui()
	await tap("HomeStart")
	var orders := 0
	var visited: Array[int] = [0]
	for tick in range(1800):
		await ready_ui()
		if main.game.phase == "delivery":
			orders += 1
			require(Save.save_to_disk(main.game,output+"/delivery-%02d.json" % orders),"Native receipt checkpoint saved")
			var after: Dictionary = main.game.chapter_summary()
			if not visited.has(after.index): visited.append(after.index)
			require(main.game.last_payment > 0 and main.game.hearts == 5,"Correct UI delivery earns gold without losing lives")
			require(main.game.processed_transactions.is_empty() and main.game.product_ads_used == 0,"No IAP/ad needed for progression")
			await capture("delivery-%02d-chapter-%d" % [orders,after.index+1])
			if after.finished: break
			var continue_button := named("ChapterUnlockContinue") if not main.game.pending_chapter_notice().is_empty() else named("DeliveryContinue")
			require(continue_button != null,"Result has a reachable continue action")
			await press(continue_button)
			await ready_ui()
			await buy_required()
		else: await play_one_step()
		require(main.game.coins >= 0 and main.game.hearts == 5,"No debt or life loss in correct path")
	require(main.game.chapter_summary().finished and visited == [0,1,2,3,4,5],"All six chapters finish in actual UI")
	require(orders <= 12,"Required content completes in bounded orders")
	await capture("all-chapters-finished")
	print("Release chain UI: %d checks, %d failures, %d orders" % [checks,failures,orders])
	quit(1 if failures else 0)
