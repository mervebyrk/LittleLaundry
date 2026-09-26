extends SceneTree

# Captures the current main screen for quick visual regression review.
# Usage: Godot --path . --script tools/capture_ui.gd -- --output=/tmp/little-laundry.png --size=390x844

func _initialize() -> void:
	_capture.call_deferred()

func _capture() -> void:
	var output_path := "/tmp/little-laundry-home.png"
	var capture_size := Vector2i(390, 844)
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output_path = argument.trim_prefix("--output=")
		elif argument.begins_with("--size="):
			var dimensions := argument.trim_prefix("--size=").split("x")
			if dimensions.size() == 2:
				capture_size = Vector2i(maxi(320, int(dimensions[0])), maxi(568, int(dimensions[1])))
	root.size = capture_size
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	for _frame in range(8):
		await process_frame
	var image := root.get_texture().get_image()
	if image == null:
		push_error("UI capture needs a display-backed renderer; do not run this tool with --headless")
		quit(1)
		return
	var result := image.save_png(output_path)
	if result != OK:
		push_error("Could not save UI capture to %s" % output_path)
		quit(1)
		return
	print("Saved UI capture: %s" % output_path)
	quit(0)
