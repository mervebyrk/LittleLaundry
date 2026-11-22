extends "res://tools/release_review_harness.gd"
# QA only: F8 ends the fixture washer through the production runtime path.
func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F8:
		for job in game.wash_queue.jobs:
			if str(job.status) == "running": job.finishes_at = int(Time.get_unix_time_from_system())
		_on_runtime_tick()
		get_viewport().set_input_as_handled()
