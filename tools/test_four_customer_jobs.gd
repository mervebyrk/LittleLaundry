extends "res://tools/test_recovery_job.gd"
const Offers = preload("res://scripts/customer_job_offers.gd")
func unlock(game, index: int) -> void:
	for chapter in range(index):
		for goal in game.chapters.CHAPTERS[chapter].objectives:
			game.chapters.debug_complete_objective(str(goal.id))

func _init() -> void:
	check(Game.SmallJob.options({"kind":"packing","step":0})==["shirt","trousers","towel"],"Packing exposes real garment identities instead of abstract tokens")
	var now := int(Time.get_unix_time_from_system())+10
	for chapter in range(6):
		var access = Game.new()
		unlock(access,chapter)
		check(access.eligible_customer_job_kinds().size()==mini(chapter+1,4),"One new type per chapter; no locked type")
	for seed in range(40):
		var game = Game.new()
		unlock(game,3)
		game.order_seed = seed
		wash(game,now)
		game.coins=0
		game.hearts=0
		game.next_life_at=now+1800
		for key in game.stock:game.stock[key]=0
		var snapshot := main_snapshot(game)
		var previous := ""
		for cycle in range(3):
			var seen: Array=[]
			for turn in range(4):
				check(game.ensure_customer_offer(now),"Offer available without gold/stock/lives")
				var offer: Dictionary = game.customer_offer(now)
				check(offer.kind not in seen and offer.kind!=previous,"All four kinds once per bag, no boundary repeat")
				seen.append(offer.kind)
				previous=offer.kind
				var offered_save: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))
				var restored = Game.new()
				check(Save.apply_dictionary(restored,offered_save),"Offered job snapshot loads")
				game=restored
				check(game.customer_offer(now)==offer,"Offer identity and fee stable through JSON")
				check(game.accept_customer_offer(offer.id,now),"Offer accepted once")
				check(not game.accept_customer_offer(offer.id,now),"Duplicate accept rejected")
				var task: Dictionary = game.recovery_job() if offer.kind=="socks" else game.customer_small_job()
				var total: int = 3 if offer.kind=="socks" else game.SmallJob.total(offer.kind)
				var gold: int = game.coins
				for step in range(total):
					var before: Dictionary = task.duplicate(true)
					var correct: String = game.recovery_sock_id() if offer.kind=="socks" else game.SmallJob.target(task)
					if offer.kind=="socks":check(not game.match_recovery_sock(task.id,step,"wrong",now),"Wrong sock is neutral")
					else:check(not game.perform_customer_small_job(task.id,step,"wrong",now),"Wrong task choice is neutral")
					check(game.coins==gold and main_snapshot(game)==snapshot,"No wrong-choice resources or main side effects")
					# Every micro-step is saved before a machine-end and main-order change.
					check(Save.apply_dictionary(restored,JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))),"Micro-step JSON restores")
					game=restored
					game.refresh_time(now+61)
					check(game.customer_offer(now+61).status=="paused","Every micro-step pauses at machine end")
					if offer.kind=="socks":check(not game.match_recovery_sock(task.id,step,correct,now+61),"Paused sock callback rejected")
					else:check(not game.perform_customer_small_job(task.id,step,correct,now+61),"Paused task callback rejected")
					check((game.recovery_job() if offer.kind=="socks" else game.customer_small_job())==before,"Pause preserves all completed placements")
					wash(game,now)
					check(game.customer_offer(now).id==offer.id,"Same customer resumes next wash")
					if offer.kind=="socks":
						check(game.match_recovery_sock(task.id,step,correct,now),"Sock micro-step accepted")
						check(not game.match_recovery_sock(task.id,step,correct,now),"Duplicate sock micro-step rejected")
					else:
						check(game.perform_customer_small_job(task.id,step,correct,now),"Task micro-step accepted")
						check(not game.perform_customer_small_job(task.id,step,correct,now),"Duplicate task micro-step rejected")
					task=game.recovery_job() if offer.kind=="socks" else game.customer_small_job()
				check(game.customer_offer(now).status=="completed" and game.coins==gold+5,"Final step pays shown five gold once")
				check(main_snapshot(game)==snapshot,"All kinds preserve main resources and chapter targets")
				var end=Game.new()
				check(Save.apply_dictionary(end,JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))) and end.coins==gold+5,"Completion and reward reload together")
				check(not game.decline_customer_offer(offer.id,now),"Cannot decline paid work")
				check(game.next_customer_offer(offer.id,now),"Explicit next advances saved bag")
	# A changed main order cannot remove a paused non-sock job.
	var pending = Game.new()
	unlock(pending,3)
	wash(pending,now)
	pending.ensure_customer_offer(now)
	while pending.customer_offer(now).kind=="socks":
		var id: String = pending.customer_offer(now).id
		pending.decline_customer_offer(id,now)
		pending.next_customer_offer(id,now)
	var offer: Dictionary = pending.customer_offer(now)
	pending.accept_customer_offer(offer.id,now)
	var saved_task: Dictionary = pending.customer_small_job()
	check(pending.reset(now),"New main order fixture starts")
	check(pending.customer_offer(now).status=="paused" and pending.customer_small_job()==saved_task,"New main identity preserves paused task")
	wash(pending,now)
	check(pending.ensure_customer_offer(now) and pending.customer_offer(now).id==offer.id,"New order wash resumes old customer")
	pending.save_blocked=true
	check(not pending.perform_customer_small_job(saved_task.id,0,pending.SmallJob.target(saved_task),now),"Protected save blocks job changes")
	var malformed: Dictionary = saved_task.duplicate(true)
	malformed.step=0.5
	pending.save_extensions.customer_small_job_v1=malformed
	check(pending.customer_small_job().is_empty(),"Fractional progress rejected")
	malformed.step=0
	malformed.balance_version=99
	check(pending.customer_small_job().is_empty(),"Unknown balance rejected")
	malformed.balance_version=1
	malformed.reward=-1
	pending.save_extensions.customer_small_job_v1=malformed
	check(pending.customer_small_job().is_empty(),"Old balance without this kind cannot validate negative sentinel reward")
	print("Four customer jobs: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
