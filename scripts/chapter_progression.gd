class_name LaundryChapterProgression
extends RefCounted

# Content completion is separate from gold and the legacy order-count ladder.
# GameState records final deliveries and saves current progress.
const Catalog = preload("res://scripts/stain_catalog.gd")
const CustomerOffers = preload("res://scripts/customer_job_offers.gd")
const CATALOG_VERSION := 1
const SIDE_GOAL_KIND := "packing"
const CHAPTERS := [
	{"id": "first_customer", "order": 0, "previous": "", "theme": "first_customer", "required_equipment": [], "job_types": ["main"], "tr": "İlk müşteri", "en": "First customer", "objectives": [
		{"id": "coffee_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Kahve lekeli gömleği teslim et", "en": "Deliver the coffee-stained shirt", "recipe": "coffee:dried", "garment": "white_shirt"}],
		"products": ["glycerin", "liquid_soap"], "garments": ["white_shirt"], "recipes": ["coffee:dried"]},
	{"id": "colored_basket", "order": 1, "previous": "first_customer", "theme": "colored_basket", "required_equipment": [], "job_types": ["main"], "tr": "Renkli sepet", "en": "Colored basket", "objectives": [
		{"id": "oil_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Yağ lekeli tişörtü teslim et", "en": "Deliver the oil-stained T-shirt", "recipe": "oil:cotton"},
		{"id": "wine_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Şarap lekeli gömleği teslim et", "en": "Deliver the wine-stained shirt", "recipe": "wine:fresh"},
		{"id": "colored_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Renkli ayırma içeren siparişi teslim et", "en": "Deliver an order with colored sorting", "group": "colored"}],
		"products": ["talc", "salt", "oxygen_bleach"], "garments": ["tshirt"], "recipes": ["oil:cotton", "wine:fresh", "coffee:fresh"]},
	{"id": "dark_fabrics", "order": 2, "previous": "colored_basket", "theme": "dark_fabrics", "required_equipment": [], "job_types": ["main"], "tr": "Koyu kumaşlar", "en": "Dark fabrics", "objectives": [
		{"id": "grass_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Çim lekeli kotu teslim et", "en": "Deliver the grass-stained jeans", "recipe": "grass:denim"},
		{"id": "mud_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Çamurlu kotu teslim et", "en": "Deliver the muddy jeans", "recipe": "mud:denim"}],
		"products": ["alcohol", "gall_soap", "baking_soda"], "garments": ["jeans"], "recipes": ["grass:denim", "mud:denim", "ink:cotton"]},
	{"id": "delicate_care", "order": 3, "previous": "dark_fabrics", "theme": "delicate_care", "required_equipment": [], "job_types": ["main"], "tr": "Hassas bakım", "en": "Delicate care", "objectives": [
		{"id": "silk_ink_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Mürekkepli ipeği teslim et", "en": "Deliver the ink-stained silk", "recipe": "ink:silk", "garment": "silk_blouse"},
		{"id": "delicate_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Hassas program ve gölgede kurutmayı tamamla", "en": "Complete delicate washing and shade drying", "program": "delicate", "dry_method": "shade"}],
		"products": [], "garments": ["silk_blouse"], "recipes": ["ink:silk"]},
	{"id": "fabric_care", "order": 4, "previous": "delicate_care", "theme": "fabric_care", "required_equipment": [], "job_types": ["main"], "tr": "Kumaşa göre bakım", "en": "Fabric care", "objectives": [
		{"id": "wool_oil_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Yağ lekeli yünü teslim et", "en": "Deliver the oil-stained wool", "recipe": "oil:wool"},
		{"id": "flat_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Düz kurutmalı siparişi teslim et", "en": "Deliver an order with flat drying", "dry_method": "flat"},
		{"id": "mixed_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Üç kumaşlı sepeti teslim et", "en": "Deliver a basket with three fabrics", "min_fabrics": 3}],
		"products": [], "garments": ["wool_sweater"], "recipes": ["oil:wool"]},
	{"id": "advanced_stains", "order": 5, "previous": "fabric_care", "theme": "advanced_stains", "required_equipment": [], "job_types": ["main"], "tr": "İleri lekeler", "en": "Advanced stains", "objectives": [
		{"id": "sweat_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Ter sarısını temizleyip teslim et", "en": "Deliver the sweat-stained garment", "recipe": "sweat:cotton"},
		{"id": "rust_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Pas lekesini temizleyip teslim et", "en": "Deliver the rust-stained garment", "recipe": "rust:cotton"},
		{"id": "set_wine_delivery", "event": "delivered", "step": "delivery", "job_type": "main", "count": 1, "count_policy": "distinct_jobs_per_objective", "tr": "Sabitlenmiş şarabı temizleyip teslim et", "en": "Deliver the set wine-stained garment", "recipe": "wine:set"}],
		"products": ["vinegar", "lemon"], "garments": [], "recipes": ["sweat:cotton", "rust:cotton", "wine:set"]},
]

