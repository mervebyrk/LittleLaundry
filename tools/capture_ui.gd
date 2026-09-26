extends SceneTree

# Captures the current main screen for quick visual regression review.
# Usage: Godot --path . --script tools/capture_ui.gd -- --output=/tmp/little-laundry.png --size=390x844

func _initialize() -> void:
	_capture.call_deferred()

func _capture() -> void:
	var output_path := "/tmp/little-laundry-home.png"
	var capture_size := Vector2i(390, 844)
	var preview := "home"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output_path = argument.trim_prefix("--output=")
		elif argument.begins_with("--screen="):
			preview = argument.trim_prefix("--screen=")
		elif argument.begins_with("--size="):
			var dimensions := argument.trim_prefix("--size=").split("x")
			if dimensions.size() == 2:
				capture_size = Vector2i(maxi(320, int(dimensions[0])), maxi(568, int(dimensions[1])))
	# Render at the requested logical size even when the host desktop is shorter.
	for screen in preview.split(","):
		var destination := output_path
		if preview.contains(","):
			destination = output_path.get_basename() + "-" + screen + ".png"
		if not await _capture_screen(screen, capture_size, destination):
			quit(1)
			return
	quit(0)

func _capture_screen(preview: String, capture_size: Vector2i, output_path: String) -> bool:
	var viewport := SubViewport.new()
	viewport.size = capture_size
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	viewport.add_child(main)
	main.runtime_timer.stop()
	if preview != "home":
		main.active_view = "game"
		if preview == "action":
			main.game.toggle_product("glycerin")
			main.game.apply_formula()
		elif preview == "empty":
			main.game.stock.glycerin = 0
		elif preview == "products":
			main.game.completed_orders = 3
		elif preview in ["program", "waiting"]:
			main.game.phase = "wash"
			main.game.select_wash_group("white")
			if preview == "waiting":
				main.game.run_wash_program("normal")
		elif preview in ["prepare", "sort", "wash", "dry", "fold", "delivery"]:
			main.game.phase = preview
			if preview == "delivery":
				main.game.last_delivery_accepted = true
				main.game.last_payment = 70
		elif preview in ["closet", "room", "atlas"]:
			main.game.completed_orders = 3
			main.game.discovered_stains.append("coffee")
			main.active_view = preview
	main._render()
	for _frame in range(24):
		await process_frame
	print("UI bounds: viewport=", viewport.size, " shell=", main.root_layout.get_global_rect(), " dock=", main.task_dock.get_global_rect())
	var image := viewport.get_texture().get_image()
	if image == null:
		push_error("UI capture needs a display-backed renderer; do not run this tool with --headless")
		viewport.queue_free()
		return false
	var result := image.save_png(output_path)
	if result != OK:
		push_error("Could not save UI capture to %s" % output_path)
		viewport.queue_free()
		return false
	print("Saved UI capture: %s" % output_path)
	viewport.queue_free()
	await process_frame
	return true
