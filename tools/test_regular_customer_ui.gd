extends "res://tools/test_release_chain_ui.gd"

func click(label: String) -> void:
	await super.click(main.tr(label))

func _run() -> void:
	require(DisplayServer.get_name() != "headless", "Native renderer required")
	var baseline := OS.get_cmdline_user_args().has("--baseline")
	output = "/tmp/ll-regular-customer-ui"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for fixture in [[Vector2i(320, 568), "tr", false], [Vector2i(568, 320), "en", true]]:
		var extent: Vector2i = fixture[0]
		var language: String = fixture[1]
		var reduced: bool = fixture[2]
		root.content_scale_size = extent
		root.size = extent
		await create_scene(language)
		await _start_oil_order(reduced)
		await capture(language + "-home")
		if not baseline:
			await _first_note(language)
		await tap("HomeStart")
		await clear_teaching()
		await capture(language + "-care")
		if not baseline:
			await _deliver_and_return(language, reduced)
		main.queue_free()
		await process_frame
	print("Regular customer UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _start_oil_order(reduced: bool) -> void:
	var game = main.game
	main.settings.reduced_motion = reduced
	main.care_motion.duration_scale = 0.2
	seed(7407)
	require(game.chapters.debug_complete_objective("coffee_delivery"), "Chapter 2 opened by fixture")
	game.completed_orders = 1
	game.known_fabrics.append("cotton")
	for product in game.chapters.eligible_content().products:
		game.stock[product] = 4
	game.dev_wash_seconds = 1
	require(game.reset(), "Generate normal Chapter 2 basket")
	require(game.order_objective_id == "oil_delivery" and game.phase == "formula", "Guaranteed oil objective uses the existing care entry")
	await ready_ui()

func _first_note(language: String) -> void:
	var game = main.game
	var story: Dictionary = game.regular_customer_story()
	require(game.order_customer == "Deniz" and story.customer_id == "deniz" and story.first_job_id == game.order_job_id, "First visit has a stable customer and generated order")
	var before := Save.to_dictionary(game)
	var note := named("HomeDenizNote") as Button
	_require_visible_note(note)
	if language == "tr":
		await tap("HomeDenizNote")
		require(named("DenizNoteCopy").text == main.tr(game.RegularCustomer.FIRST_NOTE), "First dialogue tells why Deniz brought the T-shirt")
		await capture(language + "-first-note")
		var stale: Callable = named("DenizNoteClose").pressed.get_connections()[0].callable
		await tap("DenizNoteClose")
		await tap("HomeDenizNote")
		stale.call()
		require(main.modal_overlay.visible, "A close signal from an older note cannot dismiss the current one")
		await tap("DenizNoteClose")
	else:
		require(not main.modal_overlay.visible, "English fixture skips the note and keeps the normal basket entry")
	require(Save.to_dictionary(game) == before, "Reading or ignoring the note has no gameplay cost")

func _deliver_and_return(language: String, reduced: bool) -> void:
	var game = main.game
	var first_id: String = game.order_job_id
	var piece: int = game.stained_piece()
	require(main.active_view == "game" and game.phase == "formula", "Normal start opens the guaranteed oil treatment")
	await press(main.help_button)
	require(main.help_overlay.visible and main.help_text.text.length() > 0, "Free recipe help is still available")
	await tap("WorkHelpClose")
	if language == "en":
		await play_one_step()
		await ready_ui()
		var wrong_moves: Array[String] = game.formula_action_options()
		wrong_moves.erase(game.current_stain().action_one)
		require(not wrong_moves.is_empty(), "Actual oil move has a distractor")
		await tap("Move_" + wrong_moves[0])
		await ready_ui()
		require(game.piece_quality[piece] == 92, "Real wrong move creates a lower first garment quality")
	await _finish_current_order()
	var quality: int = game.regular_customer_story().first_quality
	require(game.order_job_id == first_id and quality == (100 if language == "tr" else 92), "Actual first delivery saves its specific garment result")
	require(game.delivery_objectives().any(func(goal: Dictionary) -> bool: return goal.id == "oil_delivery"), "The first main goal still advances")
	await capture(language + "-first-delivery")
	var path := output.path_join(language + "-first-delivery.json")
	require(Save.save_to_disk(game, path), "Write completed first visit to disk")
	await _reload(language, reduced, path)
	game = main.game
	require(game.order_customer == "Deniz" and game.order_job_id == first_id and game.regular_customer_story().first_quality == quality, "New scene restores customer, basket and first result")
	await tap("HomeStart")
	await ready_ui()
	await tap("DeliveryContinue")
	await clear_teaching()
	require(game.order_chapter_id == "colored_basket" and game.order_objective_id == "wine_delivery" and game.order_customer == "Deniz", "Normal next order schedules Deniz's return on wine")
	var return_id: String = game.order_job_id
	require(game.regular_customer_story().return_job_id == return_id and return_id != first_id, "Return has its own persisted order identity")
	var expected: String = game.RegularCustomer.RETURN_CLEAN_NOTE if language == "tr" else game.RegularCustomer.RETURN_NOTE
	var before := Save.to_dictionary(game)
	var note := named("WorkDenizNote") as Button
	if note == null:
		await press(main.help_button)
		note = named("HelpDenizNote") as Button
	_require_visible_note(note)
	await press(note)
	require(named("DenizNoteCopy").text == main.tr(expected), "Return dialogue reflects the actual first garment result")
	await capture(language + "-return-note")
	await tap("DenizNoteClose")
	require(Save.to_dictionary(game) == before, "Closing return note leaves the order and price intact")
	await _finish_current_order()
	require(game.delivery_objectives().any(func(goal: Dictionary) -> bool: return goal.id == "wine_delivery"), "Return delivery counts through the existing chapter goal")
	require(game.regular_customer_story().first_quality == quality and game.order_job_id == return_id, "Return delivery cannot overwrite first quality")
	await capture(language + "-return-delivery")
	await tap("ChapterUnlockContinue" if named("ChapterUnlockContinue") != null else "DeliveryContinue")
	await clear_teaching()
	require(game.order_job_id != return_id and game.regular_customer_note().is_empty(), "The next basket has no third dialogue")

func _finish_current_order() -> void:
	var game = main.game
	for step in range(90):
		if game.phase == "delivery":
			break
		await play_one_step()
		await ready_ui()
	require(game.phase == "delivery" and game.last_delivery_accepted, "Rendered care, wash, dry and folds complete the usual delivery")

func _reload(language: String, reduced: bool, path: String) -> void:
	main.queue_free()
	await process_frame
	await create_scene(language)
	require(Save.load_from_disk(main.game, path), "Restore the real save into the game UI")
	main.settings.reduced_motion = reduced
	main.care_motion.duration_scale = 0.2
	main.game.dev_wash_seconds = 1
	main._queue_render()
	await ready_ui()

func _require_visible_note(button: Button) -> void:
	require(button != null and button.size.x >= 48 and button.size.y >= 48 and Rect2(Vector2.ZERO, Vector2(root.size)).encloses(button.get_global_rect()), "Optional note keeps a full visible touch target")