var catalog: Array
var _matched_jobs: Dictionary = {}
var _processed_jobs: Dictionary = {}
# Grandfathered legacy access is deliberately separate from objective receipts.
var _permanent_unlocks := {"products": [], "garments": [], "recipes": [], "features": []}

func _init(definitions: Array = CHAPTERS) -> void:
	catalog = definitions.duplicate(true)

func current_index() -> int:
	for index in range(catalog.size()):
		if not chapter_complete(index):
			return index
	return catalog.size() - 1

func chapter_complete(index: int) -> bool:
	if index < 0 or index >= catalog.size():
		return false
	for objective in catalog[index].objectives:
		if _matched_jobs.get(objective.id, []).size() < int(objective.get("count", 1)):
			return false
	return true

func is_unlocked(chapter_id: String) -> bool:
	for index in range(current_index() + 1):
		if catalog[index].id == chapter_id:
			return true
	return false

func summary(language: String = "tr") -> Dictionary:
	return chapter_summary(current_index(), language)

# Read every chapter from the same receipts; the map never maintains its own counter.
func chapter_summary(index: int, language: String = "tr") -> Dictionary:
	if index < 0 or index >= catalog.size(): return {}
	var chapter: Dictionary = catalog[index]
	var objectives: Array[Dictionary] = []
	var completed := 0
	for definition in chapter.objectives:
		var count := int(definition.get("count", 1))
		var actual := mini(_matched_jobs.get(definition.id, []).size(), count)
		if actual >= count:
			completed += 1
		objectives.append({"id": definition.id, "text": definition.get(language, definition.tr),
			"completed": actual, "required": count, "job_type": definition.job_type})
	return {"chapter_id": chapter.id, "index": index, "title": chapter.get(language, chapter.tr), "completed": completed, "total": objectives.size(), "objectives": objectives, "finished": chapter_complete(catalog.size() - 1), "state": "completed" if chapter_complete(index) else ("current" if index == current_index() else "locked")}

# The order generator and the unlock receipt use the same remaining target.
static func next_order_objective(progress: Dictionary) -> Dictionary:
	for objective in progress.objectives:
		if objective.get("job_type", "main") == "main" and objective.completed < objective.required:
			return objective
	return {}

func pending_side_goal_kind() -> String:
	for objective in catalog[current_index()].objectives:
		if objective.job_type == SIDE_GOAL_KIND and _matched_jobs.get(objective.id, []).size() < int(objective.count):
			return SIDE_GOAL_KIND
	return ""

# Read only the objectives this exact delivered job actually advanced. Looking
# at the new current chapter would show the next target after an unlock.
func delivery_objectives(job_id: String, language: String = "tr") -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if job_id.is_empty() or not _processed_jobs.has(job_id): return result
	for chapter in catalog:
		for objective in chapter.objectives:
			var jobs: Array = _matched_jobs.get(objective.id, [])
			if not jobs.has(job_id): continue
			result.append({"id":objective.id,"text":objective.get(language,objective.tr),
				"completed":mini(jobs.size(),int(objective.count)),"required":int(objective.count)})
	return result

func available(field: String) -> Array[String]:
	var result: Array[String] = []
	if field not in ["products", "garments", "recipes"]:
		return result
	for index in range(current_index() + 1):
		for value in catalog[index][field]:
			if not result.has(value): result.append(value)
	for value in _permanent_unlocks.get(field, []):
		if not result.has(value): result.append(value)
	return result

