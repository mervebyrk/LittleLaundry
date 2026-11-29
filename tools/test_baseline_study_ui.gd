extends "res://tools/test_gold_materials_ui.gd"
const Study = preload("res://tools/baseline_study_fixture.gd")

func ready_ui() -> void:
	await wait_ui()

func advance_paid() -> void:
	var cursor: int = main.game.paid_care_job().cursor
	await tap("PracticeApply")
	for attempt in range(20):
		if main.game.paid_care_job().cursor != cursor: break
		await wait_ui(0.1)
	require(main.game.paid_care_job().cursor == cursor + 1, "A real study care input advances one step")

func _run() -> void:
	output = "/tmp/ll-baseline-study-smoke"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390, 844)
	root.size = Vector2i(390, 844)
	var initial_stock := {}
	for arm in ["M", "A", "B"]:
		var path: String = output + "/" + arm + "-" + str(Time.get_ticks_msec()) + ".json"
		main = Study.create(root, path, "tr", false, arm)
		await ready_ui()
		require(main.preview_mode and main.test_save_path == path, "Study uses preview preferences and a separate save")
		if arm == "M":
			require(main.game.coins == 12 and main.game.completed_orders == 0 and main.active_view == "home", "Main-order arm keeps the normal new-player state")
			await tap("HomeStart")
			require(main.active_view == "game" and main.game.phase == "feel", "Main-order study enters the real first-order UI")
			await capture("M-first-order")
			main.queue_free()
			await process_frame
			continue
		require(main.game.coins == 100 and main.game.completed_orders == 2, "Study starting wallet and historical counter are explicit fixtures")
		require(main.game.chapter_summary().index == 0 and not main.game.chapter_summary().finished, "Study does not invent earned chapter goals")
		require(not main.monetization.store_available and not main.monetization.rewarded_ads_available and not main.notifications.enabled, "No real store/ad/notification enters a study")
		for product in main.game.stock:
			require(main.game.stock[product] == 4, "Study starts with the declared stock fixture")
		if initial_stock.is_empty(): initial_stock = main.game.stock.duplicate()
		else: require(main.game.stock == initial_stock, "Both arms start from the same stock")
		var goals: Dictionary = main.game.chapters.to_dictionary()
		var job: String = main.game.order_job_id
		var gross := 0
		if arm == "A":
			await tap("PaidCareEntry")
			var offer: Dictionary = main.game.paid_care_job()
			require(offer.get("status") == "accepted" and offer.get("recipe") == "coffee:dried", "Arm A starts the actual known coffee care")
			gross = int(offer.gross)
			for step in range(32):
				if main.game.paid_care_job().get("status") == "completed": break
				await advance_paid()
			require(main.game.paid_care_job().get("status") == "completed", "Real pointer actions finish arm A")
			require(main.game.stock.glycerin == 3 and main.game.stock.liquid_soap == 3, "Paid care consumes its actual two doses")
			await capture("A-completed")
			await tap("PracticeClose")
		else:
			await tap("RecoveryEntry")
			await tap("RecoveryStart")
			gross = int(main.game.customer_offer().reward)
			for pair in range(3): await tap("RecoveryChoice_" + main.game.recovery_sock_id())
			require(main.game.customer_offer().get("status") == "completed", "Real pointer actions finish arm B")
			require(main.game.stock == initial_stock, "Arm B consumes no materials")
			await capture("B-completed")
			await tap("RecoveryBack")
		require(main.game.coins == 100 + gross, "Study wallet reflects only one actual task reward")
		require(main.game.order_job_id == job and main.game.chapters.to_dictionary() == goals, "Study tasks preserve primary identity and chapter goals")
		require(FileAccess.file_exists(path), "Actual progress writes to the isolated study file")
		await capture(arm + "-return")
		main.queue_free()
		await process_frame
	print("Baseline study UI: %d checks, %d failures, 3 arms; automated fixture validation, no human measurements" % [checks, failures])
	quit(1 if failures else 0)
