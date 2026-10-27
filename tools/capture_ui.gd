extends SceneTree

var capture_product := "glycerin"
var capture_3d := false

# Captures the current main screen for quick visual regression review.
# Usage: Godot --path . --script tools/capture_ui.gd -- --output=/tmp/little-laundry.png --size=390x844 --lang=en

func _initialize() -> void:
	_capture.call_deferred()

func _capture() -> void:
	var output_path := "/tmp/little-laundry-home.png"
	var capture_size := Vector2i(390, 844)
	var preview := "home"
	var language := "tr"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output_path = argument.trim_prefix("--output=")
		elif argument == "--3d":
			capture_3d = true
		elif argument.begins_with("--product="):
			capture_product = argument.trim_prefix("--product=")
		elif argument.begins_with("--lang="):
			language = argument.trim_prefix("--lang=")
		elif argument.begins_with("--screen="):
			preview = argument.trim_prefix("--screen=")
		elif argument.begins_with("--size="):
			var dimensions := argument.trim_prefix("--size=").split("x")
			if dimensions.size() == 2:
				capture_size = Vector2i(maxi(320, int(dimensions[0])), maxi(320, int(dimensions[1])))
	# Render at the requested logical size even when the host desktop is shorter.
	for screen in preview.split(","):
		var destination := output_path
		if preview.contains(","):
			destination = output_path.get_basename() + "-" + screen + ".png"
		if not await _capture_screen(screen, capture_size, destination, language):
			quit(1)
			return
	quit(0)

