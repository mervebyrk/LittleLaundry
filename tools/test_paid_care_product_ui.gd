extends "res://tools/test_paid_care_ui.gd"

func _run() -> void:
	require(DisplayServer.get_name() != "headless", "Native renderer required")
	var baseline := OS.get_cmdline_user_args().has("--baseline")
	output = "/tmp/ll-paid-care-products"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for spec in [[Vector2i(320, 568), "tr"], [Vector2i(568, 320), "en"]]:
		var extent: Vector2i = spec[0]
		var language: String = spec[1]
		root.content_scale_size = extent
		root.size = extent
		await fixture("ink:silk", language)
		await tap("PaidCareEntry")
		require(main.game.paid_care_job().get("recipe") == "ink:silk", "Same paid silk job opens during a real wash")
		await capture(language + "-start")
		if baseline:
			await advance()
			require(main.game.stock.glycerin == 3, "Original application consumes one dose")
			await capture(language + "-applied")
		else:
			await _wrong_then_complete(language)
			main.queue_free()
			await process_frame
			await _damaged_job(language)
		main.queue_free()
		await process_frame
	print("Paid care product UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _wrong_then_complete(language: String) -> void:
	var game = main.game
	var start: Dictionary = game.paid_care_job()
	var main_before := goals()
	game.stock.liquid_soap = 1
	game.stock.salt = 0
	await tap("PaidCareProducts")
	var reserved := named("PaidCareProduct_liquid_soap") as Button
	var empty := named("PaidCareProduct_salt") as Button
	require(reserved != null and reserved.disabled and empty != null and empty.disabled, "Reserved and empty products are disabled")
	await capture(language + "-products")
	await tap("PaidCareProductBack")
	require(game.paid_care_job() == start and game.stock.talc == 4, "Back returns to the same unpaid job")
	await tap("PaidCareProducts")
	await tap("PaidCareProduct_talc")
	require(named("PaidCareProductNote") != null and game.stock.talc == 4, "Preview explains the harmless mismatch without spending")
	_require_visible_apply()
	await capture(language + "-preview")
	await _apply_rejection()
	var result: Dictionary = game.paid_care_job()
	require(result.status == "accepted" and result.cursor == 0 and game.stock.talc == 3 and game.coins == 0, "Wrong product spends one dose and leaves the same step")
	require(game.PaidCare.quality(result) == 95 and goals() == main_before, "Only the paid garment loses quality")
	await capture(language + "-wrong")

	await tap("PracticeClose")
	var path := output.path_join(language + "-paid-care.json")
	require(Save.save_to_disk(game, path), "Save the spent wrong dose and the retry")
	main.queue_free()
	await process_frame
	await create_scene(language)
	main.settings.reduced_motion = language == "en"
	game = main.game
	require(Save.load_from_disk(game, path), "Reload the paid work from disk")
	main._queue_render()
	await wait_ui()
	await tap("HomeStart")
	await tap("PaidCareEntry")
	require(game.paid_care_job() == result and game.stock.talc == 3 and goals() == main_before, "Reload retains the wrong dose, quality and main order")
	await advance()
	require(game.stock.glycerin == 3, "Correct product consumes one dose after the retry")
	await capture(language + "-applied")
	for step in range(8):
		if game.paid_care_job().status == "completed":
			break
		await advance()
	require(game.paid_care_job().status == "completed" and game.stock.liquid_soap == 0 and game.stock.talc == 3, "Complete the true paid recipe without charging any dose twice")
	var expected: int = floori(float(start.gross) * 0.95)
	require(game.coins == expected and game.paid_care_count(start.order_id) == 1 and goals() == main_before, "Payment is reduced and granted once without changing main progress")
	var fee := named("PaidCareReward") as Label
	require(fee != null and fee.text.contains(str(expected)), "Result shows the actual adjusted fee")
	await capture(language + "-paid")

func _damaged_job(language: String) -> void:
	await fixture("ink:silk", language)
	await tap("PaidCareEntry")
	var game = main.game
	var main_before := goals()
	var job: Dictionary = game.paid_care_job()
	await tap("PaidCareProducts")
	await tap("PaidCareProduct_alcohol")
	require(named("PaidCareProductNote") != null and game.stock.alcohol == 4, "Damage warning is visible before using a product")
	_require_visible_apply()
	await capture(language + "-damage-preview")
	await _apply_rejection()
	require(game.paid_care_job().status == "cancelled" and named("PaidCareOutcome") != null, "Harmful product ends the paid job with an explanation")
	require(game.stock.alcohol == 3 and game.coins == 0 and game.paid_care_count(job.order_id) == 0 and goals() == main_before, "Damage spends the dose without main life, quality, chapter or gold changes")
	await capture(language + "-damaged")

func _apply_rejection() -> void:
	var button := named("PracticeApply") as Button
	require(button != null, "Selected product can be applied")
	var late: Callable = button.pressed.get_connections()[0].callable
	await press(button)
	for tick in range(25):
		if not main.game.paid_care_job().rejections.is_empty():
			break
		await wait_ui(0.1)
	var after := Save.to_dictionary(main.game)
	late.call()
	await wait_ui()
	require(Save.to_dictionary(main.game) == after, "Stale apply cannot consume a second dose or change the result")

func _require_visible_apply() -> void:
	var button := named("PracticeApply") as Button
	require(button != null and button.size.y >= 48 and main.modal_scroll.get_global_rect().grow(1).encloses(button.get_global_rect()), "Apply has a full touch target on the first view")
