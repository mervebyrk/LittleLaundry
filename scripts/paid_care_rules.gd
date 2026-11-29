extends RefCounted
const Catalog = preload("res://scripts/stain_catalog.gd")
const Lesson = preload("res://scripts/notebook_practice.gd")
# Immutable cost catalogue for newly quoted paid care. Do not rewrite version 1.
const COSTS := {"lemon":[8,2],"salt":[10,6],"vinegar":[15,5],"baking_soda":[15,5],"talc":[18,5],"liquid_soap":[20,6],"alcohol":[25,4],"gall_soap":[28,6],"glycerin":[30,4],"oxygen_bleach":[35,5]}
const STATUSES := ["offered","accepted","declined","cancelled","completed"]
static func integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= 2147483647 and float(value) == floorf(float(value))
static func uuid(value: Variant) -> bool:
	return value is String and value.length() == 32 and value.is_valid_hex_number(false)
static func quote(key: String) -> Dictionary:
	if key.get_slice_count(":") != 2 or not Catalog.has_variant(key.get_slice(":",0),key.get_slice(":",1)): return {}
	var recipe := Catalog.variant(key.get_slice(":",0),key.get_slice(":",1))
	var demand := {}
	var cost := 0.0
	for product in [recipe.product_one,recipe.product_two]:
		if product.is_empty(): continue
		demand[product] = int(demand.get(product,0))+1
		cost += float(COSTS[product][0])/COSTS[product][1]
	var gross := ceili(cost+5.0-0.000000001)
	return {"balance_version":1,"recipe":key,"demand":demand,"cost":cost,"gross":gross,"net":gross-cost}
static func initial() -> Dictionary:
	return {"version":1,"sequence":0,"completed":{},"job":{}}
static func decode(raw: Variant) -> Dictionary:
	if not raw is Dictionary or not integer(raw.get("version")) or raw.version != 1 or not integer(raw.get("sequence")): return {}
	if not raw.get("completed") is Dictionary or not raw.get("job") is Dictionary: return {}
	for id in raw.completed:
		if not uuid(id) or not integer(raw.completed[id]): return {}
	var state: Dictionary = raw.duplicate(true)
	state.version = 1
	state.sequence = int(state.sequence)
	for id in state.completed: state.completed[id] = int(state.completed[id])
	if state.job.is_empty(): return state
	var job: Dictionary = state.job
	if not uuid(job.get("id")) or not uuid(job.get("order_id")) or job.get("status") not in STATUSES: return {}
	if not job.get("customer") is String or job.customer.is_empty() or job.customer.length() > 100: return {}
	if not job.get("recipe") is String or not job.get("consumed") is Dictionary or not integer(job.get("cursor")): return {}
	var expected := quote(job.recipe)
	if expected.is_empty() or job.get("balance_version") != 1 or job.get("gross") != expected.gross: return {}
	var lesson = Lesson.begin(job.recipe,[job.recipe])
	if job.cursor > lesson.moves.size() or (job.status == "completed" and job.cursor != lesson.moves.size()): return {}
	if job.status in ["offered","declined"] and (job.cursor != 0 or not job.consumed.is_empty()): return {}
	if job.status == "accepted" and job.cursor == lesson.moves.size(): return {}
	if job.status == "completed" and int(state.completed.get(job.order_id,0)) < 1: return {}
	var maximum := {}
	for i in range(int(job.cursor)):
		var move: Dictionary = lesson.moves[i]
		if move.kind == "product": maximum[move.id] = int(maximum.get(move.id,0))+1
	for product in job.consumed:
		if not COSTS.has(product) or not integer(job.consumed[product]) or job.consumed[product] > maximum.get(product,0): return {}
		job.consumed[product] = int(job.consumed[product])
	job.cursor = int(job.cursor)
	job.gross = int(job.gross)
	job.balance_version = 1
	return state
static func remaining(job: Dictionary) -> Dictionary:
	var result := {}
	var lesson = Lesson.begin(job.recipe,[job.recipe])
	for i in range(int(job.cursor),lesson.moves.size()):
		var move: Dictionary = lesson.moves[i]
		if move.kind == "product": result[move.id] = int(result.get(move.id,0))+1
	return result
static func consumed_cost(job: Dictionary) -> float:
	var total := 0.0
	for id in job.consumed: total += int(job.consumed[id])*float(COSTS[id][0])/COSTS[id][1]
	return total
