extends RefCounted
# A disposable exercise: deliberately has no GameState, wallet or save reference.
const Catalog = preload("res://scripts/stain_catalog.gd")
const Hints = preload("res://scripts/care_hints.gd")
var recipe: Dictionary = {}
var moves: Array[Dictionary] = []
var cursor := 0

static func begin(key: String, eligible: Array):
	if key not in eligible or not Catalog.has_variant(key.get_slice(":",0),key.get_slice(":",1)): return null
	var session = load("res://scripts/notebook_practice.gd").new()
	session.recipe = Catalog.variant(key.get_slice(":",0),key.get_slice(":",1)).duplicate(true)
	for entry in Hints.recipe(session.recipe):
		var count := int(session.recipe.action_repeats) if entry.step == 3 else 1
		for repetition in range(count):
			var move: Dictionary = entry.duplicate()
			move["repetition"] = repetition + 1
			move["count"] = count
			session.moves.append(move)
	return session

func current() -> Dictionary:
	return moves[cursor].duplicate() if cursor < moves.size() else {}

func attempt(kind: String, id: String, expected_cursor: int) -> bool:
	if expected_cursor != cursor or current().is_empty(): return false
	var move := current()
	if kind != move.kind or id != move.id: return false
	cursor += 1
	return true

func completed() -> bool:
	return not moves.is_empty() and cursor == moves.size()
