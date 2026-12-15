extends "res://tools/test_gold_materials_ui.gd"

func _run() -> void:
	var baseline := "--baseline" in OS.get_cmdline_user_args()
	output = "/tmp/ll-v034-issue150/after"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var configurations := [[Vector2i(320, 568), "tr"], [Vector2i(568, 320), "en"]]
	if not baseline:
		configurations.append_array([[Vector2i(320, 568), "en"], [Vector2i(568, 320), "tr"]])
	for configuration in configurations:
		var extent: Vector2i = configuration[0]
		var language: String = configuration[1]
		root.content_scale_size = extent
		root.size = extent
		await exercise_basket(language, extent, baseline)
	print("Room basket UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func exercise_basket(language: String, extent: Vector2i, baseline: bool) -> void:
	await create_scene(language)
	var initial := named("HomeStart")
	require(main.task_actions.is_ancestor_of(initial), "First entry retains its separate play action")
	main.game.completed_orders = 1
	seed(150)
	require(main.game.reset(), "Create a real next order for the ready-basket fixture")
	main._queue_render()
	await wait_ui()
	var prefix := "%d-%s" % [extent.x, language]
	var job: String = main.game.order_job_id
	var phase: String = main.game.phase
	var wallet: int = main.game.coins
	await inspect_room(extent, baseline)
	await capture(prefix + "-ready")
	var action: Callable = named("HomeStart").pressed.get_connections()[0].callable
	await tap("HomeStart" if baseline else "HomeBasketTicket")
	for attempt in range(8):
		if not main.view_transitioning:
			break
		await wait_ui(0.1)
	require(main.active_view == "game" and main.game.order_job_id == job and main.game.phase == phase, "Real basket tap opens the correct station (%s, %s / %s)" % [main.active_view, main.game.phase, phase])
	action.call()
	require(main.active_view == "game" and main.game.order_job_id == job and main.game.phase == phase and main.game.coins == wallet and not main.view_transitioning, "A stale room action cannot reopen the basket")
	await tap("NavigationBack")
	await start_wash_fixture(language)
	await tap("NavigationBack")
	require(main.active_view == "home" and main.game.phase == "wash", "Real washer retains its station on return")
	await inspect_room(extent, baseline)
	await capture(prefix + "-washing")
	var path := output.path_join(prefix + "-running.json")
	require(Save.save_to_disk(main.game, path), "Running basket saves")
	main.queue_free()
	await process_frame
	await create_scene(language)
	require(Save.load_from_disk(main.game, path), "Running basket reloads")
	main._queue_render()
	await wait_ui()
	await inspect_room(extent, baseline)
	await tap("HomeMaterials")
	require(main.modal_overlay.visible, "Materials remains reachable")
	await tap("MaterialPlanClose")
	await capture(prefix + "-reload")
	await tap("HomeStart")
	require(main.active_view == "game" and main.game.phase == "wash" and main.game.order_job_id == job and main.game.coins == wallet, "Reloaded basket opens the same running washer")
	if not baseline and extent.x == 320 and language == "tr":
		main.game.coins = 60
		require(main.game.buy_workshop_decor("lavender_vase") and main.game.place_workshop_decor("lavender_vase"), "Place a table decoration for the foreground placement")
		await tap("NavigationBack")
		await inspect_room(extent, baseline)
		await capture(prefix + "-decor")
		await tap("HomeStart")
		require(main.game.order_job_id == job and main.game.phase == "wash", "Foreground basket still opens the same washer")
	main.queue_free()
	await process_frame

func inspect_room(extent: Vector2i, baseline: bool) -> void:
	if baseline:
		return
	var basket := named("HomeStart")
	var room := named("HomeRoom")
	var area := Rect2(Vector2.ZERO, Vector2(extent))
	require(room.is_ancestor_of(basket), "The room basket is the actual continue control")
	require(basket.size.x >= 48 and basket.size.y >= 48 and area.encloses(basket.get_global_rect()), "Basket is a fully visible touch target")
	require(not basket.accessibility_name.is_empty() and basket.focus_mode == Control.FOCUS_ALL, "Basket remains keyboard accessible")
	require(not basket.get_global_rect().intersects(named("HomeTitleCard").get_global_rect()), "Basket clears the brand")
	require(named("HomeResumeHeading") == null and named("HomeBasketStatus") != null, "Basket owns its short status without a duplicated heading")
	var ticket := named("HomeBasketTicket")
	require(ticket != null and basket.get_global_rect().grow(1).encloses(ticket.get_global_rect()), "The status ticket stays attached to the basket")
	var props: Dictionary = room.prop_layout()
	var table: Rect2 = props.table
	var contact_y := basket.position.y + basket.size.y * 0.94
	if room.decor_id.is_empty():
		require(is_equal_approx(contact_y, table.position.y + table.size.y * 0.23), "Basket sits at the tabletop contact point")
	else:
		require(contact_y >= table.end.y, "Basket clears the placed table decoration")
	for key in ["home", "workshop", "atlas"]:
		require(area.encloses(main.nav_buttons[key].get_global_rect()), "Room navigation remains visible: " + key)
