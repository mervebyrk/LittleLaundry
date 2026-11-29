extends SceneTree

const Chapters = preload("res://scripts/chapter_progression.gd")
const Catalog = preload("res://scripts/stain_catalog.gd")
var failures := 0

func _expect(value: bool, message: String) -> void:
	if not value:
		failures += 1
		push_error(message)

func _receipt(id: String, recipe: String, garment: String = "white_shirt") -> Dictionary:
	var item: Dictionary = Catalog.garment(garment)
	return {"job_id": id, "kind": "main", "status": "delivered", "pieces": [{"recipe": recipe, "garment": garment, "fabric": item.fabric, "group": item.group, "program": "delicate" if item.delicate else "normal", "dry_method": item.dry_method}]}

func _init() -> void:
	_expect(Chapters.validation_errors().is_empty(), "Every recipe and objective is available in its own chapter")
	var game := Chapters.new()
	_expect(game.summary().completed == 0 and game.current_index() == 0, "New player starts at first customer")
	_expect(not game.is_unlocked("advanced_stains"), "Advanced chapter is locked")
	_expect(not game.record_delivery({"job_id": "coins", "kind": "purchase", "status": "delivered", "pieces": [{}]}), "Purchases never progress chapters")
	_expect(not game.record_delivery({"kind": "main", "status": "delivered", "pieces": [{}]}), "Missing stable job id rejected")
	var cancelled := _receipt("cancelled", "coffee:dried")
	cancelled.status = "cancelled"
	_expect(not game.record_delivery(cancelled), "Cancelled work cannot progress")
	var side := _receipt("side", "coffee:dried")
	side.kind = "side"
	_expect(not game.record_delivery(side), "Side work cannot replace main deliveries")
	var wrong := _receipt("wrong", "coffee:fresh")
	_expect(not game.record_delivery(wrong), "Wrong variant does not match")
	var delivery := _receipt("coffee-1", "coffee:dried")
	delivery.quality = 0
	delivery.used_help = true
	_expect(game.record_delivery(delivery), "Low quality and help do not invalidate content completion")
	_expect(game.current_index() == 1, "Coffee opens colored basket")
	_expect(not game.record_delivery(delivery), "Duplicate delivery does not progress next chapter")
	_expect(game.available("products").has("talc") and not game.available("products").has("lemon"), "Access is chapter based")
	_expect(game.record_delivery(_receipt("oil-1", "oil:cotton", "tshirt")), "Oil delivery counts")
	_expect(game.summary().completed == 2 and game.summary().total == 3, "One order may satisfy two distinct goals")
	var saved := game.to_dictionary()
	var restored := Chapters.new()
	_expect(restored.apply_dictionary(saved) and restored.summary() == game.summary(), "Progress survives round trip")
	_expect(not restored.record_delivery(_receipt("oil-1", "oil:cotton", "tshirt")), "Round trip preserves deduplication")
	_expect(restored.record_delivery(_receipt("wine-1", "wine:fresh")), "Wine completes the chapter")
	_expect(restored.current_index() == 2, "All required goals open next chapter")
	_expect(restored.record_delivery(_receipt("grass-1", "grass:denim", "jeans")), "Grass objective counts")
	_expect(restored.current_index() == 2, "One of two goals does not open chapter")
	_expect(restored.record_delivery(_receipt("mud-1", "mud:denim", "jeans")), "Mud objective counts")
	_expect(restored.current_index() == 3, "Both dark fabric goals open silk")
	var mismatched := _receipt("cross-piece", "ink:silk")
	mismatched.pieces.append(_receipt("x", "coffee:dried", "silk_blouse").pieces[0])
	restored.record_delivery(mismatched)
	_expect(restored.summary().completed == 1, "Recipe and garment filters cannot match different pieces")
	_expect(restored.record_delivery(_receipt("silk-1", "ink:silk", "silk_blouse")), "Real silk delivery completes both valid filters")
	_expect(restored.current_index() == 4, "Silk opens wool")
	restored.record_delivery(_receipt("wool-1", "oil:wool", "wool_sweater"))
	_expect(restored.summary().completed == 2, "Wool and flat drying count separately")
	var mixed := _receipt("mixed-1", "coffee:dried")
	mixed.pieces.append(_receipt("s", "ink:silk", "silk_blouse").pieces[0])
	mixed.pieces.append(_receipt("j", "mud:denim", "jeans").pieces[0])
	_expect(restored.record_delivery(mixed) and restored.current_index() == 5, "Three fabrics complete mixed goal")
	for recipe in ["sweat:cotton", "rust:cotton", "wine:set"]:
		restored.record_delivery(_receipt(recipe, recipe))
	_expect(restored.summary().finished and restored.summary().completed == 3, "Final chapter completes without out of range chapter")
	var snapshot := restored.to_dictionary()
	_expect(not restored.apply_dictionary({"version": 999}), "Unknown catalog version rejected")
	_expect(restored.to_dictionary() == snapshot, "Unknown version does not overwrite progress")
	_expect(not restored.record_delivery({"job_id": "bad", "kind": "main", "status": "delivered", "pieces": [5]}), "Malformed piece rejected")
	var corrupt := Chapters.new()
	_expect(corrupt.apply_dictionary({"version": 1, "processed_jobs": ["a", "b"], "matched_jobs": {"coffee_delivery": ["a", "a", "b"], "rust_delivery": ["b"], "unknown": ["a"]}}), "Known data can be sanitized")
	_expect(corrupt.current_index() == 1 and not corrupt.chapter_complete(5), "Future and unknown goals cannot bypass chapter order")
	# Catalog relationships must be usable within the chapter asking for them.
	var access := Chapters.new()
	var seen_ids: Dictionary = {}
	for chapter in Chapters.CHAPTERS:
		for field in ["products", "garments", "recipes"]:
			for value in chapter[field]:
				if field == "garments":
					_expect(not Catalog.garment(value).is_empty(), "Catalog garment exists: " + value)
				elif field == "recipes":
					_expect(Catalog.has_variant(value.get_slice(":", 0), value.get_slice(":", 1)), "Catalog recipe exists: " + value)
				else:
					_expect(Catalog.formula_products().has(value), "Catalog product exists: " + value)
		for objective in chapter.objectives:
			_expect(not seen_ids.has(objective.id), "Stable objective ids are unique")
			seen_ids[objective.id] = true
	_expect(access.summary("en").title == "First customer", "English content is available")
	if failures == 0:
		print("PASS: chapter catalog, delivery rules, unlocks, deduplication and snapshots")
	quit(1 if failures else 0)
