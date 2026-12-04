extends "res://tools/test_home_layout_ui.gd"

const BACKDROP = preload("res://scripts/room_backdrop.gd")

func check_camera(extent: Vector2i, texture: Texture2D) -> void:
	var viewport := Vector2(extent)
	var camera := BACKDROP.art_layout(viewport, "home")
	var bounds: Rect2 = camera.rect
	require(camera.texture == texture, "The illustration matches the window aspect ratio")
	var extension: Rect2 = camera.floor_extension
	var coverage := bounds.merge(extension) if extension.has_area() else bounds
	require(coverage.grow(1).encloses(Rect2(Vector2.ZERO, viewport)), "Illustration covers the entire window")
	require(is_equal_approx(bounds.size.aspect(), texture.get_size().aspect()), "Camera preserves illustration proportions")
	require(camera.floor_y >= viewport.y * 0.40 and camera.floor_y <= viewport.y * 0.64, "Baseboard remains inside the scene")

func check_props() -> void:
	var room = named("HomeRoom")
	var props: Dictionary = room.prop_layout()
	var room_bounds := Rect2(Vector2.ZERO, room.size).grow(1.0)
	for prop in ["washer", "table", "plant", "cushion"]:
		var bounds: Rect2 = props[prop]
		require(bounds.has_area() and room_bounds.encloses(bounds), "Room prop fits its scene: " + prop)
		require(bounds.end.y >= float(props.floor_y), "Room prop reaches the floor: " + prop)
	var washer: Rect2 = props.washer
	var table: Rect2 = props.table
	var plant: Rect2 = props.plant
	require(washer.size.y > table.size.y and table.size.y > plant.size.y, "Washer, table and plant keep their relative scale")
	require(table.end.x <= plant.position.x and plant.end.x <= washer.position.x, "Floor props have separate positions")
	var line: Rect2 = props.line
	if line.has_area():
		require(room_bounds.encloses(line) and line.end.y < plant.position.y, "Hanging cloth fits on the wall above the floor props")

func check_scene_text(label: Label) -> void:
	var ink := label.get_theme_color("font_color").srgb_to_linear().get_luminance()
	var outline := label.get_theme_color("font_outline_color").srgb_to_linear().get_luminance()
	require(label.get_theme_constant("outline_size") == 3, "Text over the illustration has a thin outline")
	require((outline + 0.05) / (ink + 0.05) >= 7.0, "Scene text contrasts with its outline")

func _run() -> void:
	output = "/tmp/ll-shipped-layout-ui"
	DirAccess.make_dir_recursive_absolute(output)
	require(root.content_scale_mode == Window.CONTENT_SCALE_MODE_DISABLED, "Shipped desktop window uses its actual size")
	for sample in [
		[Vector2i(320, 568), BACKDROP.PORTRAIT],
		[Vector2i(390, 844), BACKDROP.PORTRAIT],
		[Vector2i(568, 320), BACKDROP.LANDSCAPE],
		[Vector2i(844, 390), BACKDROP.LANDSCAPE],
		[Vector2i(768, 1024), BACKDROP.PORTRAIT],
		[Vector2i(1024, 768), BACKDROP.TABLET],
	]:
		var extent: Vector2i = sample[0]
		root.size = extent
		await create_scene("tr")
		await wait_ui()
		require(main.get_viewport_rect().size == Vector2(extent), "Layout sees the actual window: " + str(extent))
		assert_home()
		check_camera(extent, sample[1])
		check_props()
		var heading: Label = named("HomeResumeHeading")
		if extent == Vector2i(1024, 768):
			check_scene_text(heading)
		else:
			require(heading.get_theme_constant("outline_size") == 0, "Text on paper keeps its regular styling")
		await capture("%dx%d-home" % [extent.x, extent.y])
		main.queue_free()
		await process_frame

	root.size = Vector2i(390, 844)
	await create_scene("en")
	await tap("HomeStart")
	var job: String = main.game.order_job_id
	var phase: String = main.game.phase
	for extent in [Vector2i(568, 320), Vector2i(844, 390), Vector2i(1024, 768), Vector2i(390, 844)]:
		root.size = extent
		await wait_ui()
		require(main.get_viewport_rect().size == Vector2(extent), "Active work uses the resized window")
		require(main.game.order_job_id == job and main.game.phase == phase, "Resize preserves the working order and phase")
		require(Rect2(Vector2.ZERO, Vector2(extent)).grow(1).encloses(main.task_dock.get_global_rect()), "Task frame remains within the window")
		check_scene_text(named("WorkObjective"))
		var inactive_stage: Control = named("WorkStage_1")
		check_scene_text(inactive_stage.get_child(0))
		if extent.x > extent.y and extent.y < 520:
			var test_button: Control = named("FeelTest_pinch")
			var work_body := main.content.get_parent() as ScrollContainer
			require(test_button != null and work_body.get_global_rect().encloses(test_button.get_global_rect()), "Fabric test is reachable without scrolling")
		await capture("%dx%d-work" % [extent.x, extent.y])
		if extent == Vector2i(844, 390):
			await tap("FeelTest_pinch")
			await wait_ui()
			require(named("FeelTestApply") != null, "Real pointer input selects the landscape fabric test")
	print("Shipped layout UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
