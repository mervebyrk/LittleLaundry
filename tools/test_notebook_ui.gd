extends SceneTree

# Real pointer events through the shipped UI. No GameState mutation or phase skips.
const Save = preload("res://scripts/save_data.gd")
const Probe = preload("res://scripts/fabric_probe.gd")
var main: Control
var checks := 0
var failed := false
var output := "/tmp/ll-chapter-playthrough"

func _initialize() -> void:
	_run.call_deferred()

func require(value: bool, message: String) -> void:
	if not value:
		failed = true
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
	var motion := InputEventMouseMotion.new()
	motion.position = position
	motion.global_position = position
	root.push_input(motion,true)
	for hover_frame in range(3): await process_frame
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
	await process_frame
	RenderingServer.force_draw(false)
	var picture := root.get_texture().get_image()
	require(picture != null and not picture.is_empty(), "Rendered viewport: " + name)
	require(picture.save_png(output + "/" + name + ".png") == OK, "Screenshot saved: " + name)

func _run() -> void:
	output = "/tmp/ll-notebook-playthrough"
	DirAccess.make_dir_recursive_absolute(output)
	var viewport := Vector2i(390, 844)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = viewport
	root.size = viewport
	main = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.dev_tools_enabled = false
	root.add_child(main)
	await wait_ui(1.0)
	var before: Dictionary = Save.to_dictionary(main.game)
	require(main._view_unlocked("atlas"), "Notebook accessible before first cleaning")
	main._set_active_view("atlas")
	await wait_ui()
	var coffee := main.find_child("Recipe_coffee_dried", true, false) as Button
	require(coffee != null and not coffee.disabled, "Required recipe open before discovery/success")
	var wine := main.find_child("Recipe_wine_set", true, false) as Button
	require(wine != null and wine.disabled, "Advanced variant remains chapter locked")
	await press(coffee)
	require(main.selected_book_stain == "coffee:dried", "Page selection uses exact variant key")
	require(main.find_child("WatchRecipe_dried", true, false) != null, "Full demo available before success")
	await capture("01-free-recipe")
	var product := main.find_child("RecipeProduct_glycerin", true, false) as Button
	require(product != null, "Recipe links to product detail")
	await press(product)
	require(main.modal_overlay.visible, "Product detail opens by actual pointer")
	await click("Kitabı kapat")
	require(main.game.coins == before.coins and main.game.stain_step == before.stain_step and main.game.selected_product == before.selected_product, "Reading preserves gold, selected product and care step")
	await press(main.find_child("WatchRecipe_dried", true, false))
	require(main.demo_overlay.visible, "Demo replay opens with pointer")
	await click("Tamam")
	require(not main.demo_overlay.visible, "Demo closes with pointer")
	await click("Tüm lekeler")
	await click("Bakım Defteri")
	await click("Bakım kartını aç")
	require(contains_text(main, "Sık hata: %s" % main.tr(main.StainCatalog.CARE_CARDS.white_shirt.miss)), "Mandatory garment care visible before perfect delivery")
	await capture("02-free-care")
	main.settings.reduced_motion = true
	main._set_language("en")
	viewport = Vector2i(320, 568)
	root.content_scale_size = viewport
	root.size = viewport
	main._open_book_tab("stains")
	await wait_ui()
	coffee = main.find_child("Recipe_coffee_dried", true, false) as Button
	await press(coffee)
	require(contains_text(main, "Seen · Learning"), "English recipe status on small screen")
	await capture("03-small-en")
	require(main.game.coins == before.coins and main.game.piece_quality == before.piece_quality, "Repeated free teaching does not reduce quality or gold")
	# Catalogue contract and persistence checks complement the real pointer flow.
	for base in main.StainCatalog.STAINS:
		for option in base.variants:
			var recipe: Dictionary = main.StainCatalog.variant(base.id, option.id)
			var steps: Array = main.CareHints.recipe(recipe)
			require(not steps.is_empty() and not str(steps[0].id).is_empty(), "No blank first step: " + base.id + ":" + option.id)
			require(not main.StainCatalog.garment(recipe.garment_type).is_empty(), "Catalogue fabric/garment: " + base.id + ":" + option.id)
			for entry in steps:
				if entry.kind == "product":
					require(main.GameState.PRODUCTS.has(entry.id) and main._recipe_step_name(recipe, entry).ends_with("1 dose"), "Catalogue dose matches gameplay: " + entry.id)
	var key := "coffee:dried"
	main.game._record_clean("coffee", "dried")
	require(main.game.recipe_success_count(key) == 1, "First success is one, no invented mastery")
	main.game._record_clean("coffee", "dried")
	main.game._record_clean("coffee", "dried")
	require(main._recipe_status(key) == "Cleaned" and main.game.recipe_delivery_count(key) == 0, "Cleaning attempts do not replace distinct deliveries")
	var disk := output + "/notebook.json"
	require(Save.save_to_disk(main.game, disk), "Notebook state saved")
	var fresh = main.GameState.new()
	require(Save.load_from_disk(fresh, disk) and fresh.recipe_success_count(key) == 3, "Variant cleaning history persists on disk")
	require(fresh.recipe_success_count("coffee:fresh") == 0, "Variant successes remain separate")
	require(fresh.coins == before.coins and fresh.chapter_summary().index == 0, "Mastery adds no gold or chapter completion")
	fresh.save_extensions["recipe_successes_v1"] = {key: "corrupt"}
	require(fresh.recipe_success_count(key) == 1, "Malformed mastery data never grants mastery")
	main._open_book_tab("stains")
	await wait_ui()
	await click("Open goal recipe")
	require(main.selected_book_stain == key, "Incomplete objective opens exact recipe")
	await click(main.tr("Siparişe dön"))
	require(main.active_view == "game", "Recipe returns to current order without replacing it")
	# Fixture: resume an in-progress waiting job, then use the real help controls.
	main.runtime_timer.stop()
	main.game.completed_orders = 3
	main.game.phase = main.GameState.PHASE_WASH
	main.game.side_task_stain_index = 0
	main.game.side_task_step = main.GameState.STAIN_PRODUCT_TWO
	main.game.selected_product = "liquid_soap"
	main.side_care_open = true
	main._queue_render()
	await wait_ui()
	var side_before: Dictionary = Save.to_dictionary(main.game)
	await click(main.tr("Tarifi ücretsiz aç"))
	await click(main.tr("Kitabı kapat"))
	require(main.game.side_task_step == side_before.side_task_step and main.game.selected_product == side_before.selected_product and main.game.stock == side_before.stock, "Side-job help preserves step, product and consumed stock")
	await capture("04-side-help")
	print("PASS: ", checks, " notebook UI/catalogue/persistence checks")
	quit(1 if failed else 0)
