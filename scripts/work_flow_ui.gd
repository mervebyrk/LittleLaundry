extends RefCounted

const GROUPS := [["feel", "formula", "prepare", "sort"], ["wash"], ["dry", "fold", "delivery"]]

static func stage(phase: String) -> int:
	for index in range(GROUPS.size()):
		if phase in GROUPS[index]: return index
	return -1

# Store only the contiguous preparation prefix for this exact stain and basket.
static func restore_prepare(game, steps: Array[String]) -> Array[String]:
	var result: Array[String] = []
	var saved = game.save_extensions.get("care_ui_progress_v1", {})
	if not saved is Dictionary or saved.get("version") != 1 or saved.get("job_id") != game.order_job_id or saved.get("stain_index") != game.stain_index:
		return result
	var completed = saved.get("completed", [])
	if not completed is Array: return result
	for index in range(mini(completed.size(), steps.size())):
		if steps[index] == "flip" or completed[index] != steps[index]: break
		result.append(steps[index])
	return result

static func save_prepare(game, completed: Array[String]) -> void:
	game.save_extensions["care_ui_progress_v1"] = {"version": 1, "job_id": game.order_job_id, "stain_index": game.stain_index, "completed": completed.duplicate()}

# Ephemeral, never saved: a rendered choice belongs to this scene and exact step.
static func action_context(ui) -> Dictionary:
	var game = ui.game
	return {
		"owner": ui.get_instance_id(), "generation": ui.action_generation,
		"view": ui.active_view, "job": game.order_job_id, "phase": game.phase,
		"stain": game.stain_index, "step": game.stain_step,
		"repeats": game.stain_action_count, "product": game.selected_product,
		"piece": game.garment_index, "wash": game.wash_index,
		"group": game.selected_wash_group, "dry": game.dry_index,
		"fold": game.fold_index, "fold_step": game.fold_step,
		"mistakes": game.order_mistakes, "prep": ui.prep_done.duplicate(),
		"tests": game.fabric_tests.duplicate(), "probe": ui.feel_test,
		"legacy_variant": game.current_side_stain().get("variant",""),
		"legacy_stain": game.side_task_stain_index, "legacy_step": game.side_task_step, "legacy_repeats": game.side_task_action_count,
	}
