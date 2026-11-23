extends "res://tools/test_paid_care.gd"
func reload_game(game):
	var restored = Game.new()
	check(Save.apply_dictionary(restored,JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))),"Real save decoder accepts recovery state")
	check(restored.supply_sort_job() == game.supply_sort_job(),"Shelf identity, origin and cursor survive JSON")
	check(restored.paid_care_job() == game.paid_care_job(),"Paid identity, fee and consumed steps survive JSON")
	return restored
func sort_round(game) -> void:
	var task: Dictionary = game.supply_sort_job()
	var balance: int = game.coins
	for step in range(int(task.step),3):
		var target: String = game.supply_sort_item()
		check(game.shelve_supply_item(task.id,step,target),"Real shelf piece advances")
		check(not game.shelve_supply_item(task.id,step,target),"Late duplicate cannot repay")
	check(game.coins == balance+5,"Three actual pieces earn five once")
func _init() -> void:
	var now := int(Time.get_unix_time_from_system())
	for key in ["coffee:fresh","coffee:dried","wine:set"]:
		var game = fixture(key,now)
		game.permanent_unlocks = {"products":Game.PRODUCTS.keys(),"recipes":[key],"garments":game.StainCatalog.garment_ids()}
		for id in game.stock: game.stock[id] = 0
		check(not game.begin_paid_care(now) and game.paid_care_job().status == "offered","Missing supply retains waiting customer")
		var paid: Dictionary = game.paid_care_job()
		var before := main_snapshot(game)
		check(game.supply_sort_available(now),"Missing paid supplies unlock bounded shelf recovery during wash")
		if not game.has_method("paid_care_recovery_quote"): continue
		var cash: int = game.paid_care_recovery_quote().gold
		check(cash == game.paid_care_materials().gold and cash > 0,"Budget uses actual full shop packages")
		var rounds := 0
		while game.supply_sort_available(now) and rounds < 30:
			check(game.start_supply_sort(now),"Start one real recovery job")
			var job: Dictionary = game.supply_sort_job()
			check(job.get("recovery_for_paid") == paid.id,"Recovery persists paid origin")
			check(not game.start_supply_sort(now),"Active recovery cannot be replaced")
			check(not game.shelve_supply_item(job.id,0,"invalid"),"Wrong shelf spends nothing")
			sort_round(game)
			game = reload_game(game)
			check(main_snapshot(game) == before and game.paid_care_job() == paid,"Recovery preserves main goals, stock, lives and paid progress")
			rounds += 1
		check(game.coins >= cash and game.coins < cash+5 and not game.start_supply_sort(now),"Recovery stops at whole-package budget")
		var quote: Dictionary = game.paid_care_recovery_quote()
		for item in quote.items:
			for pack in range(int(item.packs)):
				check(game.buy_product(item.product_id,game.order_job_id),"Earned money purchases actual package")
		check(game.paid_care_recovery_quote().is_empty() and game.begin_paid_care(now),"Same customer starts after real restock")
		var balance: int = game.coins
		complete(game,now)
		check(game.coins == balance+paid.gross,"Frozen gross paid once after genuine work")
	var game = fixture("coffee:dried",now)
	check(game.begin_paid_care(now) and game.advance_paid_care(game.paid_care_job().id,0,now),"Start and consume first real dose")
	game.stock.liquid_soap = 0
	var partial: Dictionary = game.paid_care_job()
	check(game.supply_sort_available(now),"Accepted partial job can recover missing remaining dose")
	check(game.start_supply_sort(now),"Start shelf for partial job")
	game = reload_game(game)
	game.refresh_time(now+121)
	check(game.phase == Game.PHASE_DRY and game.supply_sort_available(now+121),"Shelf recovery remains finishable when machine ends")
	sort_round(game)
	check(game.paid_care_job() == partial,"Machine boundary preserves exact paid cursor and fee")
	check(not game.advance_paid_care(partial.id,partial.cursor,now+121),"No paid dose charged outside running wash")
	# Main reservation + paid demand must be combined before package rounding.
	game.phase = Game.PHASE_FORMULA
	game.stain_index = 0
	game.stain_step = Game.STAIN_PRODUCT_ONE
	for id in game.stock: game.stock[id] = 0
	var combined: Dictionary = game.paid_care_recovery_quote()
	check(combined.gold == 50,"Two demands share packages; no doubled package budget")
	# An already-started task can finish if its customer disappears; no new farm.
	wash(game,now,120)
	check(game.start_supply_sort(now),"Another genuine shortage starts one task")
	check(game.cancel_paid_care(partial.id),"Explicit cancellation of partial paid care")
	check(game.supply_sort_available(now),"Already-started shelf work is not confiscated")
	sort_round(game)
	check(not game.supply_sort_available(now) and not game.start_supply_sort(now),"Cancelled need cannot repeat recovery during wash")
	game.save_extensions.supply_sort_job_v1.recovery_for_paid = "malformed"
	check(game.supply_sort_job().is_empty(),"Malformed paid origin is rejected")
	game = fixture("coffee:fresh",now)
	game.stock.liquid_soap = 0
	game.begin_paid_care(now)
	game.start_supply_sort(now)
	game.coins = 100
	check(game.supply_sort_available(now),"Existing job may finish when another source adds gold")
	sort_round(game)
	check(not game.supply_sort_available(now),"Added funds cannot enable another recovery job")
	game.save_blocked = true
	check(not game.supply_sort_available(now) and not game.start_supply_sort(now),"Protected save blocks recovery")
	print("Paid stock recovery: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
