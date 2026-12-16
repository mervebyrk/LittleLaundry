extends "res://tools/test_paid_care.gd"

func _init() -> void:
	var now := int(Time.get_unix_time_from_system())
	_test_retry(now)
	_test_damage_and_cancel(now)
	print("Paid care products: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _test_retry(now: int) -> void:
	var game = fixture("ink:silk", now)
	check(game.begin_paid_care(now), "Paid silk order starts during the running washer")
	var job: Dictionary = game.paid_care_job()
	var start := main_snapshot(game)
	check(Rules.product_outcome(game.current_stain(), "glycerin", "glycerin") == "correct", "Expected product is a correct dose")
	game.stock.liquid_soap = 1
	check(game.paid_care_product_stock(job, "glycerin", "liquid_soap") == 0, "The last needed soap dose is reserved for this paid recipe")
	check(not game.advance_paid_care(job.id, 0, now, "liquid_soap", 0) and game.stock.liquid_soap == 1, "A reserved dose cannot be tried as a wrong product")
	game.stock.salt = 0
	check(not game.advance_paid_care(job.id, 0, now, "salt", 0) and game.stock.salt == 0, "An unavailable dose cannot be tried")
	check(not game.advance_paid_care(job.id, 0, now, "not_a_product", 0), "Unknown product does not change the job")
	game.phase = Game.PHASE_FORMULA
	game.stock.glycerin = 1
	check(game.paid_care_product_stock(job, "glycerin", "glycerin") == 0, "The active main recipe has first claim on its reserved glycerin")
	check(not game.advance_paid_care(job.id, 0, now, "talc", 0) and game.stock.talc == 4, "Paid product use cannot bypass the main phase")
	game.phase = Game.PHASE_WASH
	game.stock.glycerin = 4

	check(game.advance_paid_care(job.id, 0, now, "talc", 0), "Harmless wrong product can be applied")
	var retry: Dictionary = game.paid_care_job()
	check(retry.status == "accepted" and retry.cursor == 0 and retry.consumed == {"talc": 1} and game.stock.talc == 3, "Wrong product uses one spare dose and keeps the cursor")
	check(Rules.quality(retry) == 95 and Rules.adjusted_fee(retry) < job.gross and game.coins == 0, "One wrong product lowers only paid quality and possible fee")
	check(not game.advance_paid_care(job.id, 0, now, "talc", 0) and game.stock.talc == 3, "Repeated callback with the same attempt cannot spend again")

	var saved: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))
	var resumed = Game.new()
	check(Save.apply_dictionary(resumed, saved), "A real save round-trip restores the wrong attempt")
	check(resumed.paid_care_job() == retry and resumed.stock.talc == 3, "Disk data retains identity, dose, quality and cursor")
	check(not resumed.advance_paid_care(job.id, 0, now, "talc", 0), "Old attempt still cannot run after loading")
	check(resumed.advance_paid_care(job.id, 0, now, "glycerin", 1), "The correct retry advances the exact saved job")
	check(resumed.paid_care_job().cursor == 1 and resumed.stock.glycerin == 3, "Correct retry consumes its one dose")
	complete(resumed, now)
	var completed: Dictionary = resumed.paid_care_job()
	check(resumed.coins == Rules.adjusted_fee(completed) and resumed.coins < job.gross, "Adjusted fee is paid once")
	check(resumed.paid_care_count(job.order_id) == 1 and not resumed.advance_paid_care(job.id, 3, now), "Final callback cannot add a second fee or completion")
	check(resumed.order_job_id == start.id and resumed.hearts == start.hearts and resumed.order_quality == start.quality and resumed.chapter_summary() == start.chapter, "Paid care keeps main order, lives, quality and chapter")

func _test_damage_and_cancel(now: int) -> void:
	var game = fixture("ink:silk", now)
	check(game.begin_paid_care(now), "Start separate damage fixture")
	var job: Dictionary = game.paid_care_job()
	var before := main_snapshot(game)
	check(game.advance_paid_care(job.id, 0, now, "alcohol", 0), "Fabric-damaging product records an attempt")
	var damaged: Dictionary = game.paid_care_job()
	check(damaged.status == "cancelled" and Rules.damaged_product(damaged) == "alcohol" and Rules.quality(damaged) == 0, "Damage ends that job with a persistent reason")
	check(game.stock.alcohol == 3 and game.coins == 0 and game.paid_care_count(job.order_id) == 0, "Damage consumes a dose and does not pay or earn completion")
	check(game.hearts == before.hearts and game.order_quality == before.quality and game.chapter_summary() == before.chapter, "Damage never penalizes the main order")
	check(not game.advance_paid_care(job.id, 0, now, "alcohol", 0) and game.stock.alcohol == 3, "A damaged job cannot consume twice")
	var state: Dictionary = game.save_extensions.paid_care_v1.duplicate(true)
	state.job.status = "accepted"
	check(Rules.decode(state).is_empty(), "Incompatible active damage record is rejected")
	state = game.save_extensions.paid_care_v1.duplicate(true)
	state.job.rejections[0].cursor = 1
	check(Rules.decode(state).is_empty(), "Invalid rejection cursor is rejected")

	game = fixture("ink:silk", now)
	check(game.begin_paid_care(now), "Start independent voluntary cancellation fixture")
	job = game.paid_care_job()
	state = game.save_extensions.paid_care_v1.duplicate(true)
	state.job.erase("rejections")
	check(Rules.decode(state).job.rejections.is_empty(), "Existing paid jobs load without rejection history")
	check(game.advance_paid_care(job.id, 0, now, "talc", 0) and game.cancel_paid_care(job.id), "A retry can be cancelled explicitly")
	check(game.stock.talc == 3 and game.coins == 0 and game.paid_care_count(job.order_id) == 0, "Voluntary cancellation keeps the spent dose and pays nothing")
