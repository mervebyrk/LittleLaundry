extends "res://tools/test_recovery_job.gd"
const Offers = preload("res://scripts/customer_job_offers.gd")
func _init() -> void:
	var state := Offers.initial(4321)
	var previous := ""
	for cycle in range(12):
		var seen: Array = []
		for turn in range(4):
			var same := Offers.next(state,Offers.KINDS,"Deniz",5,1)
			var next := Offers.next(state,Offers.KINDS,"Deniz",5,1)
			check(same == next,"Same seed/counter produces same proposal")
			check(next.current.kind != previous,"No adjacent duplicate across bag boundaries")
			check(next.current.kind not in seen,"Each eligible kind appears once per bag")
			seen.append(next.current.kind)
			previous = next.current.kind
			state = Offers.decode(JSON.parse_string(JSON.stringify(next)))
			check(not state.is_empty(),"Offer/bag survives JSON number normalization")
	var uninterrupted := Offers.initial(9876)
	var reloaded := Offers.initial(9876)
	for turn in range(24):
		uninterrupted = Offers.next(uninterrupted,Offers.KINDS,"Deniz",5,1)
		reloaded = Offers.next(Offers.decode(JSON.parse_string(JSON.stringify(reloaded))),Offers.KINDS,"Deniz",5,1)
		check(uninterrupted == reloaded,"Reloaded sequence exactly matches uninterrupted ordering")
	check(Offers.next(state,[],"Deniz",5,1).is_empty(),"No eligible work creates no offer")
	var game = Game.new()
	var now := 200000
	check(not game.ensure_customer_offer(now),"No home offer without a running washer")
	wash(game,now)
	game.coins = 0
	game.hearts = 0
	for key in Game.PRODUCTS: game.stock[key] = 0
	var before := main_snapshot(game)
	check(game.ensure_customer_offer(now),"Offer is accessible without stock, lives or money during wash")
	var first := game.customer_offer(now)
	check(first.kind == "socks" and first.status == "offered","Only implemented socks are eligible")
	for i in range(5): game.ensure_customer_offer(now)
	check(game.customer_offer(now) == first,"Reopening never rerolls an offered task")
	check(not game.accept_customer_offer("stale-id",now),"Unknown acceptance does nothing")
	check(game.decline_customer_offer(first.id,now),"Offer can be declined free of charge")
	check(not game.decline_customer_offer(first.id,now) and not game.accept_customer_offer(first.id,now),"Terminal decision cannot repeat or turn into acceptance")
	check(game.coins == 0 and main_snapshot(game) == before,"Decline does not alter the main job or resources")
	var declined := game.customer_offer(now)
	game.ensure_customer_offer(now)
	check(game.customer_offer(now) == declined,"Reopening a declined offer does not silently create a new one")
	check(game.next_customer_offer(first.id,now),"Explicit next request advances the saved sequence")
	var offered := game.customer_offer(now)
	check(offered.id != first.id and offered.reward == 5,"New proposal has a new identity and frozen existing fee")
	check(not game.next_customer_offer(first.id,now),"Stale Next cannot skip the proposal")
	var signals: Array = []
	var save_probe := func(): signals.append(Save.to_dictionary(game))
	game.save_requested.connect(save_probe)
	check(game.accept_customer_offer(offered.id,now),"Accept creates and binds the work")
	check(signals.size() == 1,"Acceptance emits one atomic save snapshot")
	var snapshot: Dictionary = signals[0]
	check(snapshot.extensions.customer_offers_v1.current.job_id == snapshot.extensions.recovery_sock_job_v1.id,"Acceptance and job identity are in the same saved snapshot")
	check(not game.accept_customer_offer(offered.id,now),"Duplicate Accept cannot replace the active job")
	game.save_requested.disconnect(save_probe)
	var id: String = game.recovery_job().id
	check(game.match_recovery_sock(id,0,game.recovery_sock_id(),now),"Accepted work progresses through existing rules")
	var path := "/tmp/little-laundry-customer-offers.json"
	check(Save.save_to_disk(game,path),"Offer and partial work saved to disk")
	var restored = Game.new()
	check(Save.load_from_disk(restored,path),"Load into a fresh game")
	game = restored
	check(game.customer_offer(now).id == offered.id and game.recovery_job().step == 1,"Same accepted offer and step restored")
	game.refresh_time(now+61)
	check(game.customer_offer(now+61).status == "paused","Washer completion derives a paused status")
	check(not game.decline_customer_offer(offered.id,now+61) and not game.next_customer_offer(offered.id,now+61),"Paused work cannot be discarded or replaced by stale decisions")
	check(not game.match_recovery_sock(id,1,game.recovery_sock_id(),now+61),"No step or reward after washer ends")
	wash(game,now+70)
	check(game.ensure_customer_offer(now+70) and game.customer_offer(now+70).id == offered.id,"Next wash resumes the same accepted customer")
	for step in range(1,3): check(game.match_recovery_sock(id,step,game.recovery_sock_id(),now+70),"Remaining pair completes normally")
	check(game.customer_offer(now+70).status == "completed" and game.coins == 5,"Completion pays the frozen quote exactly once")
	check(not game.accept_customer_offer(offered.id,now+70) and not game.next_customer_offer(first.id,now+70),"Old decisions cannot repeat payment or skip the next customer")
	check(main_snapshot(game) == before,"Main order, stock, lives, quality and goals remain unchanged")
	check(game.next_customer_offer(offered.id,now+70),"A completed task permits the next proposal")
	var legacy = Game.new()
	wash(legacy,now)
	check(legacy.start_recovery_job(now),"Legacy direct work can still load")
	var saved := legacy.recovery_job()
	check(legacy.ensure_customer_offer(now),"Legacy active work is adopted")
	check(legacy.recovery_job() == saved and legacy.customer_offer(now).job_id == saved.id,"Legacy adoption preserves progress, identity and price")
	var legacy_offer := legacy.customer_offer(now)
	check(legacy.match_recovery_sock(saved.id,0,legacy.recovery_sock_id(),now),"Legacy adopted work still completes a real pair")
	var main_before: String = legacy.order_job_id
	check(legacy.reset(now),"Main-order reset fixture succeeds")
	check(legacy.order_job_id != main_before and legacy.customer_offer(now).id == legacy_offer.id and legacy.customer_offer(now).status == "paused","Different main order keeps the pending customer and pauses it")
	check(legacy.recovery_job().step == 1,"Changing main order does not reset completed pairs")
	wash(legacy,now+2)
	check(legacy.ensure_customer_offer(now+2) and legacy.customer_offer(now+2).id == legacy_offer.id,"Pending customer resumes independently of the new order identity")
	legacy.save_extensions.customer_offers_v1.version = 99
	var unknown: Dictionary = legacy.save_extensions.customer_offers_v1.duplicate(true)
	check(not legacy.ensure_customer_offer(now) and legacy.save_extensions.customer_offers_v1 == unknown,"Unknown extension version is preserved, not silently reset")
	unknown.version = 1
	unknown.current.kind = "packing"
	unknown.current.job_id = "ffffffffffffffffffffffffffffffff"
	legacy.save_extensions.customer_offers_v1 = unknown.duplicate(true)
	check(not legacy.ensure_customer_offer(now+2) and legacy.save_extensions.customer_offers_v1 == unknown,"Reserved unimplemented kind cannot be overwritten by legacy adoption")
	var malformed := Offers.initial(1)
	malformed.sequence = 0.5
	check(Offers.decode(malformed).is_empty(),"Malformed sequence rejected")
	print("Customer offers: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