# Shared by generator, recipe teaching and product purchase gates. Temporary
# balance/stock shortages never remove required content or revoke access.
func eligible_content() -> Dictionary:
	var garments: Array[String] = available("garments")
	var products: Array[String] = available("products")
	var recipes: Array[String] = []
	for key in available("recipes"):
		if not Catalog.has_variant(key.get_slice(":", 0), key.get_slice(":", 1)):
			continue
		var recipe: Dictionary = Catalog.variant(key.get_slice(":", 0), key.get_slice(":", 1))
		if not garments.has(recipe.garment_type):
			continue
		var ready := true
		for product in [recipe.product_one, recipe.product_two]:
			if not product.is_empty() and not products.has(product):
				ready = false
		if ready:
			recipes.append(key)
	return {"garments": garments, "products": products, "recipes": recipes}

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
		"recipes": return id.count(":") == 1 and Catalog.has_variant(id.get_slice(":", 0), id.get_slice(":", 1))
		"features": return id in ["closet", "room", "side_care", "offers", "store"]
	return false

func record_delivery(receipt: Dictionary) -> bool:
	var job_id: String = str(receipt.get("job_id", ""))
	if job_id.is_empty() or receipt.get("status", "") != "delivered" or receipt.get("kind", "") != "main" or receipt.get("step", "delivery") != "delivery":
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
	var chapter: Dictionary = catalog[current_index()]
	if not str(receipt.get("chapter_id", "")).is_empty() and receipt.chapter_id != chapter.id:
		return false
	var changed := false
	for objective in chapter.objectives:
		if matches_objective(objective, pieces) and _match_job(objective, job_id):
			changed = true
	return changed

func record_side_delivery(job_id: String, kind: String) -> bool:
	if kind != SIDE_GOAL_KIND or job_id.length() != 32 or not job_id.is_valid_hex_number(false) or _processed_jobs.has(job_id):
		return false
	var index := current_index()
	# Record eligible completions in catalogs using this feature, including early
	# or surplus deliveries, so the same receipt cannot earn a future objective.
	for chapter in catalog:
		if kind in chapter.job_types:
			_processed_jobs[job_id] = true
			break
	if not _processed_jobs.has(job_id):
		return false
	for objective in catalog[index].objectives:
		if objective.job_type == kind:
			return _match_job(objective, job_id)
	return false

func _match_job(objective: Dictionary, job_id: String) -> bool:
	var matched: Array = _matched_jobs.get(objective.id, [])
	if matched.size() >= int(objective.get("count", 1)):
		return false
	matched.append(job_id)
	_matched_jobs[objective.id] = matched
	return true

