extends "res://tools/release_review_harness.gd"
# QA only. These fixtures are not earned deliveries or player shortcuts.
func next_test_wash() -> void:
	game._start_order(1234+game.order_seed%1000)
	game.phase = "wash"
	game.wash_index = game.active_wash_order().size()
	game.selected_wash_group = ""
	game.wash_queue.jobs.clear()
	for group in game.active_wash_order():
		game.wash_queue.start_job(game.completed_orders,group,game.load_program(group),int(Time.get_unix_time_from_system()),600)
	active_view = "game"
	game.save_requested.emit()
	_queue_render()
func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode == KEY_F8:
		for job in game.wash_queue.jobs:
			if job.status == "running": job.finishes_at = int(Time.get_unix_time_from_system())
		_on_runtime_tick()
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_F9:
		next_test_wash()
		_open_paid_care()
		get_viewport().set_input_as_handled()
