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
