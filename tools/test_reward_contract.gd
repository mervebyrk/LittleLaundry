extends "res://tools/test_chapter_delivery.gd"
const Rewards = preload("res://scripts/reward_rules.gd")
var checks := 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _init() -> void:
	var game = Game.new()
	var q: Dictionary = game.order_reward_quote()
	check(q.source == "accepted" and q.maximum_gross == 30 and q.prices == [30] and q.balance_version == 1,"First real quote locks existing thirty-gold fee")
	check(game.full_price() == q.maximum_gross and game.calculate_payment() == q.maximum_gross,"Receipt and payment share the quote")
	var saved: Dictionary = Save.to_dictionary(game)
	var restored = Game.new()
	check(Save.apply_dictionary(restored,JSON.parse_string(JSON.stringify(saved))) and restored.order_reward_quote() == q,"Accepted quote survives JSON and job identity restore")
	var future_catalog: Dictionary = Rewards.CATALOGS.duplicate(true)
	future_catalog[2] = {"stained":90,"clean":40,"minimum_percent":50,"socks":8,"supply_sort":9}
	check(Rewards.validate_quote(q,game.order_job_id,"main",[true],future_catalog) == q,"New catalog does not reprice accepted v1 job")
	check(Rewards.quote(game.order_job_id,"main",[true],2,"accepted",future_catalog).maximum_gross == 90,"Only a new v2 quote uses the simulated new price")
	for percent in range(101):
		var amount: int = Rewards.settle(q,[percent]).gross
		check(amount == Game.EconomyRules.order_payment([30],[percent]),"Existing quality/threshold behavior preserved")
	for flags in [[true,false],[true,true,false],[false,false]]:
		var quote: Dictionary = Rewards.quote("mixed","main",flags)
		for qualities in [[0,100],[19,20],[99,100]]:
			var values: Array = qualities.duplicate()
			while values.size() < flags.size(): values.append(100)
			values.resize(flags.size())
			check(Rewards.settle(quote,values).gross == Game.EconomyRules.order_payment(quote.prices,values),"Mixed per-piece rounding remains identical")
	var broken: Dictionary = q.duplicate(true)
	broken.maximum_gross = 9999
	check(Rewards.validate_quote(broken,game.order_job_id,"main",[true]).is_empty(),"Edited maximum cannot manufacture gold")
	broken = q.duplicate(true)
	broken.balance_version = 999
	check(Rewards.validate_quote(broken,game.order_job_id,"main",[true]).is_empty(),"Unknown balance version is not a valid agreed quote")
	for value in [1.5,1e100,[],true]:
		broken = q.duplicate(true)
		broken.balance_version = value
		check(Rewards.validate_quote(broken,game.order_job_id,"main",[true]).is_empty(),"Malformed balance identity cannot become a quote")
	broken = q.duplicate(true)
	broken.prices = [30.5]
	check(Rewards.validate_quote(broken,game.order_job_id,"main",[true]).is_empty(),"Fractional edited fee cannot pass JSON normalization")
	check(Rewards.validate_quote(q,"different","main",[true]).is_empty(),"Quote belongs only to its original job")
	var before: int = game.coins
	finish_care(game)
	finish_basket(game)
	deliver(game)
	var result: Dictionary = game.order_reward_result()
	check(result.gross == 30 and result.maximum_gross == 30 and result.quality_loss == 0 and result.balance_version == q.balance_version,"Delivery settles exactly the accepted quote")
	check(game.coins == before+result.gross,"Actual wallet delta matches result")
	check(result.known and is_equal_approx(result.cost,30.0/4+20.0/6) and is_equal_approx(result.net,result.gross-result.cost),"Common result contains exact cost/net without a second charge")
	var rows := game.receipt()
	game.piece_quality[0] = 0 # Post-delivery debug mutation must not rewrite the paid receipt.
	check(game.order_reward_result() == result and game.receipt() == rows,"Paid result and receipt are frozen")
	check(not game.fold_current("up") and game.coins == before+30,"Duplicate final input cannot pay twice")
	restored = Game.new()
	check(Save.apply_dictionary(restored,JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))),"Paid job reloads")
	var loaded: Dictionary = restored.order_reward_result()
	check(not loaded.is_empty() and is_equal_approx(loaded.get("cost",-1),result.cost) and is_equal_approx(loaded.get("net",-1),result.net),"Fractional cost/net survive JSON precision")
	var exact: Dictionary = result.duplicate(true)
	exact.erase("cost")
	exact.erase("net")
	loaded.erase("cost")
	loaded.erase("net")
	check(loaded == exact,"Paid identity/version/quality and integer gold survive exactly")
	check(game.reset() and game.order_reward_quote().job_id != q.job_id and game.order_reward_result().is_empty(),"Next order gets a new quote and no old result")
	var old: Dictionary = saved.duplicate(true)
	old.extensions.erase("reward_quote_v1")
	check(Save.apply_dictionary(restored,old) and restored.order_reward_quote().source == "legacy_estimate","Missing old quote is visibly an estimate, not an invented agreement")
	check(restored.order_reward_quote().maximum_gross == 30,"Legacy fallback preserves existing tariff")
	for kind in ["socks","supply_sort"]:
		var flat: Dictionary = Rewards.quote("small",kind)
		check(flat.maximum_gross == 5 and Rewards.settle(flat).gross == 5 and flat.quality_policy == "completion","Material-free work uses same versioned contract")
	for key in ["recovery_sock_job_v1","supply_sort_job_v1"]:
		var small = Game.new()
		small.save_extensions[key] = {"version":1,"id":"a".repeat(32),"step":1,"status":"active","reward":5}
		var job: Dictionary = small.recovery_job() if key == "recovery_sock_job_v1" else small.supply_sort_job()
		check(job.get("balance_version") == 1 and job.get("reward") == 5 and job.get("step") == 1,"Old flat job retains version1 reward and progress")
		var kind: String = "socks" if key == "recovery_sock_job_v1" else "supply_sort"
		check(small.small_reward_quote(kind).maximum_gross == 5 and small.small_reward_result(kind).is_empty(),"Active flat job has a quote, no paid result")
		small.save_extensions[key].step = 3
		small.save_extensions[key].status = "completed"
		check(small.small_reward_result(kind).gross == 5 and small.small_reward_result(kind).net == 5,"Completed material-free result has known zero cost")
		small.save_extensions[key]["balance_version"] = []
		job = small.recovery_job() if key == "recovery_sock_job_v1" else small.supply_sort_job()
		check(job.is_empty(),"Malformed flat job balance is rejected safely")
	old.extensions.erase("order_economy_v1")
	check(Save.apply_dictionary(restored,old),"Legacy incomplete cost fixture loads")
	finish_care(restored)
	finish_basket(restored)
	deliver(restored)
	check(not restored.order_reward_result().known and not restored.order_reward_result().has("net"),"Unknown historical cost never becomes invented zero net cost")
	check(Rewards.saved_balance_version([]) == -1 and Rewards.saved_balance_version(1.5) == -1,"Malformed small-job version is safe")
	print("Reward contract: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
