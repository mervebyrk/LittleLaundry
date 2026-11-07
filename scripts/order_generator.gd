class_name LaundryOrderGenerator
extends RefCounted

# Builds a customer order: which garments are in the basket and which of them
# carry which stain variant. The same seed always builds the same order, so a
# resumed save and a test see identical baskets.

const Catalog = preload("res://scripts/stain_catalog.gd")
const ProgressionRules = preload("res://scripts/progression_rules.gd")

# The three teaching orders are fixed so onboarding stays predictable.
const ONBOARDING := [
	{"garments": ["white_shirt"], "stains": [{"id": "coffee", "variant": "dried", "piece": 0}]},
	{"garments": ["white_shirt", "silk_blouse", "tshirt"], "stains": [{"id": "wine", "variant": "fresh", "piece": 0}]},
	{"garments": ["white_shirt", "silk_blouse", "tshirt", "wool_sweater", "jeans"], "stains": [{"id": "grass", "variant": "denim", "piece": 4}]},
]

# Compatibility entry point for old tools/fixtures; production uses generate_for_chapter.
# seen: "stain:variant" keys the player has met; clean_counts: stain id -> times cleaned.
static func generate(completed_orders: int, seed: int, seen: Array, clean_counts: Dictionary) -> Dictionary:
	var stage := ProgressionRules.stage_for(completed_orders)
	if stage < ONBOARDING.size():
		return ONBOARDING[stage].duplicate(true)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var stained_range: Array = ProgressionRules.stained_range(completed_orders)
	var stain_count := rng.randi_range(int(stained_range[0]), int(stained_range[1]))
	var stain_ids := _pick_stains(stain_count, rng, seen, clean_counts)
	var garments: Array[String] = []
	var stains: Array[Dictionary] = []
	for stain_id in stain_ids:
		var variant_id := _pick_variant(stain_id, stage, rng, seen)
		garments.append(Catalog.variant(stain_id, variant_id).garment_type)
		stains.append({"id": stain_id, "variant": variant_id, "piece": stains.size()})
	var pool := Catalog.garment_ids()
	while garments.size() < ProgressionRules.pieces_for(completed_orders):
		garments.append(pool[rng.randi_range(0, pool.size() - 1)])
	# Shuffle the basket so stained pieces are not always first to be sorted.
	var positions := shuffled(range(garments.size()), rng)
	var basket: Array[String] = []
	for position in positions:
		basket.append(garments[position])
	for entry in stains:
		entry.piece = positions.find(entry.piece)
	return {"garments": basket, "stains": stains}

# Keşif introduces one unseen stain per order; later stages still introduce any
# stain that was skipped, then favor the stains cleaned the fewest times.
static func _pick_stains(count: int, rng: RandomNumberGenerator, seen: Array, clean_counts: Dictionary) -> Array[String]:
	var picked: Array[String] = []
	for entry in Catalog.STAINS:
		if not _stain_seen(entry.id, seen):
			picked.append(entry.id)
			break
	var known: Array[String] = []
	for entry in Catalog.STAINS:
		if _stain_seen(entry.id, seen) and not picked.has(entry.id):
			known.append(entry.id)
	while picked.size() < count and not known.is_empty():
		var total := 0.0
		for stain_id in known:
			total += _weight(stain_id, clean_counts)
		var roll := rng.randf() * total
		var choice: String = known[known.size() - 1]
		for stain_id in known:
			roll -= _weight(stain_id, clean_counts)
			if roll <= 0.0:
				choice = stain_id
				break
		picked.append(choice)
		known.erase(choice)
	return picked

static func _weight(stain_id: String, clean_counts: Dictionary) -> float:
	return 1.0 / (1.0 + float(clean_counts.get(stain_id, 0)))

# A variant the player has not met yet is introduced first; otherwise any
# variant allowed at this stage.
static func _pick_variant(stain_id: String, stage: int, rng: RandomNumberGenerator, seen: Array) -> String:
	var allowed: Array[String] = []
	for option in Catalog.stain(stain_id).variants:
		if int(option.stage) <= stage:
			allowed.append(option.id)
	if allowed.is_empty():
		return Catalog.default_variant(stain_id)
	for variant_id in allowed:
		if not seen.has(Catalog.variant_key(stain_id, variant_id)):
			return variant_id
	return allowed[rng.randi_range(0, allowed.size() - 1)]

static func _stain_seen(stain_id: String, seen: Array) -> bool:
	for key in seen:
		if str(key).begins_with(stain_id + ":"):
			return true
	return false

static func shuffled(items: Array, rng: RandomNumberGenerator) -> Array:
	var result := items.duplicate()
	for index in range(result.size() - 1, 0, -1):
		var other := rng.randi_range(0, index)
		var swap = result[index]
		result[index] = result[other]
		result[other] = swap
	return result

