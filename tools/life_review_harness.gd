extends "res://tools/release_review_harness.gd"
# Isolated QA only: F8 crosses the first deadline, never grants five lives.
func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F8:
		if game.hearts < game.EconomyRules.MAX_LIVES:
			game.next_life_at = int(Time.get_unix_time_from_system())
			_on_runtime_tick()
		get_viewport().set_input_as_handled()
