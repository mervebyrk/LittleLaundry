extends "res://tools/test_recovery_job.gd"
const Rules = preload("res://scripts/paid_care_rules.gd")
const Lesson = preload("res://scripts/notebook_practice.gd")
func fixture(key: String, now: int):
	var game = Game.new()
	game.completed_orders = 2
	var recipes: Array = []
	for stain in game.StainCatalog.STAINS:
		for variant in stain.variants: recipes.append(game.StainCatalog.variant_key(stain.id,variant.id))
	game.chapters.apply_permanent_unlocks({"recipes":recipes,"garments":game.StainCatalog.garment_ids(),"products":Game.PRODUCTS.keys()})
	game.cleaned_variants.assign([key])
	for id in game.stock: game.stock[id] = 4
	game.hearts = 0
	game.next_life_at = now+7200
	game.coins = 0
	wash(game,now,120)
	return game
func complete(game, now: int) -> void:
	var job: Dictionary = game.paid_care_job()
	var bound := 0
	while job.status == "accepted" and bound < 20:
		check(game.advance_paid_care(job.id,job.cursor,now),"Real paid step advances")
		job = game.paid_care_job()
		bound += 1
	check(job.status == "completed","Real paid work reaches one completion")
func _init() -> void:
	var now := int(Time.get_unix_time_from_system())
	for id in Game.PRODUCTS:
		check(Rules.COSTS[id][0] == Game.PRODUCTS[id].price and Rules.COSTS[id][1] == Game.PRODUCTS[id].doses,"Immutable v1 cost catalogue matches original product packages")
	for stain in Game.STAIN_ATLAS:
		for variant in stain.variants:
			var key: String = stain.id+":"+variant.id
			var quote := Rules.quote(key)
			check(quote.gross == ceili(quote.cost+5.0-0.000000001) and quote.net >= 5.0-0.000000001,"Approved cost-plus-five fee: "+key)
			var game = fixture(key,now)
			var main_before := main_snapshot(game)
			check(game.ensure_paid_care_offer(now),"Known unlocked variant offered: "+key)
			var offer: Dictionary = game.paid_care_job()
			check(offer.recipe == key and offer.gross == quote.gross,"Exact variant/frozen quote")
			check(game.ensure_paid_care_offer(now) and game.paid_care_job() == offer,"Reopening cannot reroll offer")
			check(not game.accept_paid_care("stale",now),"Stale offer cannot accept")
			check(game.accept_paid_care(offer.id,now),"Accept with complete supplies")
			check(main_snapshot(game) == main_before and game.coins == 0,"Acceptance charges no money or dose")
			check(game.paid_care_running(now) and not game.recovery_available(now),"Shared sock availability blocks parallel work while paid resume remains available")
			check(not game.start_recovery_job(now) and not game.start_side_care(now),"Only one accepted optional care/sock job")
			var lesson = Lesson.begin(key,[key])
			for cursor in range(lesson.moves.size()):
				check(game.advance_paid_care(offer.id,cursor,now),"Bound recipe cursor accepted")
				check(not game.advance_paid_care(offer.id,cursor,now),"Duplicate cursor cannot consume/pay twice")
				var fresh = Game.new()
				check(Save.apply_dictionary(fresh,JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))),"Paid state restores through actual save decoder")
				check(fresh.paid_care_job() == game.paid_care_job(),"Job/quote/cursor/consumed doses survive JSON")
				game = fresh
			var result: Dictionary = game.paid_care_job()
			check(result.status == "completed" and game.coins == offer.gross,"Shown gross paid exactly once")
			check(is_equal_approx(Rules.consumed_cost(result),quote.cost),"Actual fractional cost equals correct recipe")
			check(game.paid_care_count(offer.order_id) == 1,"Quota belongs to origin order")
			check(game.order_job_id == main_before.id and game.hearts == main_before.hearts and game.order_quality == main_before.quality and game.chapter_summary() == main_before.chapter,"Side work cannot advance main delivery goals or quality/lives")
			for id in quote.demand: check(game.stock[id] == main_before.stock[id]-quote.demand[id],"Exactly real recipe doses spent")
	var game = fixture("coffee:dried",now)
	check(game.ensure_paid_care_offer(now),"Offer for boundary tests")
	var offer: Dictionary = game.paid_care_job()
	check(game.decline_paid_care(offer.id) and game.coins == 0,"Free decline")
	check(game.ensure_paid_care_offer(now) and game.paid_care_job().status == "declined","Declined offer stays declined")
	check(game.next_paid_care(offer.id,now) and game.paid_care_job().id != offer.id,"Explicit next creates a new identity")
	offer = game.paid_care_job()
	game.stock.glycerin = 0
	check(not game.accept_paid_care(offer.id,now),"Missing full recipe blocks acceptance")
	game.stock.glycerin = 4
	check(game.accept_paid_care(offer.id,now),"Restock enables same frozen offer")
	check(game.advance_paid_care(offer.id,0,now),"One real dose before cancellation")
	check(game.cancel_paid_care(offer.id) and game.coins == 0 and game.stock.glycerin == 3 and game.paid_care_count(offer.order_id) == 0,"Confirmed cancellation gives no refund/payment/completion")
	check(game.next_paid_care(offer.id,now),"After cancellation player can request another offer")
	offer = game.paid_care_job()
	check(game.accept_paid_care(offer.id,now),"Accept repeat")
	game.phase = Game.PHASE_FORMULA
	game.stain_index = 0
	game.stain_step = Game.STAIN_PRODUCT_ONE
	game.stock.glycerin = 1
	game.stock.liquid_soap = 1
	check(game.paid_care_materials().reserve.get("glycerin",0) == 1 and game.paid_care_materials().gold > 0,"Main unfinished recipe reserves its doses before side work")
	check(not game.advance_paid_care(offer.id,0,now) and game.stock.glycerin == 1,"Paused paid job cannot steal main dose")
	game.phase = Game.PHASE_WASH
	check(not game.advance_paid_care(offer.id,0,now+121) and game.stock.glycerin == 1,"Washer boundary cannot charge a dose")
	var old_order: String = game.order_job_id
	game._start_order(91234)
	check(game.paid_care_job().id == offer.id,"New main order preserves accepted customer work")
	wash(game,now,120)
	complete(game,now)
	check(game.paid_care_count(old_order) == 1 and game.paid_care_count(game.order_job_id) == 0,"Origin quota cannot move to another main order")
	game = fixture("coffee:fresh",now)
	for repetition in range(game.side_care_limit()):
		if repetition == 0: check(game.ensure_paid_care_offer(now),"Start quota test")
		else: check(game.next_paid_care(game.paid_care_job().id,now),"Next within same order quota")
		check(game.accept_paid_care(game.paid_care_job().id,now),"Accept within quota")
		complete(game,now)
	check(not game.next_paid_care(game.paid_care_job().id,now) and not game.can_start_side_care(now),"Finished quota persists across offer/legacy entry points")
	var unknown := {"version":77,"opaque":"keep"}
	game.save_extensions["paid_care_v1"] = unknown.duplicate()
	check(not game.ensure_paid_care_offer(now) and game.save_extensions.paid_care_v1 == unknown,"Unknown paid state preserved without overwrite")
	game = fixture("coffee:dried",now)
	game.cleaned_variants.assign(["wine:set"])
	game.chapters = game.ChapterProgression.new()
	check(not game.ensure_paid_care_offer(now),"Cleaned history cannot bypass chapter content access")
	game = fixture("coffee:dried",now)
	game.wash_queue.jobs.clear()
	game.wash_queue.start_job(game.completed_orders+1,"white","normal",now,120)
	check(not game.ensure_paid_care_offer(now),"Another order's machine cannot unlock paid work")
	check(Rules.quote("coffee:dried:unknown").is_empty(),"Malformed recipe key cannot become a valid quote")
	game = fixture("coffee:dried",now)
	check(game.ensure_paid_care_offer(now),"Create corruption-boundary fixture")
	var saved: Dictionary = game.save_extensions.paid_care_v1.duplicate(true)
	saved.job.balance_version = 2
	check(Rules.decode(saved).is_empty(),"Future fee version cannot be repriced as v1")
	saved = game.save_extensions.paid_care_v1.duplicate(true)
	saved.job.status = "completed"
	saved.job.cursor = Lesson.begin(saved.job.recipe,[saved.job.recipe]).moves.size()
	check(Rules.decode(saved).is_empty(),"Completed snapshot must include atomic origin quota evidence")
	game = fixture("coffee:dried",now)
	check(game.begin_paid_care(now),"One start action accepts eligible care")
	var started: Dictionary = game.paid_care_job()
	check(game.begin_paid_care(now) and game.paid_care_job() == started and game.stock.glycerin == 4 and game.coins == 0,"Repeated opens do not spend or restart work")
	game._start_order(1234)
	wash(game,now,120)
	check(game.begin_paid_care(now) and game.paid_care_job().id == started.id,"Started job keeps customer and origin across orders")
	game = fixture("coffee:dried",now)
	check(game.ensure_paid_care_offer(now),"Unstarted old proposal fixture")
	var old: Dictionary = game.paid_care_job()
	game._start_order(1234)
	wash(game,now,120)
	check(game.begin_paid_care(now) and game.paid_care_job().id != old.id and game.paid_care_job().order_id == game.order_job_id,"Old unstarted offer cannot block the current order")
	game = fixture("coffee:dried",now)
	game.stock.glycerin = 0
	check(not game.begin_paid_care(now) and game.paid_care_job().status == "offered" and game.stock.glycerin == 0,"Direct start retains supply guard")
	game.stock.glycerin = 4
	check(game.begin_paid_care(now) and game.paid_care_job().status == "accepted","Restock and reopen begins the same waiting job")
	game = fixture("coffee:dried",now)
	check(game.ensure_customer_offer(now),"Combined source creates a real sock proposal")
	var sock: Dictionary = game.customer_offer(now)
	check(game.begin_paid_care(now),"Paid work starts beside an unaccepted sock proposal")
	check(not game.accept_customer_offer(sock.id,now) and game.recovery_job().is_empty(),"Released customer acceptance path cannot bypass paid exclusion")
	var active: Dictionary = game.paid_care_job()
	check(game.cancel_paid_care(active.id),"Cancel only paid task")
	check(game.accept_customer_offer(sock.id,now),"Existing sock proposal remains available after paid cancellation")
	check(game.next_paid_care(active.id,now),"Create next paid candidate while sock work exists")
	var current_sock: Dictionary = game.recovery_job()
	check(not game.begin_paid_care(now) and game.recovery_job() == current_sock,"Automatic paid start cannot replace accepted sock work")
	print("Paid care: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
