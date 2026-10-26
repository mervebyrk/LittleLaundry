extends SceneTree

const Registry = preload("res://scripts/product_visual_registry.gd")
const Viewer = preload("res://scripts/product_viewer.gd")
const State = preload("res://scripts/game_state.gd")
const Responsive = preload("res://scripts/responsive_layout.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _run() -> void:
	check(Registry.PRODUCT_IDS.size() == State.PRODUCTS.size(), "All game products need approved visuals")
	check(Registry.model_path("unknown").is_empty(), "Unknown IDs must not produce arbitrary paths")
	for id in State.PRODUCTS:
		check(id in Registry.PRODUCT_IDS, "Missing visual ID: " + id)
		var path: String = Registry.model_path(id)
		check(ResourceLoader.exists(path), "Missing GLB: " + id)
		check(ResourceLoader.exists(Registry.thumbnail_path(id)), "Missing thumbnail: " + id)
		var viewer := Viewer.new()
		root.add_child(viewer)
		check(viewer.setup(path), "Cannot build viewer: " + id)
		var extent: Vector3 = viewer.model_bounds.size
		check(extent.length() > 0.03 and extent.length() < 0.40, "Review props/default cube leaked into " + id + ": " + str(extent))
		check(_has_only_product_nodes(viewer._orbit), "Camera/light leaked into GLB: " + id)
		check(viewer._viewport.own_world_3d, "Viewer must isolate its environment")
		for dimensions in [Vector2(280, 220), Vector2(358, 220), Vector2(700, 220)]:
			viewer.size = dimensions
			viewer._refresh()
			check(viewer._camera.size >= viewer._normalized_size.y and viewer._camera.size * dimensions.x / dimensions.y >= viewer._normalized_size.x, "Product must fit both panel axes: " + id)
		viewer.rotate_product(Vector2(30, 900))
		check(viewer._orbit.rotation.x <= 0.61 and viewer._orbit.rotation.y > 0.0, "Drag must orbit and clamp pitch: " + id)
		for frame in range(4):
			await process_frame
		check(viewer._viewport.render_target_update_mode == SubViewport.UPDATE_WHEN_VISIBLE, "Viewer must render only while visible")
		viewer.queue_free()
		await process_frame
	check(Responsive.product_columns(296) == 2 and Responsive.product_columns(700) == 3 and Responsive.product_columns(1100) == 4, "Shelf columns must follow content width")
	# Exercise the real navigation target rather than a standalone demo only.
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.auto_demo = false
	root.add_child(main)
	main.runtime_timer.stop()
	main.game.completed_orders = 3
	main.active_view = "closet"
	main.selected_closet_product = "glycerin"
	main._render()
	await process_frame
	var approved: TextureRect = main.find_child("ProductApprovedRender", true, false)
	check(approved != null and approved.texture.resource_path == Registry.thumbnail_path("glycerin"), "Detail must show the approved render rather than legacy SVG")
	var toggle: Button = main.find_child("Product3DMode", true, false)
	toggle.pressed.emit()
	for frame in range(3):
		await process_frame
	check(main.find_child("Product3DViewer", true, false) != null, "3D mode must open the actual GLB viewer")
	var detail_visual: Control = main._product_model_view("lemon")
	check(detail_visual is Viewer, "Catalog 3D mode must not fall back to legacy art")
	detail_visual.free()
	check(main._product_icon("lemon").resource_path == Registry.thumbnail_path("lemon"), "Gameplay icons must use the approved render")
	main.queue_free()
	await process_frame
	print("PASS: 10 runtime models, icons, isolated viewers, orbit, scale and shelf integration" if failures == 0 else "FAIL: product integration (%d)" % failures)
	quit(0 if failures == 0 else 1)

func _has_only_product_nodes(node: Node) -> bool:
	if node is Camera3D or node is Light3D:
		return false
	for child in node.get_children():
		if not _has_only_product_nodes(child):
			return false
	return true
