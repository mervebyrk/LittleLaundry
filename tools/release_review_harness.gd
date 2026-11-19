extends "res://tools/resume_save_harness.gd"
# Interactive review uses a separate progress file and preview preferences.
# Forward real desktop lifecycle events to the production handlers as well.
func _ready() -> void:
	super._ready()
	notifications.enabled = false
	if FileAccess.file_exists(test_save_path):
		SaveData.load_from_disk(game,test_save_path)
		_queue_render()
func _notification(what: int) -> void:
	if not is_node_ready() or game == null or notifications == null: return
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST:
			_on_app_backgrounded()
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			_on_app_foregrounded()
