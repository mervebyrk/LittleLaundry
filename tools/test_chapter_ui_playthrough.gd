extends SceneTree

# Real pointer events through the shipped UI. No GameState mutation or phase skips.
const Probe = preload("res://scripts/fabric_probe.gd")
var main: Control
var checks := 0
var output := "/tmp/ll-chapter-playthrough"

func _initialize() -> void:
	_run.call_deferred()

func require(value: bool, message: String) -> void:
	if not value:
		push_error(message)
		quit(1)
		assert(value, message)
	checks += 1
	print("PASS: ", message)

func wait_ui(seconds: float = 0.6) -> void:
	await create_timer(seconds).timeout
	for _frame in range(3):
		await process_frame

func nodes(node: Node) -> Array[Node]:
	var result: Array[Node] = [node]
	for child in node.get_children():
		result.append_array(nodes(child))
	return result

func contains_text(node: Node, text: String) -> bool:
	for child in nodes(node):
		if child is Label and child.text == text:
			return true
	return false

func find_button(text: String) -> Button:
	for node in nodes(main):
		if node is Button and node.is_visible_in_tree() and not node.disabled:
			if node.text == text or node.text.begins_with(text + " ·") or contains_text(node, text):
				return node
	return null

func pointer(position: Vector2, pressed: bool) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = position
	motion.global_position = position
	root.push_input(motion, true)
	var event := InputEventMouseButton.new()
	event.position = position
	event.global_position = position
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	root.push_input(event, true)

func press(control: Control, hold: float = 0.08) -> void:
	var parent := control.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			parent.ensure_control_visible(control)
		parent = parent.get_parent()
	await wait_ui(0.15)
	var position := control.get_global_rect().get_center()
	pointer(position, true)
	await create_timer(hold).timeout
	pointer(position, false)
	await wait_ui()

func click(text: String) -> void:
	while main.care_motion.busy or main.view_transitioning:
		await wait_ui(0.1)
	var button: Button
	for _attempt in range(80):
		button = find_button(text)
		if button != null:
			break
		await wait_ui(0.2)
	require(button != null, "UI button: " + text)
	await press(button)

func capture(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		print("SKIP render: ", name)
		return
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	require(picture != null and not picture.is_empty(), "Rendered viewport: " + name)
	require(picture.save_png(output + "/" + name + ".png") == OK, "Screenshot saved: " + name)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(output)
	root.size = Vector2i(390, 844)
	main = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.preview_language = "tr"
	main.dev_tools_enabled = false
	root.add_child(main)
	await wait_ui(1.0)
	require(main.game.chapter_summary().index == 0, "First chapter starts locked at 0/1")
	require(main._chapter_progress_text().contains("0/1"), "Home shows current chapter and objective")
	await capture("01-home")
	await click("Oynamaya başla")
	require(main.active_view == "game", "Home button opened gameplay")
	await click("Sık")
	var probe: Control
	for node in nodes(main):
		if node.get_script() == Probe:
			probe = node
	require(probe != null, "Fabric probe present")
	await press(probe, 0.85)
	require(main.game.fabric_tests.has("pinch"), "Real hold completed fabric test")
	await click("Pamuk")
	await click("Şimdi sen dene")
	await click("Anladım")
	await click("Gliserin")
	await click("Uygula · 1 doz")
	await click("10 dk yumuşat")
	await click("Sıvı sabun")
	await click("Uygula · 1 doz")
	for _repeat in range(3):
		await click("Tamponla")
	require(main.game.chapter_summary().index == 0, "Cleaning alone does not unlock chapter")
	await click("Hazırla")
	for label in ["Cepleri boşalt", "Düğmeleri kapat", "Ters çevir", "Beyazlar", "Beyazlar", "Normal"]:
		await click(label)
	await capture("02-washing")
	for _second in range(25):
		if main.game.phase == "dry":
			break
		await wait_ui(1.0)
	require(main.game.phase == "dry", "Real machine timer completed")
	await click("Anladım")
	await click("Güneşte as")
	for label in ["Sola katla", "Sağa katla", "Yukarı katla"]:
		await click(label)
	require(main.game.phase == "delivery", "Final fold delivered order")
	require(main.game.chapter_summary().index == 1, "Real delivery unlocked chapter 2")
	require(main.game.coins == 42 and main.game.completed_orders == 1, "Delivery paid 30 gold once")
	require(main._chapter_progress_text().contains("0/3"), "Result shows new chapter goals 0/3")
	while main.care_motion.busy or main.view_transitioning:
		await wait_ui(0.1)
	await wait_ui(0.5)
	require(contains_text(main, "Yeni bölüm açıldı!"), "Rendered receipt announces chapter unlock")
	await capture("03-chapter-unlocked")
	await click("Yeni sipariş")
	require(main.game.chapter_summary().index == 1 and main.game.coins == 42, "Next order preserves chapter without paying twice")
	require(main.game.order_objective_id == "oil_delivery", "Next visible order guarantees the missing oil objective")
	require(main.game.current_stain().id == "oil" and main.game.current_stain().variant == "cotton", "Next care table contains the guaranteed oil recipe")
	for garment in main.game.order_garments:
		require(main.game.chapters.available("garments").has(garment), "Next order has no locked garment")
	await wait_ui(0.5)
	await capture("04-guaranteed-next-order")
	print("PASS: actual UI chapter playthrough; checks=", checks, "; display=", DisplayServer.get_name())
	main.queue_free()
	await process_frame
	quit(0)
