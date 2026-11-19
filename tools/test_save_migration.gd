extends SceneTree
const Game = preload("res://scripts/game_state.gd")
const Save = preload("res://scripts/save_data.gd")
const Dev = preload("res://scripts/dev_tools.gd")
var failures := 0
var checks := 0
var directory := "/tmp/littlelaundry-save-tests-" + str(Time.get_ticks_usec())

func expect(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)

func write_text(path: String, value: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(value)

func check_resume(game, message: String) -> void:
	var target = Game.new()
	var snapshot := Save.to_dictionary(game)
	expect(Save.apply_dictionary(target, JSON.parse_string(JSON.stringify(snapshot))), message + ": accepted")
	for field in ["coins", "phase", "order_job_id", "stain_step", "stain_action_count", "garment_index", "wash_index", "dry_index", "fold_index", "fold_step", "order_objective_id"]:
		expect(target.get(field) == game.get(field), message + ": " + field)
	expect(target.stock == game.stock, message + ": stock")
	expect(target.order_stains == game.order_stains, message + ": basket")

func _init() -> void:
	DirAccess.make_dir_recursive_absolute(directory)
	var path := directory + "/progress.json"
	var game = Game.new()
	expect(Save.save_to_disk(game, path), "Fresh atomic save")
	game.coins = 100
	expect(Save.save_to_disk(game, path), "Second atomic save")
	var loaded = Game.new()
	expect(Save.load_from_disk(loaded, path) and loaded.coins == 100, "Primary load")
	var envelope: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	envelope.payload_json = str(envelope.payload_json).replace('"coins":100', '"coins":900')
	write_text(path, JSON.stringify(envelope))
	expect(Save.load_from_disk(loaded, path) and loaded.coins == 12, "Valid JSON with a broken checksum recovers backup")
	write_text(path, "{truncated")
	expect(Save.load_from_disk(loaded, path) and loaded.coins == 12, "Corrupt primary recovers last good backup")
	var backup := FileAccess.get_file_as_string(path + ".bak")
	loaded.coins = 77
	expect(Save.save_to_disk(loaded, path), "Save after backup recovery")
	expect(FileAccess.get_file_as_string(path + ".bak") == backup, "Bad primary never replaces good backup")
	write_text(path + ".tmp", JSON.stringify(Save.to_dictionary(game)))
	expect(Save.load_from_disk(loaded, path) and loaded.coins == 77, "Interrupted orphan temp is not committed")
	var future := Save.to_dictionary(game)
	future.version = 999
	write_text(path, JSON.stringify(future))
	var original := FileAccess.get_file_as_string(path)
	var untouched = Game.new()
	expect(not Save.load_from_disk(untouched, path) and untouched.coins == 12, "Future version does not partially apply or roll back to backup")
	expect(not Save.save_to_disk(untouched, path) and FileAccess.get_file_as_string(path) == original, "Future version cannot be overwritten by autosave")
	Dev.reset_progress(untouched)
	expect(Save.save_to_disk(untouched, path) and not untouched.save_blocked, "Explicit developer full reset can replace unsupported save")
	var reset_backup = Game.new()
	expect(Save.load_from_disk(reset_backup, path + ".bak") and reset_backup.coins == 12 and reset_backup.permanent_unlocks.products.is_empty(), "Full reset backup cannot resurrect old rights")
	var valid := Save.to_dictionary(Game.new())
	for patch in [{"coins": []}, {"stock": []}, {"stock": {}}, {"chapters": {}}, {"wash_queue": {}}, {"permanent_unlocks": {"products": false}}, {"order_garments": ["removed_garment"]}, {"wash_queue": {"jobs": [5]}}, {"chapters": {"version": 999}}, {"order_care": {"cleaned": {}, "programs": {}, "drying": {}}}]:
		var malformed: Dictionary = valid.duplicate(true)
		malformed.merge(patch, true)
		var safe = Game.new()
		var old_job: String = safe.order_job_id
		expect(not Save.apply_dictionary(safe, malformed) and safe.order_job_id == old_job and safe.coins == 12, "Malformed schema rejected before mutation")
	var missing: Dictionary = valid.duplicate(true)
	missing.erase("processed_transactions")
	expect(not Save.apply_dictionary(Game.new(), missing), "Missing transaction history cannot silently erase replay protection")
	write_text(path, "invalid")
	write_text(path + ".bak", "invalid")
	var invalid = Game.new()
	expect(not Save.load_from_disk(invalid, path) and invalid.save_blocked, "Two bad snapshots block destructive defaults")
	expect(not Save.save_to_disk(invalid, path), "Bad original files remain preserved")
	var blocked_path := directory + "/blocked-backup.json"
	expect(Save.save_to_disk(game, blocked_path), "Prepare last good snapshot for write failure")
	var preserved := FileAccess.get_file_as_string(blocked_path)
	DirAccess.make_dir_recursive_absolute(blocked_path + ".bak.tmp")
	expect(not Save.save_to_disk(game, blocked_path) and FileAccess.get_file_as_string(blocked_path) == preserved, "Backup-write failure cannot destroy primary")
	var no_directory := directory + "/missing/save.json"
	expect(not Save.save_to_disk(game, no_directory) and not game.save_warning.is_empty(), "Failed write is reported")
	for count in [0, 1, 2, 3, 8, 15]:
		var legacy := Save.to_dictionary(Game.new())
		legacy.version = 7
		legacy.completed_orders = count
		legacy.coins = 777
		legacy.stock.glycerin = 50
		legacy.equipment = ["stain_drawer"]
		legacy.processed_transactions = ["verified-original"]
		legacy.wash_queue.rental_ends_at = [int(Time.get_unix_time_from_system()) + 5000, 0]
		legacy["old_gold_level_draft"] = {"paid_gold": 90}
		for key in ["order_job_id", "order_care", "order_chapter_id", "chapters", "permanent_unlocks", "delivered_order_ids", "migration_info", "side_task_recipe_id", "extensions"]:
			legacy.erase(key)
		var old_player = Game.new()
		expect(Save.apply_dictionary(old_player, legacy), "v7 stage " + str(count))
		expect(old_player.coins == 777 and old_player.stock.glycerin == 50 and old_player.has_equipment("stain_drawer"), "Legacy paid gold/stock/equipment preserved")
		expect(old_player.processed_transactions == ["verified-original"] and old_player.wash_queue.rental_ends_at[0] == legacy.wash_queue.rental_ends_at[0], "Legacy transactions and rental expiry preserved")
		expect(old_player.chapter_summary().index == 0 and old_player.chapter_summary().completed == 0, "No special delivery success is invented")
		expect(old_player.migration_info.legacy_access and old_player.save_extensions.has("old_gold_level_draft"), "Legacy exception and unknown draft fields are retained without refunds")
		if count >= 3:
			expect(old_player.chapters.available("products").size() == 10 and old_player.chapters.available("garments").size() == 5, "Old access is not relocked")
		var again = Game.new()
		expect(Save.apply_dictionary(again, legacy) and again.order_job_id == old_player.order_job_id, "Migration has deterministic active identity")
		expect(Save.apply_dictionary(again, Save.to_dictionary(old_player)) and again.permanent_unlocks == old_player.permanent_unlocks and again.coins == 777, "Repeated migration does not grant money or duplicate rights")
	var completed_legacy := Save.to_dictionary(Game.new())
	completed_legacy.version = 7
	completed_legacy.phase = Game.PHASE_DELIVERY
	completed_legacy.completed_orders = 1
	completed_legacy.coins = 42
	completed_legacy.erase("chapters")
	completed_legacy.erase("order_job_id")
	var verified_player = Game.new()
	expect(Save.apply_dictionary(verified_player, completed_legacy) and verified_player.chapter_summary().index == 1 and verified_player.coins == 42, "Persisted legacy delivery proves matching content without another payment")
	expect(Save.apply_dictionary(verified_player, completed_legacy) and verified_player.chapter_summary().index == 1 and verified_player.coins == 42, "Verified legacy delivery migration is idempotent")
	var veteran = Game.new()
	var veteran_data := Save.to_dictionary(veteran)
	veteran_data.version = 7
	veteran_data.completed_orders = 15
	veteran_data.order_chapter_id = ""
	expect(Save.apply_dictionary(veteran, veteran_data) and veteran.legacy_free_play, "Legacy goals are optional by default")
	veteran.reset()
	expect(veteran.order_objective_id.is_empty(), "Legacy free play does not force replay of chapter 1")
	expect(veteran.set_legacy_free_play(false), "Legacy player can opt into goals")
	veteran.reset()
	expect(veteran.order_objective_id == "coffee_delivery", "Opted-in legacy player gets guaranteed chapter goal")
	var new_player = Game.new()
	expect(not new_player.set_legacy_free_play(true), "New player cannot bypass chapter progression via legacy mode")
	var modern := Save.to_dictionary(Game.new())
	modern.version = 8
	modern.order_chapter_id = "first_customer"
	var modern_player = Game.new()
	expect(Save.apply_dictionary(modern_player, modern) and not modern_player.migration_info.legacy_access and modern_player.chapters.available("garments") == ["white_shirt"], "v8 chapter-aware newcomer is not grandfathered")
	var side = Game.new()
	side.side_task_stain_index = 1
	var side_data := Save.to_dictionary(side)
	side_data.side_task_stain_index = 999
	var side_resume = Game.new()
	expect(Save.apply_dictionary(side_resume, side_data) and side_resume.current_side_stain().id == side.current_side_stain().id, "Stable side recipe ID overrides stale catalog index")
	var retired := Save.to_dictionary(Game.new())
	retired.stock["retired_product"] = 5
	retired.equipment.append("retired_equipment")
	retired.chapters.matched_jobs["retired_objective"] = ["history-000"]
	retired.chapters.processed_jobs.append("history-000")
	var retired_player = Game.new()
	expect(Save.apply_dictionary(retired_player, retired) and retired_player.save_extensions.retired_stock.retired_product == 5 and retired_player.save_extensions.retired_equipment.has("retired_equipment") and retired_player.save_extensions.retired_objectives.has("retired_objective"), "Removed inactive content is archived without inventing current access")
	var live_side = Game.new()
	live_side.completed_orders = 2
	live_side.phase = Game.PHASE_WASH
	var side_now := int(Time.get_unix_time_from_system())
	live_side.wash_queue.start_job(2, "white", "normal", side_now, 300)
	expect(live_side.start_side_care(side_now), "Live side job starts with a running machine")
	live_side.apply_side_product(live_side.current_side_stain().product_one, side_now)
	var old_queue := Save.to_dictionary(live_side)
	old_queue.version = 7
	old_queue.wash_queue.jobs[0].erase("machine")
	var old_queue_resume = Game.new()
	expect(Save.apply_dictionary(old_queue_resume, old_queue) and int(old_queue_resume.wash_queue.jobs[0].machine) == 0, "Pre-slot queue records retain their implicit original machine")
	var side_path := directory + "/side.json"
	expect(Save.save_to_disk(live_side, side_path), "Partial side job checkpoint")
	var side_continued = Game.new()
	expect(Save.load_from_disk(side_continued, side_path) and side_continued.side_task_step == live_side.side_task_step and side_continued.stock == live_side.stock and side_continued.current_side_stain().id == live_side.current_side_stain().id, "Side job progress and consumed doses survive resume")
	var dual = Game.new()
	dual.chapters.record_delivery({"job_id": "dual-coffee", "kind": "main", "status": "delivered", "pieces": [{"recipe": "coffee:dried", "garment": "white_shirt"}]})
	var oil := {"job_id": "dual-oil-001", "kind": "main", "status": "delivered", "pieces": [{"recipe": "oil:cotton", "garment": "tshirt", "group": "colored"}]}
	dual.chapters.record_delivery(oil)
	expect(Save.save_to_disk(dual, directory + "/dual.json"), "Two goals in one delivery persisted")
	var dual_resume = Game.new()
	expect(Save.load_from_disk(dual_resume, directory + "/dual.json") and dual_resume.chapter_summary().completed == 2 and not dual_resume.chapters.record_delivery(oil), "Two-goal delivery remains idempotent after disk load")
	var many = Game.new()
	for index in range(10000):
		many.delivered_order_ids.append("history-" + str(index))
	expect(Save.save_to_disk(many, directory + "/history.json"), "Long transaction history can be saved")
	var many_resume = Game.new()
	expect(Save.load_from_disk(many_resume, directory + "/history.json") and many_resume.delivered_order_ids.size() == 10000, "Idempotency IDs are not pruned")
	var active = Game.new()
	check_resume(active, "Feel")
	active.perform_fabric_test("pinch")
	active.identify_fabric("cotton")
	check_resume(active, "Formula start")
	while active.phase == Game.PHASE_FORMULA:
		var stain: Dictionary = active.current_stain()
		match active.stain_step:
			Game.STAIN_PRODUCT_ONE:
				active.toggle_product(stain.product_one)
				active.apply_formula()
			Game.STAIN_ACTION_ONE: active.perform_stain_action(stain.action_one)
			Game.STAIN_PRODUCT_TWO:
				active.toggle_product(stain.product_two)
				active.apply_formula()
			Game.STAIN_ACTION_TWO: active.perform_stain_action(stain.action_two)
			Game.STAIN_COMPLETE: active.continue_from_formula()
		check_resume(active, "Formula micro step")
	check_resume(active, "Prepare")
	active.flip_garment()
	check_resume(active, "Sort")
	active.sort_current("white")
	var now := int(Time.get_unix_time_from_system())
	active.select_wash_group("white", now)
	active.run_wash_program("normal", now)
	check_resume(active, "Running wash")
	active.refresh_time(now + 1000)
	check_resume(active, "Dry")
	active.dry_current("sun")
	active.fold_current("left")
	check_resume(active, "Fold 1")
	active.fold_current("right")
	check_resume(active, "Before final fold")
	var delivery_path := directory + "/delivery.json"
	expect(Save.save_to_disk(active, delivery_path), "Save just before delivery")
	active.fold_current("up")
	expect(Save.save_to_disk(active, delivery_path), "Save atomic delivery/gold/objective bundle")
	var delivered = Game.new()
	expect(Save.load_from_disk(delivered, delivery_path) and delivered.coins == 42 and delivered.chapter_summary().index == 1, "Load immediately after delivery has both gold and objective")
	expect(Save.load_from_disk(delivered, delivery_path) and delivered.coins == 42, "Repeated load does not pay twice")
	delivered.phase = Game.PHASE_FOLD
	delivered.fold_index = 0
	delivered.fold_step = 2
	expect(not delivered.fold_current("up") and delivered.coins == 42 and delivered.completed_orders == 1, "Replay of paid job is rejected independently of phase")
	var before = Game.new()
	expect(Save.load_from_disk(before, delivery_path + ".bak") and before.coins == 12 and before.fold_step == 2, "Pre-commit snapshot remains coherent")
	before.fold_current("up")
	expect(before.coins == 42 and before.chapter_summary().index == 1, "Interrupted pre-commit work completes once after resume")
	print("PASS: ", checks, " save migration, atomic recovery, replay and micro-step checks; files=", directory) if failures == 0 else print("FAIL: ", failures)
	quit(1 if failures else 0)