func _capture_screen(preview: String, capture_size: Vector2i, output_path: String, language: String) -> bool:
	var viewport := SubViewport.new()
	viewport.size = capture_size
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.preview_language = language
	# Design captures stay clean; the DEV button appears only when capturing the dev area.
	main.dev_tools_enabled = preview == "dev"
	# The recipe film opens by itself on new stains; only its own captures show it.
	main.auto_demo = preview.begins_with("demo")
	viewport.add_child(main)
	main.runtime_timer.stop()
	# Rule cards appear once per player; only the "rule-" captures show them.
	if not preview.begins_with("rule-"):
		main.game.announced_rules = {"product": -1, "drying": -1}
	if preview != "home":
		main.active_view = "game"
		if not preview.begins_with("home-") and preview not in ["feel", "feel2"]:
			main.game.perform_fabric_test("pinch")
			main.game.identify_fabric(main.game.current_stain().fabric)
		if preview in ["station-care", "station-wash", "station-dry", "station-fold"]:
			main.game.completed_orders = 3
			main.game.set_order(["white_shirt", "silk_blouse", "tshirt", "jeans", "wool_sweater"], [{"id": "coffee", "variant": "dried", "piece": 0}])
			main.game.equipment.assign(["magnifier_lamp", "stain_drawer", "cat_cushion"])
			for slot in range(main.game.EconomyRules.RENTED_MACHINES):
				main.game.wash_queue.rent_machine(slot, main.game.EconomyRules.MACHINE_RENTAL_SECONDS * (slot + 1), int(Time.get_unix_time_from_system()))
			main.game.drying_slots = 6
			main.game.folding_slots = 4
			match preview:
				"station-care": main.game.phase = "feel"
				"station-dry":
					main.game.phase = "dry"
					main.game.dry_index = 2
				"station-fold":
					main.game.phase = "fold"
					main.game.fold_index = 2
				"station-wash":
					main.game.phase = "wash"
					for group in ["white", "colored"]:
						main.game.select_wash_group(group)
						main.game.run_wash_program(main.game.load_program(group))
		elif preview in ["home-unlocked", "home-equipped", "home-resume", "home-washing"]:
			main.active_view = "home"
			if preview == "home-unlocked":
				main.game.completed_orders = 3
				main.game.discovered_stains.append("coffee")
			elif preview == "home-equipped":
				main.game.completed_orders = 3
				main.game.coins = 2070
				main.game.discovered_stains.append("coffee")
				main.game.equipment.append("cat_cushion")
				main.game.phase = "formula"
			elif preview == "home-resume":
				main.game.phase = "fold"
				main.game.fold_step = 1
			elif preview == "home-washing":
				main.game.phase = "wash"
				main.game.select_wash_group("white")
				main.game.run_wash_program("normal")
		elif preview.begins_with("demo") or preview in ["newstain", "newstain-move", "book-new"]:
			# Keşif: a fabric the player knows, with a stain never cleaned before.
			main.game.completed_orders = 3
			main.game.known_fabrics.assign(["cotton", "silk", "wool", "denim"])
			main.game.reset()
			# "demo=coffee:dried@8" films a chosen stain variant.
			if preview.contains("="):
				var chosen := preview.get_slice("@", 0).get_slice("=", 1)
				var stain: Dictionary = main.StainCatalog.variant(chosen.get_slice(":", 0), chosen.get_slice(":", 1))
				main.game.set_order([stain.garment_type], [{"id": stain.id, "variant": stain.variant, "piece": 0}])
			if preview == "newstain-move":
				main.game.toggle_product(main.game.current_stain().product_one)
				main.game.apply_formula()
		elif preview in ["rule-product", "rule-dry"]:
			main.game.phase = "formula" if preview == "rule-product" else "dry"
		elif preview == "motion-rub":
			main.game.completed_orders = 3
			main.game.stain_step = main.GameState.STAIN_ACTION_TWO
			main.game.stain_progress = 70
			main.game.discovered_stains.append("oil")
		elif preview in ["motion-fold", "fold-second", "fold-third"]:
			main.game.phase = "fold"
			main.game.fold_step = {"motion-fold": 0, "fold-second": 1, "fold-third": 2}[preview]
		elif preview == "motion-sort":
			main.game.phase = "sort"
		elif preview == "action":
			main.game.toggle_product("glycerin")
			main.game.apply_formula()
		elif preview == "empty":
			main.game.stock.glycerin = 0
		elif preview in ["products", "product-picker", "care-result"]:
			main.game.completed_orders = 3
			if preview == "care-result":
				while main.game.stain_step < main.GameState.STAIN_COMPLETE:
					var current: Dictionary = main.game.current_stain()
					if main.game.stain_step in [main.GameState.STAIN_PRODUCT_ONE, main.GameState.STAIN_PRODUCT_TWO]:
						main.game.toggle_product(current.product_one if main.game.stain_step == main.GameState.STAIN_PRODUCT_ONE else current.product_two)
						main.game.apply_formula()
					else:
						main.game.perform_stain_action(current.action_one if main.game.stain_step == main.GameState.STAIN_ACTION_ONE else current.action_two)
		elif preview == "dry-wool":
			main.game.completed_orders = 3
			main.game.set_order(["wool_sweater"], [])
			main.game.phase = "dry"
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
		elif preview in ["rent-offer", "room-rented"]:
			main.game.completed_orders = 3
			main.game.coins = 120
			main.game.set_order(["white_shirt", "silk_blouse", "tshirt", "jeans", "wool_sweater"], [{"id": "coffee", "variant": "dried", "piece": 0}])
			if preview == "rent-offer":
				main.game.phase = "wash"
				main.game.select_wash_group("white")
				main.game.run_wash_program("normal")
			else:
				main.active_view = "room"
				main.game.wash_queue.rent_machine(0, main.game.EconomyRules.MACHINE_RENTAL_SECONDS, int(Time.get_unix_time_from_system()))
		elif preview in ["closet", "room", "atlas", "store", "settings", "dev", "product-detail", "stain-detail"]:
			main.game.completed_orders = 3
			main.game.discovered_stains.append("coffee")
			main.game.stock.glycerin = 1
			main.active_view = preview
			if preview == "product-detail":
				main.active_view = "closet"
				main.selected_closet_product = capture_product if main.GameState.PRODUCTS.has(capture_product) else "glycerin"
				main.product_preview_3d = capture_3d
			elif preview == "stain-detail":
				main.active_view = "atlas"
				main.selected_book_stain = "coffee"
		elif preview in ["feel", "feel2", "feel3"]:
			main.game.phase = "feel"
			if preview != "feel":
				main._render()
				main._on_fabric_tested("pinch")
			if preview == "feel2":
				main.feel_test = "water"
			elif preview == "feel3":
				main._on_fabric_tested("water")
		elif preview in ["cards", "traps", "equipment", "care-detail"]:
			main.game.completed_orders = 3
			main.game.discovered_stains.append("coffee")
			main.game.care_cards.assign(["white_shirt", "jeans"])
			main.game.coins = 300
			main.game.equipment.assign(["cat_cushion"])
			main.active_view = "room" if preview == "equipment" else "atlas"
			main.book_tab = preview
			if preview == "equipment":
				main.room_tab = "equipment"
			elif preview == "care-detail":
				main.book_tab = "cards"
				main.selected_care_card = "white_shirt"
		elif preview in ["expert", "book", "receipt", "program2", "dry2", "queue"]:
			# A later, unguided order: no highlighted answers, several stains.
			main.game.completed_orders = 15
			main.game.discovered_stains.append("coffee")
			main.game.set_order(["silk_blouse", "white_shirt", "tshirt", "jeans", "wool_sweater", "white_shirt"], [{"id": "ink", "variant": "silk", "piece": 0}, {"id": "wine", "variant": "set", "piece": 1}])
			if preview == "book":
				main._render()
				main._open_book_page()
			elif preview == "receipt":
				main.game.piece_quality.assign([100, 72, 100, 90, 100, 100])
				main.game.phase = "delivery"
				main.game.last_payment = main.game.calculate_payment()
			elif preview == "program2":
				main.game.phase = "wash"
				main.game.select_wash_group("white")
			elif preview == "dry2":
				main.game.phase = "dry"
			elif preview == "queue":
				main.game.phase = "wash"
				main.game.wash_queue.rent_machine(0, main.game.EconomyRules.MACHINE_RENTAL_SECONDS, int(Time.get_unix_time_from_system()))
				for group in ["white", "colored"]:
					main.game.select_wash_group(group)
					main.game.run_wash_program(main.game.load_program(group))
		elif preview in ["restock", "exhausted", "ad", "purchase"]:
			main.game.stock.glycerin = 0
			main.game.coins = 0
			if preview == "exhausted":
				main.game.product_ad_day = main.EconomyRules.local_day(int(Time.get_unix_time_from_system()))
				main.game.product_ads_used = main.EconomyRules.PRODUCT_AD_DAILY_LIMIT
			elif preview == "ad":
				main._on_rewarded_ad_requested("product_refill:glycerin")
			elif preview == "purchase":
				main.game.completed_orders = 3
				main.active_view = "store"
				main._on_purchase_requested("shelf_glycerin")
	main._render()
	for _frame in range(24):
		await process_frame
	if preview == "product-picker":
		main._open_product_sheet()
		main._select_sheet_product(main.game.current_stain().product_one)
		for frame in range(20): await process_frame
	if preview.begins_with("demo"):
		# "demo@1.4" samples the film 1.4 seconds in.
		var moment := float(preview.get_slice("@", 1)) if preview.contains("@") else 1.2
		main.demo_view.seek(moment)
		for _frame in range(4):
			await process_frame
	elif preview == "life-lost":
		# The heart counter mid-shake with the "-1" dropping below it.
		main.game._lose_life(int(Time.get_unix_time_from_system()))
		for _frame in range(9):
			await process_frame
	elif preview == "book-new":
		main._open_book_page()
		for _frame in range(8):
			await process_frame
	if preview.begins_with("motion-"):
		match preview:
			"motion-rub": main._animate_care("rub")
			"motion-fold": main._animate_fold("left")
			"motion-sort": main._animate_sort("white", main.task_actions.get_child(-1).get_child(0))
		# Sample the actual renderer at a reproducible mid-animation pose.
		main.care_motion._tween.pause()
		main.care_motion._advance(0.65)
		for _frame in range(4):
			await process_frame
	print("UI bounds: viewport=", viewport.size, " shell=", main.root_layout.get_global_rect(), " dock=", main.task_dock.get_global_rect())
	var home_room: Control = main.content.get_node_or_null("HomeRoom")
	if home_room != null:
		print("Home bounds: room=", home_room.get_global_rect(), " scroll=", main.content.get_parent().get_global_rect())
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
