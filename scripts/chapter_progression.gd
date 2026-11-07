class_name LaundryChapterProgression
extends RefCounted

# Content completion is separate from gold and the legacy order-count ladder.
# Only trusted, final delivery receipts enter this reducer. Integration with the
# chapter-aware generator and legacy disk migration belong to #3 and #6.
# GameState builds receipts from actual care actions and saves current progress.
const Catalog = preload("res://scripts/stain_catalog.gd")
const CATALOG_VERSION := 1
const CHAPTERS := [
	{"id": "first_customer", "tr": "İlk müşteri", "en": "First customer", "objectives": [
		{"id": "coffee_delivery", "tr": "Kahve lekeli gömleği teslim et", "en": "Deliver the coffee-stained shirt", "recipe": "coffee:dried", "garment": "white_shirt"}],
		"products": ["glycerin", "liquid_soap"], "garments": ["white_shirt"], "recipes": ["coffee:dried"]},
	{"id": "colored_basket", "tr": "Renkli sepet", "en": "Colored basket", "objectives": [
		{"id": "oil_delivery", "tr": "Yağ lekeli tişörtü teslim et", "en": "Deliver the oil-stained T-shirt", "recipe": "oil:cotton"},
		{"id": "wine_delivery", "tr": "Şarap lekeli gömleği teslim et", "en": "Deliver the wine-stained shirt", "recipe": "wine:fresh"},
		{"id": "colored_delivery", "tr": "Renkli ayırma içeren siparişi teslim et", "en": "Deliver an order with colored sorting", "group": "colored"}],
		"products": ["talc", "salt", "oxygen_bleach"], "garments": ["tshirt"], "recipes": ["oil:cotton", "wine:fresh", "coffee:fresh"]},
	{"id": "dark_fabrics", "tr": "Koyu kumaşlar", "en": "Dark fabrics", "objectives": [
		{"id": "grass_delivery", "tr": "Çim lekeli kotu teslim et", "en": "Deliver the grass-stained jeans", "recipe": "grass:denim"},
		{"id": "mud_delivery", "tr": "Çamurlu kotu teslim et", "en": "Deliver the muddy jeans", "recipe": "mud:denim"}],
		"products": ["alcohol", "gall_soap", "baking_soda"], "garments": ["jeans"], "recipes": ["grass:denim", "mud:denim", "ink:cotton"]},
	{"id": "delicate_care", "tr": "Hassas bakım", "en": "Delicate care", "objectives": [
		{"id": "silk_ink_delivery", "tr": "Mürekkepli ipeği teslim et", "en": "Deliver the ink-stained silk", "recipe": "ink:silk", "garment": "silk_blouse"},
		{"id": "delicate_delivery", "tr": "Hassas program ve gölgede kurutmayı tamamla", "en": "Complete delicate washing and shade drying", "program": "delicate", "dry_method": "shade"}],
		"products": [], "garments": ["silk_blouse"], "recipes": ["ink:silk"]},
	{"id": "fabric_care", "tr": "Kumaşa göre bakım", "en": "Fabric care", "objectives": [
		{"id": "wool_oil_delivery", "tr": "Yağ lekeli yünü teslim et", "en": "Deliver the oil-stained wool", "recipe": "oil:wool"},
		{"id": "flat_delivery", "tr": "Düz kurutmalı siparişi teslim et", "en": "Deliver an order with flat drying", "dry_method": "flat"},
		{"id": "mixed_delivery", "tr": "Üç kumaşlı sepeti teslim et", "en": "Deliver a basket with three fabrics", "min_fabrics": 3}],
		"products": [], "garments": ["wool_sweater"], "recipes": ["oil:wool"]},
	{"id": "advanced_stains", "tr": "İleri lekeler", "en": "Advanced stains", "objectives": [
		{"id": "sweat_delivery", "tr": "Ter sarısını temizleyip teslim et", "en": "Deliver the sweat-stained garment", "recipe": "sweat:cotton"},
		{"id": "rust_delivery", "tr": "Pas lekesini temizleyip teslim et", "en": "Deliver the rust-stained garment", "recipe": "rust:cotton"},
		{"id": "set_wine_delivery", "tr": "Sabitlenmiş şarabı temizleyip teslim et", "en": "Deliver the set wine-stained garment", "recipe": "wine:set"}],
		"products": ["vinegar", "lemon"], "garments": [], "recipes": ["sweat:cotton", "rust:cotton", "wine:set"]},
]