# One shared eligibility boundary for main orders and future store/book consumers.
# Access is independent of current balance/stock: temporary shortages must not
# erase a required objective. The earning/refill route is owned by #5/#8.
static func eligible_content(chapters) -> Dictionary:
	var garments: Array[String] = chapters.available("garments")
	var products: Array[String] = chapters.available("products")
	var recipes: Array[String] = []
	for key in chapters.available("recipes"):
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

# Required content is guaranteed, not probabilistic. Only the filler/known
# practice recipe uses the seed. One stained piece introduces at most one recipe.
static func generate_for_chapter(chapters, seed: int, clean_counts: Dictionary, known_fabrics: Array = [], cleaned_variants: Array = [], free_play: bool = false) -> Dictionary:
	var access := eligible_content(chapters)
	var progress: Dictionary = chapters.summary()
	var target: Dictionary = {}
	for objective in progress.objectives:
		if free_play:
			break
		if objective.completed < objective.required:
			for definition in chapters.CHAPTERS[progress.index].objectives:
				if definition.id == objective.id:
					target = definition
			break
	var candidates: Array[String] = []
	for key in access.recipes:
		var recipe: Dictionary = Catalog.variant(key.get_slice(":", 0), key.get_slice(":", 1))
		var garment: Dictionary = Catalog.garment(recipe.garment_type)
		var piece := {"recipe": key, "garment": garment.id, "group": garment.group,
			"fabric": garment.fabric, "program": "delicate" if garment.delicate else "normal", "dry_method": garment.dry_method}
		var filters := target.duplicate()
		filters.erase("min_fabrics")
		if chapters.matches_objective(filters, [piece]):
			candidates.append(key)
	if candidates.is_empty():
		push_error("No eligible recipe for chapter objective: " + str(target.get("id", "free_play")))
		return {}
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var weights := 0.0
	for key in candidates:
		weights += _weight(key.get_slice(":", 0), clean_counts)
	var roll := rng.randf() * weights
	var chosen: String = candidates.back()
	for key in candidates:
		roll -= _weight(key.get_slice(":", 0), clean_counts)
		if roll <= 0.0:
			chosen = key
			break
	var recipe: Dictionary = Catalog.variant(chosen.get_slice(":", 0), chosen.get_slice(":", 1))
	var garments: Array[String] = [recipe.garment_type]
	var stains: Array[Dictionary] = [{"id": chosen.get_slice(":", 0), "variant": chosen.get_slice(":", 1), "piece": 0}]
	var practice := shuffled(access.recipes, rng)
	var max_stains: int = [1, 1, 1, 1, 2, 3][progress.index]
	for key in practice:
		if stains.size() >= max_stains:
			break
		if key != chosen and cleaned_variants.has(key):
			var extra: Dictionary = Catalog.variant(key.get_slice(":", 0), key.get_slice(":", 1))
			stains.append({"id": key.get_slice(":", 0), "variant": key.get_slice(":", 1), "piece": garments.size()})
			garments.append(extra.garment_type)
	# Clean fillers use already-open garments. Until a fabric is part of the
	# required recipe, it is not introduced as an accidental extra care rule.
	var filler_fabrics: Array = known_fabrics.duplicate()
	if not filler_fabrics.has(Catalog.garment(recipe.garment_type).fabric):
		filler_fabrics.append(Catalog.garment(recipe.garment_type).fabric)
	var min_fabrics := int(target.get("min_fabrics", 1))
	if min_fabrics > 1:
		var fabrics: Array[String] = []
		for garment_id in garments:
			var fabric: String = Catalog.garment(garment_id).fabric
			if not fabrics.has(fabric):
				fabrics.append(fabric)
		for garment_id in access.garments:
			var fabric: String = Catalog.garment(garment_id).fabric
			if not fabrics.has(fabric) and fabrics.size() < min_fabrics:
				garments.append(garment_id)
				fabrics.append(fabric)
		if fabrics.size() < min_fabrics:
			push_error("Not enough eligible fabrics for objective: " + str(target.id))
			return {}
	var pool: Array[String] = []
	for garment_id in access.garments:
		if filler_fabrics.has(Catalog.garment(garment_id).fabric):
			pool.append(garment_id)
	var count: int = maxi([1, 2, 3, 3, 4, 5][progress.index], min_fabrics)
	while garments.size() < count:
		garments.append(pool[rng.randi_range(0, pool.size() - 1)])
	var positions := shuffled(range(garments.size()), rng)
	var basket: Array[String] = []
	for position in positions:
		basket.append(garments[position])
	for entry in stains:
		entry.piece = positions.find(entry.piece)
	return {"garments": basket, "stains": stains,
		"chapter_id": progress.chapter_id, "objective_id": target.get("id", "")}
