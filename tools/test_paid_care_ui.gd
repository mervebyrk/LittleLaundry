extends "res://tools/test_gold_materials_ui.gd"
var cases := 0
func fixture(key: String, language: String) -> void:
	await create_scene(language)
	main.settings.reduced_motion = language == "en"
	main.game.completed_orders = 2
	var recipes: Array = []
	for stain in main.StainCatalog.STAINS:
		for variant in stain.variants: recipes.append(main.StainCatalog.variant_key(stain.id,variant.id))
	main.game.chapters.apply_permanent_unlocks({"recipes":recipes,"garments":main.StainCatalog.garment_ids(),"products":main.GameState.PRODUCTS.keys()})
	main.game.cleaned_variants.assign([key])
	main.game.coins = 0
	main.game.hearts = 0
	for id in main.game.stock: main.game.stock[id] = 4
	main.game.refresh_time()
	await start_wash_fixture(language)
func advance() -> void:
	var cursor: int = main.game.paid_care_job().cursor
	await tap("PracticeApply")
	for attempt in range(20):
		if main.game.paid_care_job().cursor != cursor: break
		await wait_ui(0.1)
	require(main.game.paid_care_job().cursor == cursor+1,"Real paid UI action advances exactly once")
func goals() -> Dictionary:
	return {"chapter":main.game.chapter_summary(),"quality":main.game.order_quality,"hearts":main.game.hearts,"id":main.game.order_job_id}