var _matched_jobs: Dictionary = {}
var _processed_jobs: Dictionary = {}
# Grandfathered legacy access is deliberately separate from objective receipts.
var _permanent_unlocks := {"products": [], "garments": [], "recipes": [], "features": []}

func current_index() -> int:
	for index in range(CHAPTERS.size()):
		if not chapter_complete(index):
			return index
	return CHAPTERS.size() - 1

func chapter_complete(index: int) -> bool:
	if index < 0 or index >= CHAPTERS.size():
		return false
	for objective in CHAPTERS[index].objectives:
		if _matched_jobs.get(objective.id, []).size() < int(objective.get("count", 1)):
			return false
	return true

func is_unlocked(chapter_id: String) -> bool:
	for index in range(current_index() + 1):
		if CHAPTERS[index].id == chapter_id:
			return true
	return false

func summary(language: String = "tr") -> Dictionary:
	return chapter_summary(current_index(), language)

# Read every chapter from the same receipts; the map never maintains its own counter.
func chapter_summary(index: int, language: String = "tr") -> Dictionary:
	if index < 0 or index >= CHAPTERS.size(): return {}
	var chapter: Dictionary = CHAPTERS[index]
	var objectives: Array[Dictionary] = []
	var completed := 0
	for definition in chapter.objectives:
		var count := int(definition.get("count", 1))
		var actual := mini(_matched_jobs.get(definition.id, []).size(), count)
		if actual >= count:
			completed += 1
		objectives.append({"id": definition.id, "text": definition.get(language, definition.tr), "completed": actual, "required": count})
	return {"chapter_id": chapter.id, "index": index, "title": chapter.get(language, chapter.tr), "completed": completed, "total": objectives.size(), "objectives": objectives, "finished": chapter_complete(CHAPTERS.size() - 1), "state": "completed" if chapter_complete(index) else ("current" if index == current_index() else "locked")}

func available(field: String) -> Array[String]:
	var result: Array[String] = []
	if field not in ["products", "garments", "recipes"]:
		return result
	for index in range(current_index() + 1):
		for value in CHAPTERS[index][field]:
			if not result.has(value): result.append(value)
	for value in _permanent_unlocks.get(field, []):
		if not result.has(value): result.append(value)
	return result

func apply_permanent_unlocks(data: Dictionary) -> void:
	_permanent_unlocks = {"products": [], "garments": [], "recipes": [], "features": []}
	for field in ["products", "garments", "recipes", "features"]:
		var values: Variant = data.get(field, [])
		if values is Array:
			for value in values:
				var id := str(value)
				if _valid_unlock(field, id) and not _permanent_unlocks[field].has(id): _permanent_unlocks[field].append(id)

static func _valid_unlock(field: String, id: String) -> bool:
	match field:
		"products": return id in ["lemon", "salt", "vinegar", "baking_soda", "talc", "liquid_soap", "alcohol", "gall_soap", "glycerin", "oxygen_bleach"]
		"garments": return not Catalog.garment(id).is_empty()
		"recipes": return Catalog.has_variant(id.get_slice(":", 0), id.get_slice(":", 1))
		"features": return id in ["closet", "room", "side_care", "offers", "store"]
	return false

func record_delivery(receipt: Dictionary) -> bool:
	# Money, accepted offers, cancelled work and side jobs never count as main deliveries.
	var job_id: String = str(receipt.get("job_id", ""))
	if job_id.is_empty() or receipt.get("status", "") != "delivered" or receipt.get("kind", "") != "main":
		return false
	if _processed_jobs.has(job_id):
		return false
	var pieces: Variant = receipt.get("pieces", [])
	if not pieces is Array or pieces.is_empty():
		return false
	for piece in pieces:
		if not piece is Dictionary:
			return false
	_processed_jobs[job_id] = true
	# Take one chapter snapshot: a delivery cannot cascade into the chapter it just opened.
	var chapter: Dictionary = CHAPTERS[current_index()]
	var changed := false
	for objective in chapter.objectives:
		if not matches_objective(objective, pieces):
			continue
		var matched: Array = _matched_jobs.get(objective.id, [])
		if matched.size() < int(objective.get("count", 1)):
			matched.append(job_id)
			_matched_jobs[objective.id] = matched
			changed = true
	return changed

