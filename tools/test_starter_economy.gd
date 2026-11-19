extends "res://tools/test_chapter_delivery.gd"
func _init() -> void:
	var game = Game.new()
	var orders := 0
	var spent := 0
	while not game.chapter_summary().finished and orders < 30:
		var quote: Dictionary = game.order_material_quote()
		for item in quote.items:
			while int(game.stock[item.product_id]) < int(item.needed):
				var before: int = game.coins
				if not game.buy_product(item.product_id):
					push_error("Main income cannot fund required package: " + str(item.product_id) + " at chapter " + str(game.chapter_summary().index) + ", coins=" + str(game.coins))
					quit(1)
					return
				spent += before - game.coins
		check(game.order_material_quote().gold == 0, "All active order materials covered")
		finish_care(game)
		finish_basket(game)
		deliver(game)
		orders += 1
		check(game.phase == Game.PHASE_DELIVERY and game.last_payment > 0, "Real main delivery earns gold")
		if not game.chapter_summary().finished: game.reset()
	check(game.chapter_summary().finished, "Fresh starter and main income complete all six chapters")
	check(game.coins >= 0 and game.hearts == 5 and game.side_tasks_completed == 0 and game.processed_transactions.is_empty() and game.product_ads_used == 0, "No debt, side jobs, ads or IAP needed in perfect-care path")
	print("Starter economy: orders=%d, package_gold=%d, balance=%d, failures=%d" % [orders,spent,game.coins,failures])
	quit(1 if failures else 0)