func _run() -> void:
	output = "/tmp/ll-paid-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var smoke := "--smoke" in OS.get_cmdline_user_args()
	for extent in ([Vector2i(320,568)] if smoke else [Vector2i(320,568),Vector2i(844,390)]):
		root.content_scale_size = extent
		root.size = extent
		for language in (["tr"] if smoke else ["tr","en"]):
			cases += 1
			await fixture("coffee:dried",language)
			var before: Dictionary = goals()
			if extent.x == 320:
				require(main.game.ensure_paid_care_offer(),"Prepare old unstarted proposal fixture")
				var old_id: String = main.game.paid_care_job().id
				main.game._start_order(1234)
				main.game.phase = "wash"
				main.game.wash_index = main.game.active_wash_order().size()
				main.game.wash_queue.jobs.clear()
				main.game.wash_queue.start_job(main.game.completed_orders,"white","normal",int(Time.get_unix_time_from_system()),120)
				main._queue_render()
				await wait_ui()
				await tap("PaidCareEntry")
				require(main.game.paid_care_job().id != old_id and main.game.paid_care_job().status == "accepted","Old unstarted offer is replaced without reject/reaccept steps")
			else: await tap("PaidCareEntry")
			var offer: Dictionary = main.game.paid_care_job()
			require(offer.status == "accepted" and offer.gross == 16,"Entering care starts the eligible job directly")
			require(named("PaidCareAccept") == null and named("PaidCareDecline") == null,"No redundant accept/decline screen")
			require(named("PaidCareReward") != null and named("PaidCareReward").text.contains("16"),"Payment stays visible while doing the job")
			var copy := ""
			for node in nodes(main.modal_stack):
				if node is Label: copy += node.text
			require(not copy.contains("Malzeme değeri") and not copy.contains("Tahmini net") and not copy.contains("Supply value") and not copy.contains("Estimated net"),"No analytical cost/net clutter")
			await capture("%d-%s-direct" % [extent.x,language])
			await tap("PracticeClose")
			await tap("PaidCareEntry")
			require(main.game.paid_care_job() == offer,"Reopen preserves started customer and progress")
			require(main.game.coins == 0 and main.game.stock.glycerin == 4,"Opening the job spends no gold or dose")
			var old_step: Callable = named("PracticeApply").pressed.get_connections()[0].callable
			await advance()
			old_step.call()
			require(main.game.paid_care_job().cursor == 1 and main.game.stock.glycerin == 3,"One real product dose; late old event cannot charge again")
			await tap("PracticeWatch")
			await tap("DemoClose")
			require(main.game.paid_care_job().cursor == 1 and main.paid_lesson != null,"Recipe film resumes paid customer at same step")
			await capture("%d-%s-working" % [extent.x,language])
			await tap("PracticeClose")
			var path: String = output+"/pending.json"
			require(Save.save_to_disk(main.game,path),"Paid quote/real dose/cursor written to disk")
			main.queue_free()
			await process_frame
			await create_scene(language)
			main.settings.reduced_motion = language == "en"
			require(Save.load_from_disk(main.game,path),"Pending paid customer loaded into fresh UI scene")
			main._queue_render()
			await wait_ui()
			await tap("HomeStart")
			await tap("PaidCareEntry")
			require(main.game.paid_care_job().id == offer.id and main.game.paid_care_job().cursor == 1,"Disk/new scene retains frozen customer and first dose")
			for machine in main.game.wash_queue.jobs: machine.finishes_at = int(Time.get_unix_time_from_system())+1
			await wait_ui(2.5)
			require(main.game.phase == "dry" and named("PracticeApply") == null,"Washer completion pauses paid inputs and permits main drying")
			require(main.game.coins == 0 and main.game.paid_care_job().cursor == 1,"Pausing charges nothing and pays nothing")
			require(named("PaidCareLoadReady") != null and named("PaidCareLoadReady").text == main.tr("Yük hazır"), "Paused paid job announces the ready load")
			require(named("PaidCareClose").text == main.tr("Kurutmaya dön"), "Paused paid job exposes a return to drying")
			await capture("%d-%s-paused" % [extent.x,language])
			await tap("PaidCareClose")
			require(not main.modal_overlay.visible and main.game.phase == "dry" and main.game.paid_care_job().cursor == 1, "Return to drying keeps accepted paid care at its previous step")
			# Explicit next-order/wash fixture; not an earned delivery/chapter claim.
			main.game._start_order(1234)
			main.game.completed_orders = 3
			main.game.phase = "wash"
			main.game.wash_index = 0
			main.game.wash_queue.jobs.clear()
			main._queue_render()
			await wait_ui()
			await click("Beyazlar" if language == "tr" else "Whites")
			await click("Normal")
			var resumed_main: Dictionary = goals()
			await tap("PaidCareEntry")
			require(main.game.paid_care_job().id == offer.id,"New primary order resumes old paid customer")
			var bound := 0
			while main.game.paid_care_job().status == "accepted" and bound < 12:
				await advance()
				bound += 1
			require(main.game.coins == 16 and named("PracticeCompleted") != null,"Final repeated motion pays frozen sixteen gold once")
			require(main.game.stock.glycerin == 3 and main.game.stock.liquid_soap == 3,"Exactly correct two recipe doses consumed")
			require(goals() == resumed_main,"Paid completion does not change main identity/quality/lives/chapter")
			require(main.game.paid_care_count(offer.order_id) == 1 and main.game.paid_care_count(main.game.order_job_id) == 0,"Quota follows origin, not currently viewed order")
			await capture("%d-%s-paid" % [extent.x,language])
			await tap("PracticeAgain")
			await advance()
			await tap("PaidCareCancel")
			require(named("PaidCareConfirmCancel") != null,"Abandon asks explicitly about spent doses")
			await tap("PaidCareConfirmCancel")
			require(main.game.paid_care_job().status == "cancelled" and main.game.coins == 16 and main.game.stock.glycerin == 2,"Confirmed abandonment keeps spent dose without paying/refunding")
			main.queue_free()
			await process_frame
	for key in ([] if smoke else ["coffee:fresh","ink:silk","oil:wool"]):
		cases += 1
		root.content_scale_size = Vector2i(390,844)
		root.size = Vector2i(390,844)
		await fixture(key,"tr")
		await tap("PaidCareEntry")
		var job: Dictionary = main.game.paid_care_job()
		if key == "coffee:fresh": require(main.paid_lesson.current().step == 2,"Single-product paid job skips empty first product")
		var bound := 0
		while main.game.paid_care_job().status == "accepted" and bound < 12:
			await advance()
			bound += 1
		require(main.game.coins == job.gross and main.game.paid_care_job().status == "completed","Correct variant pays its quote: "+key)
		main.queue_free()
		await process_frame
	print("Paid care UI: %d checks, %d failures, %d cases" % [checks,failures,cases])
	quit(1 if failures else 0)
