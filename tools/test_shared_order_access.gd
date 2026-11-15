extends SceneTree
const Chapters = preload("res://scripts/chapter_progression.gd")
const Generator = preload("res://scripts/order_generator.gd")
const Game = preload("res://scripts/game_state.gd")
const Catalog = preload("res://scripts/stain_catalog.gd")
var checks := 0
var failures := 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _init() -> void:
	var game := Game.new()
	for chapter in Chapters.CHAPTERS:
		var access: Dictionary = game.chapters.eligible_content()
		check(access == Generator.eligible_content(game.chapters),"Generator shares catalog access")
		for id in Game.PRODUCTS:
			check(game.product_unlocked(id) == access.products.has(id),"Purchase gate shares product access")
		var before := access.duplicate(true)
		game.coins = 0
		for product in game.stock: game.stock[product] = 0
		check(game.chapters.eligible_content() == before,"No cash or stock never revokes access")
		for key in access.recipes:
			var recipe: Dictionary = Catalog.variant(key.get_slice(":",0),key.get_slice(":",1))
			check(access.garments.has(recipe.garment_type),"Required garment is open")
			for product in [recipe.product_one,recipe.product_two]:
				check(product.is_empty() or game.product_unlocked(product),"Every required product is obtainable now")
		for goal in chapter.objectives: game.chapters.debug_complete_objective(goal.id)
	check(game.chapters.summary().finished,"Shared access tested across every chapter")
	var partial := Chapters.new()
	partial.apply_permanent_unlocks({"recipes":["ink:silk"]})
	check(not partial.eligible_content().recipes.has("ink:silk"),"Permanent recipe alone cannot bypass a locked garment")
	partial.apply_permanent_unlocks({"recipes":["ink:silk"],"garments":["silk_blouse"]})
	check(partial.eligible_content().recipes.has("ink:silk"),"Valid permanent garment/recipe rights remain usable")
	var current := partial.eligible_content()
	current.products.clear()
	check(not partial.eligible_content().products.is_empty(),"Returned access is not mutable shared state")
	print("Shared order access: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
