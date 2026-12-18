class_name LaundryMainOrderContexts
extends RefCounted

const Data = preload("res://scripts/main_order_context_data.gd")
const Save = preload("res://scripts/save_data.gd")
const Game = preload("res://scripts/game_state.gd")

static func order_ids(game: LaundryGameState) -> Array[String]:
	var result: Array[String] = []
	if not game.order_job_id.is_empty():
		result.append(game.order_job_id)
	var state: Variant = game.save_extensions.get(Data.SAVE_KEY)
	if Data.valid_shape(state, game.order_job_id):
		result.append(state.standby.order.order_job_id)
	return result

# Read-only copy for a caller that needs to show a basket without activating it.
static func order_snapshot(game: LaundryGameState, order_id: String) -> Dictionary:
	if not order_id.is_empty() and order_id == game.order_job_id:
		return Data.project(Save.to_dictionary(game), game.wash_order_key())
	var state: Variant = game.save_extensions.get(Data.SAVE_KEY)
	if Data.valid_shape(state, game.order_job_id) and order_id == state.standby.order.order_job_id:
		return state.standby.duplicate(true)
	return {}

# Explicit creation is the only action here that calls the order generator.
static func add_standby(game: LaundryGameState, expected_active_id: String, seed: int) -> String:
	if not _matches_active(game, expected_active_id) or game.save_extensions.has(Data.SAVE_KEY):
		return ""
	if game.hearts <= 0:
		return ""
	var draft := Game.new(false)
	draft.chapters = game.chapters
	draft.legacy_free_play = game.legacy_free_play
	draft.known_fabrics.assign(game.known_fabrics)
	draft.cleaned_variants.assign(game.cleaned_variants)
	draft.stain_clean_counts = game.stain_clean_counts.duplicate()
	draft.recent_order_percents.assign(game.recent_order_percents)
	draft._start_order(seed)
	if draft.order_job_id.is_empty():
		return ""
	draft._enter_stain()
	var active_key := game.wash_order_key()
	var other_key := active_key + 1
	for load in game.wash_queue.jobs:
		other_key = maxi(other_key, int(load.order_id) + 1)
	var state := {"version": Data.VERSION, "active_wash_key": active_key,
		"standby": Data.project(Save.to_dictionary(draft), other_key)}
	var candidate := Save.to_dictionary(game)
	candidate.version = Save.SAVE_VERSION
	candidate.extensions[Data.SAVE_KEY] = state
	if not Save.valid_snapshot(candidate):
		return ""
	game.save_extensions[Data.SAVE_KEY] = state
	game.changed.emit()
	game.save_requested.emit()
	return draft.order_job_id

# Switching does not start a basket or advance the clock. Reuse the save
# decoder on a detached model, then publish only the restored order fields.
static func activate(game: LaundryGameState, expected_active_id: String, target_id: String) -> bool:
	if not _matches_active(game, expected_active_id):
		return false
	var state: Variant = game.save_extensions.get(Data.SAVE_KEY)
	if not Data.valid_shape(state, expected_active_id) or state.standby.order.order_job_id != target_id:
		return false
	var candidate := Save.to_dictionary(game)
	var previous := Data.project(candidate, int(state.active_wash_key))
	var standby: Dictionary = state.standby
	candidate.merge(standby.order, true)
	Data.use_extensions(candidate.extensions, standby.extensions)
	candidate.extensions[Data.SAVE_KEY] = {"version": Data.VERSION, "active_wash_key": int(standby.wash_key), "standby": previous}
	var restored := Game.new(false)
	restored.chapters = game.chapters
	if not Save.apply_dictionary(restored, candidate, false):
		return false

	for field in Data.ORDER_FIELDS:
		if field != "side_task_recipe_id":
			game.set(field, restored.get(field))
	game.side_task_variant_id = restored.side_task_variant_id
	var restored_order := Data.project(Save.to_dictionary(restored), int(standby.wash_key))
	Data.use_extensions(game.save_extensions, restored_order.extensions)
	game.save_extensions[Data.SAVE_KEY] = candidate.extensions[Data.SAVE_KEY]
	game.feedback = game.tr("Siparişe kaldığın yerden devam et.")
	game.changed.emit()
	game.save_requested.emit()
	return true

static func _matches_active(game: LaundryGameState, expected_active_id: String) -> bool:
	return not game.save_blocked and not expected_active_id.is_empty() and game.order_job_id == expected_active_id