static func matches_objective(objective: Dictionary, pieces: Array) -> bool:
	var fabrics: Array[String] = []
	for piece in pieces:
		var fabric := str(piece.get("fabric", ""))
		if not fabric.is_empty() and not fabrics.has(fabric):
			fabrics.append(fabric)
	if fabrics.size() < int(objective.get("min_fabrics", 0)):
		return false
	for piece in pieces:
		var matches := true
		# Filters must match the SAME garment, not unrelated pieces in a basket.
		for key in ["recipe", "garment", "group", "program", "dry_method"]:
			if objective.has(key) and piece.get(key, "") != objective[key]:
				matches = false
		if matches:
			return true
	return false

func to_dictionary() -> Dictionary:
	return {"version": CATALOG_VERSION, "matched_jobs": _matched_jobs.duplicate(true), "processed_jobs": _processed_jobs.keys()}

func apply_dictionary(data: Dictionary) -> bool:
	if int(data.get("version", 0)) != CATALOG_VERSION:
		return false
	var matched: Variant = data.get("matched_jobs", {})
	var processed: Variant = data.get("processed_jobs", [])
	if not matched is Dictionary or not processed is Array:
		return false
	var restored_processed: Dictionary = {}
	for job in processed:
		if job is String and not job.is_empty():
			restored_processed[job] = true
	var restored: Dictionary = {}
	for chapter in CHAPTERS:
		for objective in chapter.objectives:
			var values: Variant = matched.get(objective.id, [])
			if not values is Array:
				continue
			var valid: Array[String] = []
			for job in values:
				if job is String and restored_processed.has(job) and not valid.has(job) and valid.size() < int(objective.get("count", 1)):
					valid.append(job)
			restored[objective.id] = valid
	# Discard future chapter progress after the first incomplete chapter.
	var previous_complete := true
	for chapter in CHAPTERS:
		if not previous_complete:
			for objective in chapter.objectives:
				restored.erase(objective.id)
		else:
			for objective in chapter.objectives:
				if restored.get(objective.id, []).size() < int(objective.get("count", 1)):
					previous_complete = false
	_matched_jobs = restored
	_processed_jobs = restored_processed
	return true

# Validate content prerequisites before a generator or UI consumes the catalog.
static func validation_errors() -> Array[String]:
	var errors: Array[String] = []
	var ids: Dictionary = {}
	var unlocked := {"products": [], "garments": [], "recipes": []}
	for chapter in CHAPTERS:
		if ids.has(chapter.id):
			errors.append("Duplicate chapter: " + chapter.id)
		ids[chapter.id] = true
		for field in unlocked:
			unlocked[field].append_array(chapter[field])
		for key in chapter.recipes:
			var stain_id: String = key.get_slice(":", 0)
			var variant_id: String = key.get_slice(":", 1)
			if not Catalog.has_variant(stain_id, variant_id):
				errors.append("Unknown recipe: " + key)
				continue
			var recipe: Dictionary = Catalog.variant(stain_id, variant_id)
			if not unlocked.garments.has(recipe.garment_type):
				errors.append("Recipe needs a locked garment: " + key)
			for product in [recipe.product_one, recipe.product_two]:
				if not product.is_empty() and not unlocked.products.has(product):
					errors.append("Recipe needs a locked product: " + key)
		for objective in chapter.objectives:
			if ids.has(objective.id) or int(objective.get("count", 1)) < 1:
				errors.append("Invalid objective: " + objective.id)
			ids[objective.id] = true
			if objective.has("recipe") and not unlocked.recipes.has(objective.recipe):
				errors.append("Objective needs a locked recipe: " + objective.id)
	return errors

# Explicit developer operation; production events still require real deliveries.
func debug_complete_objective(objective_id: String) -> bool:
	if not OS.is_debug_build():
		return false
	for objective in CHAPTERS[current_index()].objectives:
		if objective.id == objective_id:
			var jobs: Array = _matched_jobs.get(objective_id, [])
			if jobs.size() >= int(objective.get("count", 1)):
				return false
			var id := "dev:" + objective_id + ":" + str(jobs.size())
			_processed_jobs[id] = true
			jobs.append(id)
			_matched_jobs[objective_id] = jobs
			return true
	return false
