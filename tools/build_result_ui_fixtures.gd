extends "res://tools/test_chapter_delivery.gd"
const DIRECTORY := "/tmp/ll-ui26-fixtures"
func save_fixture(game, name: String) -> void:
	check(Save.save_to_disk(game,DIRECTORY+"/"+name+".json"),"Write actual delivery fixture: "+name)
func fund(game) -> bool:
	for item in game.order_material_quote().items:
		for pack in range(int(item.packs)):
			if not game.buy_product(item.product_id):
				check(false,"Cannot fund actual care for fixture")
				return false
	return true
func _init() -> void:
	DirAccess.make_dir_recursive_absolute(DIRECTORY)
	seed(2601)
	var game = Game.new()
	for order_index in range(30):
		if not fund(game): break
		finish_care(game)
		finish_basket(game)
		if order_index == 0: save_fixture(game,"before-payment")
		deliver(game)
		if order_index == 0: save_fixture(game,"unlock")
		if order_index == 1:
			check(game.pending_chapter_notice().is_empty(),"Second delivery is a normal partial-chapter receipt")
			save_fixture(game,"normal")
		if game.chapter_summary().finished:
			save_fixture(game,"final")
			break
		if not game.pending_chapter_notice().is_empty(): game.acknowledge_chapter_notice()
		check(game.reset(),"Actual next fixture order starts")
	check(game.chapter_summary().finished,"Actual model deliveries complete final chapter fixture")
	var unpaid = Game.new()
	finish_care(unpaid)
	finish_basket(unpaid)
	var expected: String = unpaid.active_garments()[0].fold[0]
	for mistake in range(25): unpaid.fold_current("right" if expected != "right" else "left")
	deliver(unpaid)
	check(unpaid.last_payment == 0,"Unpaid fixture was truly delivered with zero payment")
	save_fixture(unpaid,"unpaid")
	var zero = Game.new()
	zero.hearts = 0 # Explicit initial resource fixture; no post-completion grants.
	zero.next_life_at = int(Time.get_unix_time_from_system())+7200
	finish_care(zero)
	finish_basket(zero)
	deliver(zero)
	check(zero.hearts == 0 and zero.last_payment == 30,"Zero-life existing order can be delivered without starting another")
	save_fixture(zero,"zero-life")
	print("Result fixtures: failures=%d" % failures)
	quit(1 if failures else 0)
