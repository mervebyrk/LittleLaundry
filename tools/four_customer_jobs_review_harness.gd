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

# Local QA observation only: visible task time is a proxy, not a human active-
# effort study. Never attach it to production saves or send it to a service.
var _trial: Dictionary = {}
var _last_sample_ms := 0
var _previous_visible := false
func _ready() -> void:
	super._ready()
	game.changed.connect(_observe_trial)

func _on_runtime_tick() -> void:
	super._on_runtime_tick()
	_observe_trial()

func _observe_trial() -> void:
	var now := Time.get_ticks_msec()
	if not _trial.is_empty() and _previous_visible:
		_trial.visible_play_ms += maxi(0,now-_last_sample_ms)
	_last_sample_ms=now
	var offer: Dictionary=game.customer_offer()
	var task: Dictionary=game.recovery_job() if offer.get("kind")=="socks" else game.customer_small_job()
	if not task.is_empty() and task.get("status")=="active" and offer.get("status") in ["accepted","paused"]:
		if _trial.is_empty():
			_trial={"job_id":str(task.id),"kind":str(offer.kind),"started_ms":now,"visible_play_ms":0,"resumed_sample":int(task.step)>0,"initial_step":int(task.step),"sample_scope":"current_process"}
	elif not _trial.is_empty() and task.get("id")==_trial.job_id and task.get("status")=="completed":
		var result: Dictionary=_trial.duplicate(true)
		result["wall_ms"]=maxi(0,now-int(result.started_ms))
		result.erase("started_ms")
		result["reward"]=int(task.reward)
		result["balance_version"]=int(task.balance_version)
		var path := "/tmp/little-laundry-four-jobs-review/observations.json"
		var records: Array=[]
		if FileAccess.file_exists(path):
			var saved: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
			if saved is Array:records=saved
		records.append(result)
		var file:=FileAccess.open(path,FileAccess.WRITE)
		if file!=null:file.store_string(JSON.stringify(records,"\t"))
		_trial={}
	_previous_visible=not _trial.is_empty() and not app_input_suspended and recovery_sheet_open and modal_overlay.visible and game.recovery_available()

func _on_app_backgrounded() -> void:
	_observe_trial()
	super._on_app_backgrounded()
	_previous_visible=false

func _on_app_foregrounded() -> void:
	super._on_app_foregrounded()
	_last_sample_ms=Time.get_ticks_msec()
	_observe_trial()
