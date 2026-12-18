extends "res://tools/test_chapter_delivery.gd"

const Contexts = preload("res://scripts/main_order_contexts.gd")
const Data = preload("res://scripts/main_order_context_data.gd")
const Help = preload("res://scripts/work_flow_ui.gd")
var checks := 0
var directory := "/tmp/ll-main-order-contexts-" + str(Time.get_ticks_usec())

func check(value: bool, message: String) -> void:
	checks += 1
	super.check(value, message)

func _init() -> void:
	DirAccess.make_dir_recursive_absolute(directory)
	var now := int(Time.get_unix_time_from_system()) + 300
	_legacy_single(now)
	_two_orders(now)
	print("Dual order fixture: ", directory.path_join("both-washing.json"))
	print("Main order contexts: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _legacy_single(now: int) -> void:
	var source := Game.new()
	source.completed_orders = 2
	source.dev_wash_seconds = 60
	_finish_care_and_start_wash(source, now)
	var old := Save.to_dictionary(source)
	old.version = 7
	old.erase("order_job_id")
	old.coins = 77
	old.stock.glycerin = 23
	old.equipment = ["stain_drawer"]
	old.processed_transactions = ["legacy-store-payment"]
	old.wash_queue.rental_ends_at = [now + 500, 0]
	old.completed_orders = 2
	var game := Game.new(false)
	check(Save.apply_dictionary(game, old, false), "The legacy profile migrates with the usual v9 rules")
	var id := game.order_job_id
	var another := Game.new(false)
	check(Save.apply_dictionary(another, old, false) and another.order_job_id == id, "The original single identity is deterministic")
	check(Contexts.order_ids(game) == [id] and game.wash_order_key() == 2, "A legacy profile starts in its original single-order mode")
	check(Save.to_dictionary(game).version == 9, "Single-order saves retain the existing disk version")
	check(game.coins == 77 and game.stock.glycerin == 23 and game.has_equipment("stain_drawer")
		and game.processed_transactions == ["legacy-store-payment"], "Wallet, stock, equipment and recorded rights survive")
	check(game.permanent_unlocks.garments.has("jeans") and game.wash_queue.rental_ends_at[0] == now + 500,
		"Legacy garment rights and an active machine rental survive")
	var original := Contexts.order_snapshot(game, id)
	var second := Contexts.add_standby(game, id, 609)
	check(not second.is_empty() and Contexts.order_snapshot(game, id) == original, "Adding a second basket preserves the migrated basket")
	check(Contexts.activate(game, id, second) and Contexts.activate(game, second, id), "The migrated order remains selectable")
	check(game.wash_queue.rental_ends_at == [now + 500, 0] and game.coins == 77 and game.stock.glycerin == 23,
		"Selection does not reset rental expiry, stock or currency")
	check(game.phase == Game.PHASE_WASH and game.wash_queue.jobs_for_order(game.wash_order_key())[0].finishes_at == now + 60,
		"The original running load keeps its owner and finish time")

func _two_orders(now: int) -> void:
	var game := Game.new()
	var first := game.order_job_id
	game.wash_queue.rent_machine(0, 630, now)
	game.dev_wash_seconds = 20
	check(game.perform_fabric_test("pinch"), "First order has a real fabric test in progress")
	var first_book := Contexts.order_snapshot(game, first)
	check(Contexts.add_standby(game, "stale-order-id", 999).is_empty(), "Stale source cannot create an order")
	var second := Contexts.add_standby(game, first, 999)
	check(not second.is_empty() and first != second and Contexts.order_ids(game) == [first, second],
		"Two independent order identities exist")
	check(Save.to_dictionary(game).version == 10, "Dual-order files advertise their version to older readers")
	check(Contexts.add_standby(game, first, 111).is_empty(), "There is no third slot")
	var exposed := Contexts.order_snapshot(game, second)
	exposed.order.piece_quality[0] = 1
	check(Contexts.order_snapshot(game, second).order.piece_quality[0] == 100, "Editing an exposed snapshot does not affect the job")
	check(not Contexts.activate(game, first, "unknown-order") and not Contexts.activate(game, second, first),
		"Unknown targets and stale activation requests are rejected")

	seed(9821)
	var rng_after := randi()
	seed(9821)
	check(Contexts.activate(game, first, second) and randi() == rng_after, "Switching does not consume the generator seed or replace a basket")
	check(game.phase == Game.PHASE_FEEL and game.fabric_tests.is_empty() and game.order_lives_lost == 0, "Second order starts with its own teaching and life-loss state")
	check(Contexts.activate(game, second, first) and Contexts.order_snapshot(game, first) == first_book,
		"Returning restores the first basket, quote and fabric test exactly")
	check(not game.identify_fabric("denim") and game.hearts == 4 and game.order_lives_lost == 1, "A wrong fabric charges one shared life with a local cap")
	var first_quality := game.order_percent()
	_finish_care_and_start_wash(game, now)
	var first_key := game.wash_order_key()
	var first_wash := Contexts.order_snapshot(game, first)
	var first_load := game.wash_queue.jobs_for_order(first_key)[0]
	Help.save_prepare(game, ["label"])
	check(Contexts.activate(game, first, second), "Second basket opens while the first washer is active")
	check(game.hearts == 4 and game.order_lives_lost == 0 and game.order_percent() == 100 and game.fabric_tests.is_empty(),
		"Shared lives and independent penalties, quality and tests remain distinct")
	check(game.save_extensions.get("care_ui_progress_v1", {}).is_empty(), "First order's preparation snapshot is hidden from the other order")
	check(not game.recovery_available(now + 1), "A washer for the other basket does not qualify this basket for a customer job")
	_finish_care_and_start_wash(game, now + 1)
	var second_key := game.wash_order_key()
	var second_load := game.wash_queue.jobs_for_order(second_key)[0]
	check(first_key != second_key and second_load.machine != first_load.machine and game.wash_queue.running_count(now + 1) == 2,
		"Existing machines hold the two loads separately with a single rental ledger")
	var wallet := game.coins
	var stock := game.stock.duplicate()
	var path := directory.path_join("both-washing.json")
	check(Save.save_to_disk(game, path), "Active and standby orders commit in one file")
	game = Game.new(false)
	check(Save.load_from_disk(game, path), "Fresh game loads the two-context file")
	check(Contexts.order_ids(game) == [second, first] and game.wash_order_key() == second_key
		and game.wash_queue.rental_ends_at[0] == now + 630 and game.wash_queue.running_count(now + 1) == 2,
		"Disk preserves both identities, load ownership and absolute lease expiry")
	check(game.coins == wallet and game.stock == stock and game.hearts == 4, "Disk restores a single shared profile")

	game.refresh_time(now + 50)
	check(game.phase == Game.PHASE_DRY and game.wash_queue.jobs_for_order(first_key).size() == 1
		and game.wash_queue.jobs_for_order(second_key).is_empty(), "Completing the active wash clears only its load")
	check(Contexts.activate(game, second, first) and game.phase == Game.PHASE_WASH,
		"Switch restores the saved phase without advancing the clock")
	check(game.order_percent() == first_quality and game.order_lives_lost == 1
		and game.order_reward_quote() == first_wash.extensions.reward_quote_v1
		and Help.restore_prepare(game, ["label"]) == ["label"], "First basket's quality, life loss, price and preparation return")
	game.refresh_time(now + 50)
	check(game.phase == Game.PHASE_DRY, "Normal clock processing resumes the ready load")
	_dry_to_fold(game)
	var previous_fold := _deliver_active(game)
	var first_payment := game.last_payment
	check(first_payment > 0 and game.coins == wallet + first_payment and game.delivered_order_ids == [first],
		"First delivery pays once into the shared wallet")
	check(game.chapter_summary().index == 1, "The first real basket opens the next chapter")
	var first_receipt: Dictionary = JSON.parse_string(JSON.stringify(game.order_economy_receipt()))

	check(Contexts.activate(game, first, second) and game.phase == Game.PHASE_DRY and game.last_payment == 0,
		"Second basket resumes independently with no inherited payment")
	_dry_to_fold(game)
	check(not game.fold_for_order(first, previous_fold[0], previous_fold[1], previous_fold[2]) and game.fold_step == 0,
		"Stale first-order final fold cannot act on the second basket")
	_deliver_active(game)
	var sum_paid := wallet + first_payment + game.last_payment
	check(game.coins == sum_paid and game.completed_orders == 2 and game.delivered_order_ids == [first, second],
		"Both baskets pay once and both IDs enter the shared receipt ledger")
	check(game.chapter_summary().index == 1 and game.chapter_summary().completed == 0,
		"A basket generated for the old chapter does not advance the new one")

	var chapter := game.chapter_summary()
	var credited: Array = game.chapters.to_dictionary().processed_jobs
	path = directory.path_join("both-delivered.json")
	check(Save.save_to_disk(game, path), "Save both paid orders together")
	var paid := Game.new(false)
	check(Save.load_from_disk(paid, path) and Contexts.activate(paid, second, first), "Reload and select a previously paid order")
	var restored_receipt: Dictionary = JSON.parse_string(JSON.stringify(paid.order_economy_receipt()))
	check(restored_receipt == first_receipt and paid.phase == Game.PHASE_DELIVERY
		and paid.last_payment == first_payment, "The selected receipt keeps its original payment")
	check(not paid.fold_for_order(first, previous_fold[0], previous_fold[1], previous_fold[2])
		and not paid.fold_current(previous_fold[2]), "Late fold callbacks cannot pay after reload")
	check(paid.coins == sum_paid and paid.chapter_summary() == chapter
		and paid.chapters.to_dictionary().processed_jobs == credited, "Replaying a paid context changes neither balance nor chapter")
	check(paid.reset(now + 100) and Contexts.order_ids(paid).size() == 2 and paid.order_job_id != first
		and Contexts.order_ids(paid).has(second), "A normal next order replaces only the selected completed slot")
	_reject_bad_saves(paid, path)

func _finish_care_and_start_wash(game: LaundryGameState, now: int) -> void:
	finish_care(game)
	for garment in game.active_garments():
		check(game.sort_current(garment.group), "Sort the real garment into its group")
	var group := game.active_wash_order()[0]
	check(game.select_wash_group(group, now) and game.run_wash_program(game.load_program(group), now), "Start the normal wash for the selected context")

func _dry_to_fold(game: LaundryGameState) -> void:
	for garment in game.active_garments():
		check(game.dry_current(garment.dry_method), "Dry the selected order's real garment")

func _deliver_active(game: LaundryGameState) -> Array:
	var last_action: Array = []
	for garment in game.active_garments():
		for direction in garment.fold:
			last_action = [game.fold_index, game.fold_step, direction]
			check(game.fold_for_order(game.order_job_id, game.fold_index, game.fold_step, direction), "Fold using the matching order ID and step")
	return last_action

func _reject_bad_saves(game: LaundryGameState, backup_path: String) -> void:
	var good := Save.to_dictionary(game)
	for variant in ["duplicate-id", "duplicate-washer", "third-order", "shared-wallet", "malformed-quality", "foreign-reward",
		"unpaid-receipt", "downgraded-file", "lost-context", "missing-wash"]:
		var bad := good.duplicate(true)
		var state: Dictionary = bad.extensions[Data.SAVE_KEY]
		match variant:
			"duplicate-id": state.standby.order.order_job_id = bad.order_job_id
			"duplicate-washer": state.standby.wash_key = state.active_wash_key
			"third-order": state.extra = state.standby.duplicate()
			"shared-wallet": state.standby.order.coins = 999
			"malformed-quality": state.standby.order.piece_quality = ["invalid"]
			"foreign-reward": state.standby.extensions.reward_quote_v1.job_id = bad.order_job_id
			"unpaid-receipt": bad.delivered_order_ids.erase(state.standby.order.order_job_id)
			"downgraded-file": bad.version = 9
			"lost-context": bad.extensions.erase(Data.SAVE_KEY)
			"missing-wash":
				bad.phase = Game.PHASE_WASH
				bad.wash_index = 1
		check(not Save.apply_dictionary(game, bad, false) and Save.to_dictionary(game) == good,
			"Reject malformed multi-order snapshot without partial mutation: " + variant)
	var future := good.duplicate(true)
	future.extensions[Data.SAVE_KEY].version = 99
	var raw := JSON.stringify(future)
	var file := FileAccess.open(backup_path, FileAccess.WRITE)
	file.store_string(JSON.stringify({"format": 1, "payload_json": raw, "sha256": raw.sha256_text()}))
	file.close()
	var protected := Game.new()
	check(not Save.load_from_disk(protected, backup_path) and protected.save_blocked,
		"Unknown future context version protects the entire file")
