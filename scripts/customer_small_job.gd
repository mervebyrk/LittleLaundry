extends RefCounted
# Stateless task definitions. GameState owns availability, persistence and payment.
const KINDS := ["packing", "buttons", "ironing"]
const TOTALS := {"packing":3,"buttons":4,"ironing":3}
const GARMENTS := ["shirt", "trousers", "towel"]

static func total(kind: String) -> int:
	return int(TOTALS.get(kind,0))

static func target(task: Dictionary) -> String:
	if task.is_empty() or task.status != "active": return ""
	match str(task.kind):
		"packing": return GARMENTS[posmod(str(task.id).hash() + int(task.step),3)]
		"buttons": return "four_holes" if int(task.step) == 0 else "point_%d" % int(task.step)
		"ironing": return "zone_%d" % int(task.step)
	return ""

static func options(task: Dictionary) -> Array:
	match str(task.get("kind","")):
		"packing": return GARMENTS.duplicate()
		"buttons": return ["two_holes","four_holes","shank"] if int(task.step) == 0 else ["point_1","point_2","point_3"]
		"ironing": return ["zone_0","zone_1","zone_2"]
	return []
