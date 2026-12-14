extends "res://tools/test_release_chain_ui.gd"

const KEY := "coffee:dried"

func _initialize() -> void:
	if DisplayServer.get_name() != "headless":
		root.set_flag(Window.FLAG_NO_FOCUS, true)
	super._initialize()

func _focus_native_window() -> void:
	await wait_ui()

func click(label: String) -> void:
	await super.click(main.tr(label))

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Recipe mastery UI requires a real render driver")
		quit(1)
		return
	var path := ""
	output = "/tmp/ll-recipe-mastery-ui"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--fixture="):
			path = argument.trim_prefix("--fixture=")
		elif argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for fixture in [[Vector2i(320, 568), "tr"], [Vector2i(844, 390), "en"]]:
		var extent: Vector2i = fixture[0]
		var language: String = fixture[1]
		var label := "%d-%s" % [extent.x, language]
		root.content_scale_size = extent
		root.size = extent
		await create_scene(language)
		require(Save.load_from_disk(main.game, path), "Load two delivered jobs and a fresh third basket")
		main.settings.reduced_motion = true
		main.care_motion.duration_scale = 0.1
		main.game.dev_wash_seconds = 1
		main._queue_render()
		await ready_ui()
		var game = main.game
		var job: String = game.order_job_id
		var wallet: int = game.coins
		await tap("Nav_atlas")
		await tap("Recipe_coffee_dried")
		require(main.selected_book_stain == KEY, "Known coffee recipe opens from Book")
		require(contains_text(main, main.tr("Teslim ustalığı · %d/%d") % [2, 3]), "Book shows two of three real deliveries")
		await capture("book-before-" + label)
		if language == "tr":
			await tap("PracticeRecipe_coffee_dried")
			var lesson: RefCounted = main.notebook_practice
			require(lesson != null, "Optional recipe practice still opens")
			for step in range(12):
				if lesson.completed():
					break
				var cursor: int = lesson.cursor
				await tap("PracticeApply")
				for frame in range(20):
					if lesson.cursor != cursor:
						break
					await wait_ui()
				require(lesson.cursor == cursor + 1, "Practice advances through an actual input")
			require(lesson.completed() and game.recipe_delivery_count(KEY) == 2 and game.coins == wallet, "Completed practice grants neither mastery nor gold")
			await tap("PracticeClose")
		await click("Siparişe dön")
		await ready_ui()
		require(main.active_view == "game" and game.order_job_id == job, "Free teaching returns to the same basket")
		for step in range(120):
			await ready_ui()
			if game.phase == "delivery":
				break
			await play_one_step()
		await ready_ui()
		require(game.phase == "delivery" and game.recipe_delivery_count(KEY) == 3, "Actual care to delivery earns the third credit")
		require(game.last_payment == 30 and game.coins == wallet + game.last_payment, "Mastery does not modify the wallet")
		require(named("DeliveryRecipeMastery") != null and contains_text(main, main.tr("Teslim ustalığı")), "The regular receipt shows mastery")
		var receipt: Control = named("DeliveryRecipeMastery")
		require((main.content.get_parent() as ScrollContainer).get_global_rect().grow(1).encloses(receipt.get_global_rect()), "Mastery fits on the receipt without scrolling")
		await capture("delivery-" + label)
		var saved := output.path_join("paid-" + label + ".json")
		require(Save.save_to_disk(game, saved), "Write the earned badge and actual receipt")
		main.queue_free()
		await process_frame
		await create_scene(language)
		require(Save.load_from_disk(main.game, saved), "Reload in a new UI scene")
		main._queue_render()
		await ready_ui()
		await tap("Nav_atlas")
		await tap("Recipe_coffee_dried")
		require(contains_text(main, main.tr("Teslim ustalığı · %d/%d") % [3, 3]), "Book shows the earned badge after reload")
		require(main.game.order_job_id == job and main.game.coins == wallet + 30, "Opening the book never replays payment")
		await capture("book-earned-" + label)
		main.queue_free()
		await process_frame
	print("Recipe delivery mastery UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func capture(name: String) -> void:
	await process_frame
	RenderingServer.force_draw(false)
	var image := root.get_texture().get_image()
	require(image != null and not image.is_empty() and image.save_png(output.path_join(name + ".png")) == OK, "Captured rendered view: " + name)
