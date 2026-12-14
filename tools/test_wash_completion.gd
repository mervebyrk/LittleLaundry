extends SceneTree
## Reproduce finished loads blocked by an optional side job, without player saves.
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		push_error(message)

func settle() -> void:
	for i in range(8):
		await process_frame

func continue_button(node: Node) -> Button:
	if node is Button and node.text == "Yan işi bırak ve kurutmaya geç":
		return node
	for child in node.get_children():
		var found := continue_button(child)
		if found != null:
			return found
	return null

func run() -> void:
	for side_open in [false, true]:
		var view := SubViewport.new()
		view.size = Vector2i(390, 844)
		root.add_child(view)
		var main = load("res://scenes/Main.tscn").instantiate()
		main.preview_mode = true
		main.preview_language = "tr"
		main.dev_tools_enabled = false
		view.add_child(main)
		main.runtime_timer.stop()
		main.active_view = "game"
		main.game.completed_orders = 3
		main.game.set_order(["white_shirt", "silk_blouse", "jeans"], [{"id": "coffee", "variant": "dried", "piece": 0}])
		main.game.phase = "wash"
		main.game.side_task_stain_index = 0
		main.side_care_open = side_open
		var now := int(Time.get_unix_time_from_system())
		main.game.wash_queue.start_job(3, "white", "normal", now - 100, 1)
		main.game.wash_queue.start_job(3, "colored", "delicate", now - 90, 1)
		main.game.wash_queue.start_job(3, "dark", "normal", now, 60)
		main.game.wash_index = 3
		main._render()
		await settle()
		check(continue_button(main.task_actions) == null, "Running last load must not offer drying")
		main._continue_to_drying()
		check(main.game.phase == "wash" and main.game.side_task_stain_index == 0, "Premature continuation must preserve running wash and side job")
		main.game.wash_queue.jobs[2].finishes_at = now - 1
		main._on_runtime_tick()
		await settle()
		check(main.game.phase == "wash", "Finished laundry must not silently abandon side work")
		if side_open:
			check(continue_button(main.task_actions) == null, "Side screen should offer a non-destructive return")
			var back: Button = main.find_child("LegacySideReturnToWasher", true, false)
			check(back != null, "Ready side screen offers a return to the washer")
			if back != null:
				back.pressed.emit()
			await create_timer(0.12).timeout
			await settle()
			check(not main.side_care_open and main.game.side_task_stain_index == 0, "Returning keeps optional work")
		var button := continue_button(main.task_actions)
		check(button != null, "Machine screen must offer explicit continuation when washing finishes")
		if OS.get_cmdline_user_args().has("--capture"):
			view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
			await process_frame
			RenderingServer.force_draw(false)
			view.get_texture().get_image().save_png("/tmp/ll-wash-ready-%s.png" % str(side_open))
		var coins: int = main.game.coins
		var stock: Dictionary = main.game.stock.duplicate(true)
		var quality: int = main.game.order_quality
		if button != null:
			button.pressed.emit()
		await settle()
		check(main.game.phase == "dry" and main.game.side_task_stain_index == -1, "Continue must end optional work and display actual drying phase")
		check(main.game.coins == coins and main.game.stock == stock and main.game.order_quality == quality, "Leaving side work must not grant coins, refund doses or damage main laundry")
		check(main.current_art != null and main.game.wash_queue.jobs_for_order(3).is_empty(), "Drying screen must mount its garment and clear completed jobs")
		view.queue_free()
		await settle()
	print("Wash completion / optional side-job regression failures: ", failures)
	quit(failures)
