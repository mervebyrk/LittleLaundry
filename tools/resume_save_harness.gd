extends "res://scripts/main.gd"
# Test-only path adapter. All game, UI, lifecycle and serialization logic is
# inherited. Preview settings/notifications protect the user's real files.
var test_save_path := ""
var autosave_count := 0
var last_autosave_ok := true
func _save_progress() -> void:
	if game == null or test_save_path.is_empty(): return
	last_autosave_ok = SaveData.save_to_disk(game,test_save_path)
	autosave_count += 1