static func matches_objective(objective: Dictionary, pieces: Array) -> bool:
	if objective.get("event", "delivered") != "delivered" or objective.get("step", "delivery") != "delivery" or objective.get("job_type", "main") != "main":
		return false
	var fabrics: Array[String] = []
	for piece in pieces:
		if not piece is Dictionary: return false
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
	for chapter in catalog:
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
	for chapter in catalog:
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
# Accept a candidate catalog so authoring errors can be tested before shipping.
# Existing IDs/version and the persisted counter format remain unchanged.
static func validation_errors(definitions: Array = CHAPTERS) -> Array[String]:
	var errors: Array[String] = []
	var ids: Dictionary = {}
	var unlocked := {"products": [], "garments": [], "recipes": []}
	var previous := ""
	if definitions.is_empty(): errors.append("Empty chapter catalog")
	for index in range(definitions.size()):
		var chapter: Variant = definitions[index]
		if not chapter is Dictionary:
			errors.append("Invalid chapter definition")
			continue
		var id := str(chapter.get("id", ""))
		if id.is_empty() or ids.has(id): errors.append("Invalid chapter id: " + id)
		ids[id] = true
		if chapter.get("order") != index or chapter.get("previous") != previous:
			errors.append("Invalid chapter sequence: " + id)
		previous = id
		for field in ["tr", "en", "theme"]:
			if not chapter.get(field) is String or str(chapter.get(field, "")).strip_edges().is_empty():
				errors.append("Missing chapter text/theme: " + id + ":" + field)
		var job_types: Variant = chapter.get("job_types")
		if job_types != ["main"] and job_types != ["main", SIDE_GOAL_KIND]:
			errors.append("Unsupported required job type: " + id)
		if chapter.get("required_equipment") != []:
			errors.append("Required equipment could block access: " + id)
		var valid_lists := true
		for field in unlocked:
			if not chapter.get(field) is Array:
				errors.append("Invalid access list: " + id + ":" + field)
				valid_lists = false
				continue
			for value in chapter[field]:
				if not value is String or not _valid_unlock(field, str(value)):
					errors.append("Unknown content: " + str(value))
				elif not unlocked[field].has(value): unlocked[field].append(value)
		if not valid_lists: continue
		var witnesses: Array[Dictionary] = []
		for key in unlocked.recipes:
			var recipe: Dictionary = Catalog.variant(key.get_slice(":", 0), key.get_slice(":", 1))
			var ready: bool = unlocked.garments.has(recipe.garment_type)
			for product in [recipe.product_one, recipe.product_two]:
				if not product.is_empty() and not unlocked.products.has(product): ready = false
			if not ready:
				errors.append("Recipe needs locked content: " + key + " in " + id)
				continue
			var garment: Dictionary = Catalog.garment(recipe.garment_type)
			witnesses.append({"recipe": key, "garment": garment.id, "fabric": garment.fabric, "group": garment.group,
				"program": "delicate" if garment.delicate else "normal", "dry_method": garment.dry_method})
		if not chapter.get("objectives") is Array or chapter.objectives.is_empty():
			errors.append("Missing objectives: " + id)
			continue
		var fabrics: Array[String] = []
		for garment_id in unlocked.garments:
			var fabric: String = Catalog.garment(garment_id).fabric
			if not fabrics.has(fabric): fabrics.append(fabric)
		var side_goals := 0
		for objective in chapter.objectives:
			if not objective is Dictionary:
				errors.append("Invalid objective definition: " + id)
				continue
			var goal := str(objective.get("id", ""))
			var count: Variant = objective.get("count")
			if goal.is_empty() or ids.has(goal) or not count is int or int(count) < 1:
				errors.append("Invalid objective id/count: " + goal)
			ids[goal] = true
			for field in ["tr", "en"]:
				if not objective.get(field) is String or str(objective.get(field, "")).strip_edges().is_empty():
					errors.append("Missing objective text: " + goal)
			for field in objective:
				if field not in ["id", "tr", "en", "event", "step", "job_type", "count", "count_policy", "recipe", "garment", "group", "program", "dry_method", "min_fabrics"]:
					errors.append("Unsupported objective filter: " + goal + ":" + str(field))
			var kind: Variant = objective.get("job_type")
			if objective.get("event") != "delivered" or objective.get("step") != "delivery" or objective.get("count_policy") != "distinct_jobs_per_objective":
				errors.append("Unsupported completion contract: " + goal)
			if kind == SIDE_GOAL_KIND:
				side_goals += 1
				if not job_types is Array or not job_types.has(SIDE_GOAL_KIND) or not CustomerOffers.eligible_kinds(index).has(SIDE_GOAL_KIND):
					errors.append("Side goal needs an unlocked customer job: " + goal)
				for filter in ["recipe", "garment", "group", "program", "dry_method", "min_fabrics"]:
					if objective.has(filter):
						errors.append("Main order filter on side goal: " + goal + ":" + filter)
				continue
			if kind != "main":
				errors.append("Unsupported objective job type: " + goal)
				continue
			var needed: Variant = objective.get("min_fabrics", 0)
			if not needed is int or int(needed) < 0 or int(needed) > fabrics.size():
				errors.append("Unreachable fabric count: " + goal)
			var filters: Dictionary = objective.duplicate()
			filters.erase("min_fabrics")
			var possible := false
			for piece in witnesses:
				if matches_objective(filters, [piece]): possible = true
			if not possible: errors.append("No eligible main order for objective: " + goal)
		if side_goals > 1 or (job_types == ["main", SIDE_GOAL_KIND] and side_goals != 1):
			errors.append("Expected one declared side goal: " + id)
		if side_goals > 0 and witnesses.is_empty():
			errors.append("No main basket available for the customer's wash-time offer: " + id)
	return errors

# Explicit developer operation; production events still require real deliveries.
func debug_complete_objective(objective_id: String) -> bool:
	if not OS.is_debug_build():
		return false
	for objective in catalog[current_index()].objectives:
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
