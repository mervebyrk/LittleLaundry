extends "res://tools/test_chapter_delivery.gd"
var checks := 0
func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
func reload_game(game):
	var restored = Game.new()
	check(Save.apply_dictionary(restored,JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))),"Economy snapshot loads")
	return restored
func _init() -> void:
	var game = Game.new()
	check(game.order_economy_ledger().known,"New orders start with known zero consumption")
	game.perform_fabric_test("pinch")
	game.identify_fabric(game.current_stain().fabric)
	game.toggle_product("glycerin")
	check(game.apply_formula(),"Actual dose accepted")
	check(is_equal_approx(game.order_economy_ledger().cost,7.5),"Glycerin dose retains fractional value")
	var after_dose := game.order_economy_ledger()
	check(not game.apply_formula() and game.order_economy_ledger() == after_dose,"Repeated apply during action cannot double count")
	game = reload_game(game)
	check(int(game.order_economy_ledger().get("consumed",{}).get("glycerin",0)) == 1 and is_equal_approx(float(game.order_economy_ledger().get("cost",-1)),after_dose.cost),"Partial order consumption survives reload")
	finish_care(game)
	check(is_equal_approx(game.order_economy_ledger().cost,30.0/4+20.0/6),"Coffee exact fractional dose sum, no per-dose rounding")
	finish_basket(game)
	var before_pay: int = game.coins
	deliver(game)
	var receipt: Dictionary = game.order_economy_receipt()
	check(Save.save_to_disk(game,"/tmp/ll-order-economy-known.json"),"Actual delivered order saved for rendered receipt test")
	check(receipt.known and receipt.gross == 30 and is_equal_approx(receipt.net,30.0-30.0/4-20.0/6),"Receipt keeps gross payment and analytical net separate")
	check(game.coins == before_pay+30,"Wallet receives gross only; no second cost deduction")
	check(not game.fold_current("left") and game.order_economy_receipt() == receipt and game.coins == before_pay+30,"Repeated final fold cannot repay or alter receipt")
	game = reload_game(game)
	check(game.order_economy_receipt().get("known",false) and is_equal_approx(float(game.order_economy_receipt().get("net",-999)),receipt.net),"Frozen receipt and wallet survive reload")
	check(game.reset() and game.order_economy_ledger().cost == 0 and game.order_economy_receipt().is_empty(),"Next job clears receipt without carrying costs")
	var wrong = Game.new()
	wrong.phase = Game.PHASE_FORMULA
	wrong.toggle_product("liquid_soap")
	check(not wrong.apply_formula(),"Wrong real product consumes a dose")
	check(is_equal_approx(wrong.order_economy_ledger().cost,20.0/6),"Wrong consumed product is included")
	finish_care(wrong)
	finish_basket(wrong)
	wrong.piece_quality[0] = 0
	deliver(wrong)
	check(wrong.last_payment == 0 and wrong.order_economy_receipt().net < 0,"Unpaid delivery shows negative net, not clamped profit")
	var side = Game.new()
	var original := side.order_economy_ledger()
	side.phase = Game.PHASE_WASH
	side.side_task_stain_index = 0
	var side_stock: int = side.stock.liquid_soap
	check(not side.apply_side_product("liquid_soap"),"Wrong side-job dose is rejected after consumption")
	check(side.stock.liquid_soap == side_stock-1,"Side action really consumed the tested dose")
	check(side.order_economy_ledger() == original,"Side-job consumption never contaminates main order")
	var legacy: Dictionary = Save.to_dictionary(Game.new())
	legacy.extensions.erase("order_economy_v1")
	var old = Game.new()
	check(Save.apply_dictionary(old,legacy) and old.order_economy_ledger().is_empty(),"Missing old ledger does not invent known zero cost")
	finish_care(old)
	finish_basket(old)
	deliver(old)
	check(not old.order_economy_receipt().known,"Legacy partial history stays explicitly unknown")
	check(old.reset() and old.order_economy_ledger().known,"Legacy player starts a complete ledger on the next new job")
	var bad := Save.to_dictionary(wrong)
	bad.extensions.order_economy_v1.cost = -1
	var invalid = Game.new()
	check(Save.apply_dictionary(invalid,bad) and invalid.order_economy_receipt().is_empty(),"Malformed optional ledger cannot display fabricated profit or invalidate player save")
	check(is_equal_approx(game.EconomyRules.net_reward(12,30.0/4+20.0/6),7.0/6),"Historic coffee side reward gives 1.1667 net, not a rounded dose total")
	var buyer = Game.new()
	buyer.coins = 100
	check(buyer.buy_product("glycerin") and buyer.coins == 70,"Whole package purchase still costs thirty wallet gold")
	check(buyer.order_economy_ledger().cost == 0,"Buying unused supplies is not consumed dose cost")
	print("Order economy: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
