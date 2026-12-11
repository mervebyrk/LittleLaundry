extends "res://tools/test_paid_care_ui.gd"
func _run() -> void:
	output = "/tmp/ll-paid-stock-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for language in ["tr","en"]:
		cases += 1
		var extent := Vector2i(320,568) if language == "tr" else Vector2i(844,390)
		root.content_scale_size = extent
		root.size = extent
		var key := "coffee:dried" if language == "tr" else "coffee:fresh"
		await fixture(key,language)
		# Only the initial QA fixture sets stock and extends the washer clock.
		# Every later coin, package and recipe dose is earned through actual UI.
		for machine in main.game.wash_queue.jobs: machine.finishes_at = int(Time.get_unix_time_from_system())+1200
		for id in main.game.stock: main.game.stock[id] = 0
		var before := goals()
		await tap("PaidCareEntry")
		var paid: Dictionary = main.game.paid_care_job()
		require(paid.status == "offered" and main.game.coins == 0,"Zero resources retains frozen paid customer")
		require(named("PaidCareAccept") == null and named("PaidCareEarn") != null,"Missing supplies show earning route without redundant accept")
		require(named("PaidCareBuy_liquid_soap").disabled,"Unaffordable real package is disabled")
		await capture(language+"-missing")
		await tap("PaidCareEarn")
		require(main.game.supply_sort_job().status == "active" and named("SupplySortStart") == null,"Earn action starts actual shelf work directly")
		var shelf: Dictionary = main.game.supply_sort_job()
		var target: String = main.game.supply_sort_item()
		await tap("SupplySortChoice_"+("towel" if target != "towel" else "shirt"))
		require(main.game.coins == 0 and main.game.supply_sort_job().step == 0,"Wrong shelf gives no reward or penalty")
		await tap("SupplySortChoice_"+target)
		var path: String = output+"/"+language+"-pending.json"
		require(Save.save_to_disk(main.game,path),"Pending shelf and paid customer saved to actual disk")
		main.queue_free()
		await process_frame
		await create_scene(language)
		require(Save.load_from_disk(main.game,path),"Fresh rendered scene restores both tasks")
		# This fixture loads after _ready, so rebuild the buttons bound to the discarded basket.
		main._queue_render()
		await wait_ui()
		await tap("HomeStart")
		await tap("PaidCareEntry")
		await tap("PaidCareEarn")
		require(main.game.supply_sort_job().id == shelf.id and main.game.supply_sort_job().step == 1,"UI resumes same shelf piece after disk restart")
		require(main.game.paid_care_job() == paid,"Returning does not reroll customer or price")
		await capture(language+"-sorting")
		var rounds := 10 if language == "tr" else 4
		for round_index in range(rounds):
			for step in range(int(main.game.supply_sort_job().step),3):
				await tap("SupplySortChoice_"+main.game.supply_sort_item())
				require(main.game.supply_sort_job().step == step+1,"Pointer places one actual shelf piece")
			require(main.game.coins == (round_index+1)*5,"Completed shelf pays five gold once")
			if round_index < rounds-1: await tap("SupplySortStart")
		require(named("SupplySortStart") == null,"Earning offer stops when actual packages are affordable")
		await tap("SupplySortBack")
		require(named("PaidCareBuy_liquid_soap") != null and named("MaterialPlanTotal") == null,"Back returns directly to paid customer, not main material plan")
		require(named("PaidCareEarn") == null,"No unlimited earning button at covered budget")
		var old_buy: Callable = named("PaidCareBuy_liquid_soap").pressed.get_connections()[0].callable
		await capture(language+"-affordable")
		if language == "tr": await tap("PaidCareBuy_glycerin")
		await tap("PaidCareBuy_liquid_soap")
		old_buy.call()
		await wait_ui()
		require(main.game.coins == 0 and main.game.stock.liquid_soap == 6,"Earned gold buys real package; stale purchase cannot repeat")
		require(main.game.paid_care_job().id == paid.id and main.game.paid_care_job().status == "accepted","Actual restock resumes same job automatically")
		require(named("PracticeApply") != null,"Correct recipe input appears after restock")
		var bound := 0
		while main.game.paid_care_job().status == "accepted" and bound < 15:
			await advance()
			bound += 1
		require(main.game.coins == paid.gross and main.game.stock.liquid_soap == 5,"Real recipe consumes a dose and pays frozen gross once")
		require(goals() == before,"Shelf and paid work preserve main order, quality, lives and chapter")
		await capture(language+"-paid")
		main.queue_free()
		await process_frame
	# Partial accepted work: lose only the remaining product as a QA boundary fixture.
	cases += 1
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	await fixture("coffee:dried","tr")
	for machine in main.game.wash_queue.jobs: machine.finishes_at = int(Time.get_unix_time_from_system())+600
	await tap("PaidCareEntry")
	await advance()
	while main.paid_lesson.current().kind != "product": await advance()
	await tap("PracticeClose")
	main.game.stock.liquid_soap = 0
	var partial: Dictionary = main.game.paid_care_job()
	await tap("PaidCareEntry")
	await tap("PaidCareEarn")
	for machine in main.game.wash_queue.jobs: machine.finishes_at = int(Time.get_unix_time_from_system())+1
	await wait_ui(2.5)
	require(main.game.phase == "dry","Actual washer tick reaches drying during recovery")
	for step in range(3): await tap("SupplySortChoice_"+main.game.supply_sort_item())
	require(main.game.coins == 5 and main.game.paid_care_job() == partial,"Finishing shelf after washer preserves paid cursor, fee and consumed dose")
	await tap("SupplySortBack")
	require(named("PaidCareEarn") != null and named("PracticeApply") == null,"Paused customer can earn missing supplies without charging care outside wash")
	await capture("tr-partial-paused")
	for round_index in range(3):
		await tap("PaidCareEarn")
		for step in range(3): await tap("SupplySortChoice_"+main.game.supply_sort_item())
		await tap("SupplySortBack")
	require(main.game.coins == 20 and main.game.paid_care_job() == partial,"Paused job earns only the remaining package budget")
	await tap("PaidCareBuy_liquid_soap")
	require(main.game.coins == 0 and main.game.stock.liquid_soap == 6 and main.game.paid_care_job() == partial,"Restock while paused preserves consumed dose and frozen fee")
	require(named("PracticeApply") == null,"Buying supplies cannot bypass the washer requirement")
	await tap("PaidCareClose")
	# Explicit next-wash fixture, not a claim of an earned main delivery.
	main.game._start_order(1234)
	main.game.completed_orders = 3
	main.game.phase = "wash"
	main.game.wash_index = 0
	main.game.wash_queue.jobs.clear()
	main._queue_render()
	await wait_ui()
	await click("Beyazlar")
	await click("Normal")
	var resumed := goals()
	await tap("PaidCareEntry")
	require(main.game.paid_care_job() == partial,"Next actual program resumes the same partial job")
	var bound := 0
	while main.game.paid_care_job().status == "accepted" and bound < 15:
		await advance()
		bound += 1
	require(main.game.coins == 16 and main.game.stock.glycerin == 3 and main.game.stock.liquid_soap == 5,"Partial job pays once without repeating the first dose")
	require(goals() == resumed,"Resumed paid care does not alter new main goals")
	await capture("tr-partial-restocked-paid")
	main.queue_free()
	await process_frame
	print("Paid stock recovery UI: %d checks, %d failures, %d cases" % [checks,failures,cases])
	quit(1 if failures else 0)
