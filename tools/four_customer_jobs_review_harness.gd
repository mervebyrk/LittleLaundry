extends "res://tools/customer_offer_review_harness.gd"
# Explicit QA basket only. F9 starts another test wash without changing the
# saved offer/job, wallet, supplies or primary order identity.
func next_test_wash() -> void:
	game.phase = "wash"
	game.wash_queue.jobs.clear()
	game.wash_queue.start_job(game.completed_orders,"white","normal",int(Time.get_unix_time_from_system()),900)
	game.save_requested.emit()
	active_view="game"
	_queue_render()
	if recovery_sheet_open and modal_overlay.visible: _open_recovery_job()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F9:
		next_test_wash()
		get_viewport().set_input_as_handled()
	else: super._unhandled_key_input(event)
