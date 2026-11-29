extends RefCounted
# Research-only fixture. Never grant earned chapter progress or write player data.
const Harness = preload("res://tools/release_review_harness.gd")
const Save = preload("res://scripts/save_data.gd")

static func create(host: Window, save_path: String, language: String = "tr", reduced: bool = false, arm: String = "A") -> Control:
	seed(20261129)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.set_script(Harness)
	main.test_save_path = save_path
	main.preview_mode = true
	main.preview_language = language
	main.dev_tools_enabled = false
	host.add_child(main)
	main.settings.reduced_motion = reduced
	main.notifications.enabled = false
	main.monetization.store_available = false
	main.monetization.rewarded_ads_available = false
	if arm == "M":
		# Normal first-order state; no phase skip, extra stock, gold or learned recipe.
		return main
	main.game.completed_orders = 2
	main.game.cleaned_variants.assign(["coffee:dried"])
	main.game.coins = 100
	for product_id in main.game.stock:
		main.game.stock[product_id] = 4
	main.game.phase = "wash"
	main.game.wash_index = main.game.active_wash_order().size()
	main.game.selected_wash_group = ""
	main.game.wash_queue.jobs.clear()
	var now := int(Time.get_unix_time_from_system())
	for group in main.game.active_wash_order():
		main.game.wash_queue.start_job(main.game.completed_orders, group, main.game.load_program(group), now, 600)
	main.active_view = "game"
	main._queue_render()
	main.game.save_requested.emit()
	return main
