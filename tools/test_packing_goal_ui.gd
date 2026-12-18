extends "res://tools/test_release_chain_ui.gd"

const Fixture = preload("res://tools/packing_goal_fixture.gd")
var progression: Script = Fixture.Chapters
var baseline := false

func click(label: String) -> void:
	await super.click(main.tr(label))

func _run() -> void:
	require(DisplayServer.get_name() != "headless", "Native renderer required")
	var arguments := OS.get_cmdline_user_args()
	baseline = arguments.has("--baseline")
	output = "/tmp/ll-packing-goal-ui"
	for argument in arguments:
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var landscape := arguments.has("--landscape")
	var extent := Vector2i(568, 320) if landscape else Vector2i(320, 568)
	var language := "en" if landscape else "tr"
	root.content_scale_size = extent
	root.size = extent
	await _prepare_chapter(language)
	await tap("HomeStart")
	await clear_teaching()
	if not baseline:
		await _chapter_view("0/1", true)
		await tap("ChapterGo_" + Fixture.GOAL_ID)
	await _start_wash()
	var initial_wallet: int = main.game.coins
	var initial_stock: Dictionary = main.game.stock.duplicate()
	await tap("RecoveryEntry")
	if baseline:
		if main.game.customer_offer().kind != "packing":
			await tap("CustomerOfferDecline")
			await tap("RecoveryNext")
	else:
		require(main.game.customer_offer().kind == "packing", "First customer is guaranteed packing")
		_require_goal_cue("Bölüm hedefi")
	await capture("packing-offer")
	if not baseline:
		var prior: Dictionary = main.game.customer_offer()
		await tap("CustomerOfferDecline")
		require(Fixture.count(main.game.chapter_summary()) == 0 and main.game.coins == initial_wallet,
			"Decline leaves goal and gold untouched")
		await tap("RecoveryNext")
		require(main.game.customer_offer().kind == "packing" and main.game.customer_offer().id != prior.id,
			"An explicit new offer guarantees the same kind with a fresh offer ID")
	await tap("RecoveryStart")
	var task_id: String = main.game.customer_small_job().id
	if not baseline:
		require(Fixture.count(main.game.chapter_summary()) == 0, "Accepting leaves the goal pending")
		var task: Dictionary = main.game.customer_small_job()
		var options: Array = main.game.SmallJob.options(task)
		options.erase(main.game.SmallJob.target(task))
		await tap("SmallJobChoice_" + str(options.front()))
		require(main.game.customer_small_job().step == 0 and Fixture.count(main.game.chapter_summary()) == 0,
			"Wrong garment does not advance packing or the goal")
	for step in range(3):
		var task: Dictionary = main.game.customer_small_job()
		var action: String = "SmallJobChoice_" + main.game.SmallJob.target(task)
		var stale: Callable = named(action).pressed.get_connections()[0].callable
		await tap(action)
		await _wait_packing()
		require(main.game.customer_small_job().step == step + 1, "Real pointer places one garment in its package")
		stale.call()
		require(main.game.customer_small_job().step == step + 1, "An old choice cannot place or pay twice")
		if step == 0 and not baseline:
			require(Fixture.count(main.game.chapter_summary()) == 0 and main.game.coins == initial_wallet,
				"One placement does not complete the goal")
			await _restore_wash(language, task_id)
	require(main.game.customer_offer().status == "completed" and main.game.coins == initial_wallet + 5,
		"Final placement pays the shown five gold once")
	require(main.game.stock == initial_stock and main.game.hearts == 5, "Packing preserves main stock and lives")
	if not baseline:
		_require_goal_cue("Bölüm hedefi · %d/%d", [1, 1])
		require(Fixture.count(main.game.chapter_summary()) == 1 and main.game.chapter_summary().completed == 1,
			"Only the packing goal is checked off")
	await capture("packing-receipt")
	if not baseline:
		await tap("RecoveryBack")
		await _chapter_view("1/1", false)
		await tap("ChapterGo_oil_delivery")
		await _finish_main_delivery()
	print("Packing goal UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _prepare_chapter(language: String) -> void:
	await create_scene(language)
	var game: LaundryGameState = main.game
	if not baseline:
		game.chapters = progression.new(Fixture.catalog())
	require(game.chapters.debug_complete_objective("coffee_delivery"), "Fixture opens the second chapter")
	game.completed_orders = 1
	game.known_fabrics.assign(["cotton"])
	for product in game.chapters.eligible_content().products:
		game.stock[product] = 4
	seed(7004)
	require(game.reset() and game.order_objective_id == "oil_delivery", "Main objective still generates an oil order")
	main.settings.reduced_motion = language == "en"
	main.care_motion.duration_scale = 0.2
	await ready_ui()

func _chapter_view(expected_count: String, show_hint: bool) -> void:
	if named("ChapterMapEntry") != null:
		await tap("ChapterMapEntry")
	else:
		await tap("TrayHelp")
		await tap("HelpChapterMap")
	await tap("ChapterInspect_1")
	var row := named("ChapterGoal_" + Fixture.GOAL_ID)
	require(row != null and contains_text(row, expected_count), "Chapter displays the saved packing count: " + expected_count)
	require(named("ChapterRecipe_oil_delivery") != null, "The main goal's free recipe remains available")
	require((named("ChapterSideGoalHint") != null) == show_hint, "Unfinished packing tells the player when the customer arrives")
	if show_hint:
		await tap("ChapterRecipe_oil_delivery")
		await click("Kitabı kapat")
		require(main.active_view == "chapters", "Free recipe opens and returns to the active chapter")
	await capture("chapter-" + expected_count.replace("/", "-"))

func _start_wash() -> void:
	for step in range(70):
		if named("RecoveryEntry") != null:
			break
		var game: LaundryGameState = main.game
		game.dev_wash_seconds = 150 if game.phase == game.PHASE_WASH and game.wash_index == game.active_wash_order().size() - 1 else 1
		await play_one_step()
		await ready_ui()
	require(named("RecoveryEntry") != null and main.game.recovery_available(), "A normal wash opens the customer counter")

func _require_goal_cue(label: String, values: Array = []) -> void:
	var cue := named("CustomerOfferChapterGoal") as Label
	var expected := main.tr(label) if values.is_empty() else main.tr(label) % values
	require(cue != null and cue.text == expected and main.modal_scroll.get_global_rect().grow(1).encloses(cue.get_global_rect()),
		"Packing goal indicator is visible and translated: " + expected)

func _wait_packing() -> void:
	for frame in range(15):
		await wait_ui()
		if main.modal_stack.find_child("PackingMotion", true, false) == null and main.modal_stack.find_child("SmallJobMotion", true, false) == null:
			return
	require(false, "Packing motion settles before the next interaction")

func _restore_wash(language: String, task_id: String) -> void:
	var path := output.path_join("in-progress.json")
	require(Save.save_to_disk(main.game, path), "Save the first placement during the active wash")
	main.queue_free()
	await process_frame
	await create_scene(language)
	main.game.chapters = progression.new(Fixture.catalog())
	require(Save.load_from_disk(main.game, path), "Fresh scene restores the exact customer job")
	main.settings.reduced_motion = language == "en"
	main.care_motion.duration_scale = 0.2
	main._queue_render()
	await ready_ui()
	await tap("HomeStart")
	await tap("RecoveryEntry")
	require(main.game.customer_small_job().id == task_id and main.game.customer_small_job().step == 1
		and Fixture.count(main.game.chapter_summary()) == 0, "Same job and placements resume without new goal credit")

func _finish_main_delivery() -> void:
	for washer in main.game.wash_queue.jobs:
		washer.finishes_at = int(Time.get_unix_time_from_system()) + 1
	for step in range(85):
		if main.game.phase == main.game.PHASE_DELIVERY:
			break
		await play_one_step()
		await ready_ui()
	require(main.game.phase == main.game.PHASE_DELIVERY and main.game.last_delivery_accepted,
		"Normal drying and folding deliver the actual oil basket")
	require(main.game.delivery_objectives().any(func(goal: Dictionary) -> bool: return goal.id == "oil_delivery"),
		"The oil order still receives its own objective receipt")
	require(Fixture.count(main.game.chapter_summary()) == 1 and main.game.chapters.current_index() == 1
		and main.game.ChapterProgression.next_order_objective(main.game.chapter_summary()).id == "wine_delivery",
		"Packing and the oil receipt leave the remaining wine objective active")
	await capture("main-delivery")
