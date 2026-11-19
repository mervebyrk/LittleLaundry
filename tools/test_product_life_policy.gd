extends "res://tools/test_chapter_delivery.gd"
var checks := 0
func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
func wrong_dose(game) -> void:
	var stock: int = game.stock.liquid_soap
	var quality: int = game.order_percent()
	var hearts: int = game.hearts
	var lost: int = game.order_lives_lost
	var timer: int = game.next_life_at
	game.toggle_product("liquid_soap")
	check(not game.apply_formula(),"Wrong product is rejected")
	check(game.stock.liquid_soap == stock-1,"One real dose is consumed")
	check(game.order_percent() == quality-game.EconomyRules.PENALTY_WRONG_PRODUCT,"Only quality penalty is applied")
	check(game.hearts == hearts and game.order_lives_lost == lost and game.next_life_at == timer,"Lives and regeneration timer are untouched")
	check(not game.rule_armed("product"),"Product acknowledgement never arms life loss")
func _init() -> void:
	for old_ack in [false,true]:
		var game = Game.new()
		game.phase = Game.PHASE_FORMULA
		if old_ack:
			game.completed_orders = 3
			game.announced_rules = {"product":0}
		wrong_dose(game)
		var saved: Dictionary = Save.to_dictionary(game)
		var restored = Game.new()
		check(Save.apply_dictionary(restored,JSON.parse_string(JSON.stringify(saved))),"Old and new acknowledgements load")
		wrong_dose(restored)
		check(is_equal_approx(restored.order_economy_ledger().cost,40.0/6),"Actual wrong doses remain in analytical cost")
	var zero = Game.new()
	zero.phase = Game.PHASE_FORMULA
	zero.hearts = 0
	zero.next_life_at = int(Time.get_unix_time_from_system())+1800
	wrong_dose(zero)
	var silk = Game.new()
	silk.set_order(["silk_blouse"],[{"id":"ink","variant":"silk","piece":0}])
	silk.phase = Game.PHASE_FORMULA
	silk.stock.alcohol = 1
	silk.toggle_product("alcohol")
	check(not silk.apply_formula() and silk.stock.alcohol == 0,"Fabric-damaging product still consumes its dose")
	check(silk.hearts == 4 and silk.order_lives_lost == 1,"Silk damage retains the existing life consequence")
	print("Product life policy: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
