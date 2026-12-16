extends SceneTree

const GameState = preload("res://scripts/game_state.gd")
const Save = preload("res://scripts/save_data.gd")

var checks := 0
var failures := 0

func _init() -> void:
	_test_boundaries()
	_test_saved_order()
	print("Partial stain model: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _test_boundaries() -> void:
	for percent in [49, 50, 85, 99, 100]:
		var game := _treated_oil()
		game.stain_progress = percent
		var eligible: bool = percent >= 50 and percent < 100
		_expect(game.can_finish_partial_stain() == eligible, "%d%% eligibility" % percent)
		_expect(game.finish_partial_stain() == eligible, "%d%% finish result" % percent)
		_expect(game.receipt()[0].percent == (percent if eligible else 100), "%d%% garment quality" % percent)
		_expect(game.partial_stain_percent(0) == (percent if eligible else 0), "%d%% recorded result" % percent)
		_expect(game.receipt()[1].percent == 100, "%d%% leaves the other piece untouched" % percent)
	var other := _treated_oil()
	other.order_stains[0].variant = "wool"
	_expect(not other.finish_partial_stain(), "Partial finish applies to one recipe")
	var blocked := _treated_oil()
	blocked.save_blocked = true
	_expect(not blocked.finish_partial_stain(), "Read-only save blocks partial finish")
	var full := _treated_oil()
	_expect(full.perform_stain_action("rub") and full.stain_progress == 100, "Last rub still removes the whole stain")
	_expect(full.order_care.cleaned == [0] and full.partial_stain_percent(0) == 0, "Full completion alone earns full clean credit")
	_expect(full.recipe_success_count("oil:cotton") == 1 and not full.can_finish_partial_stain(), "Full completion records one recipe success")

func _test_saved_order() -> void:
	var game := _treated_oil()
	game.piece_quality[0] = 42
	var stock := game.stock.duplicate()
	var hearts := game.hearts
	var failures_before := game.order_mistakes
	_expect(game.finish_partial_stain(), "Partial finish works after previous quality losses")
	_expect(game.order_percent() == 71 and game.receipt()[0].percent == 42, "Partial finish preserves worse quality")
	_expect(not game.finish_partial_stain() and game.stock == stock and game.hearts == hearts and game.order_mistakes == failures_before, "Second finish neither charges nor mutates the order")
	_expect(game.continue_from_formula() and game.flip_garment(), "Continue past the treated garment")
	_expect(game.stain_index == 1 and game.partial_stain_percent(1) == 0 and game.stain_progress == 0, "Next garment starts with its own untreated stain")
	var data: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))
	var restored := GameState.new()
	_expect(Save.apply_dictionary(restored, data), "Load round-tripped JSON")
	_expect(restored.partial_stain_percent(0) == 85 and restored.receipt()[0].partial_stain and restored.receipt()[0].percent == 42, "Partial appearance and quality survive moving to the next stain and loading")
	_expect(restored.stock == stock and restored.recipe_success_count("oil:cotton") == 0, "Doses and recipe credits round-trip")
	_expect(restored.stain_index == 1 and restored.stain_progress == 0 and not restored.receipt()[1].partial_stain, "Reload leaves the next stain independent")
	data.order_care.partial = {"0": 100, "1": 85, "9": 60}
	_expect(Save.apply_dictionary(restored, data) and restored.order_care.partial.is_empty(), "Discard invalid bounds, unrelated recipes and missing garments")
	data.order_care.erase("partial")
	_expect(Save.apply_dictionary(restored, data) and restored.order_care.partial.is_empty(), "Older saves load without a partial result")

func _treated_oil() -> GameState:
	var game := GameState.new()
	game.set_order(["tshirt", "white_shirt"], [
		{"piece": 0, "id": "oil", "variant": "cotton"},
		{"piece": 1, "id": "coffee", "variant": "dried"},
	])
	game.phase = game.PHASE_FORMULA
	game.stock.talc = 2
	game.toggle_product("talc")
	_expect(game.apply_formula() and game.perform_stain_action("sprinkle"), "First oil dose and sprinkle")
	game.toggle_product("liquid_soap")
	_expect(game.apply_formula() and game.perform_stain_action("rub") and game.stain_progress == 85, "Second oil dose and first rub")
	return game

func _expect(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
