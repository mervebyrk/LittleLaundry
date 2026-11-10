extends SceneTree
const Game = preload("res://scripts/game_state.gd")
const Save = preload("res://scripts/save_data.gd")
const Socks = preload("res://scripts/recovery_sock.gd")
var checks := 0
var failures := 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func wash(game, now: int, duration: int = 60) -> void:
	game.phase = Game.PHASE_WASH
	game.wash_index = game.active_wash_order().size()
	game.wash_queue.jobs.clear()
	game.wash_queue.start_job(game.completed_orders, "white", "normal", now, duration)
func main_snapshot(game) -> Dictionary:
	return {"id":game.order_job_id,"stock":game.stock.duplicate(),"hearts":game.hearts,
		"chapter":game.chapter_summary(),"care":game.order_care.duplicate(true),"quality":game.order_quality}
func _init() -> void:
	var game = Game.new()
	var now := int(Time.get_unix_time_from_system())
	for phase in [Game.PHASE_FEEL,Game.PHASE_FORMULA,Game.PHASE_SORT,Game.PHASE_DRY,Game.PHASE_FOLD,Game.PHASE_DELIVERY]:
		game.phase = phase
		check(not game.recovery_available(now) and not game.start_recovery_job(now), "No sock offer outside wash: " + phase)
	game.phase = Game.PHASE_WASH
	check(not game.start_recovery_job(now), "Wash screen without running machine is insufficient")
	game.wash_queue.start_job(game.completed_orders + 1,"white","normal",now,60)
	check(not game.start_recovery_job(now), "Other order's machine cannot unlock this offer")
	wash(game, now)
	game.coins = 0
	game.hearts = 0
	game.next_life_at = now + 7200
	for product in Game.PRODUCTS: game.stock[product] = 0
	var original := main_snapshot(game)
	check(game.start_recovery_job(now), "Running wash allows material-free job even with zero resources")
	check(not game.start_recovery_job(now), "Pending job cannot be replaced")
	var id: String = game.recovery_job().id
	var correct: String = game.recovery_sock_id()
	var options: Array[String] = game.recovery_sock_options()
	check(options.size() == 3 and options.count(correct) == 1, "One exact matching identity")
	var wrong := options[0] if options[0] != correct else options[1]
	check(not game.match_recovery_sock(id,0,wrong,now) and game.coins == 0, "Wrong choice has no payment or cost")
	check(game.match_recovery_sock(id,0,correct,now), "Correct pair advances")
	check(not game.match_recovery_sock(id,0,correct,now), "Duplicate step rejected")
	var pending: Dictionary = game.recovery_job()
	var restored = Game.new()
	Save.apply_dictionary(restored, JSON.parse_string(JSON.stringify(Save.to_dictionary(game))))
	check(restored.recovery_job() == pending and restored.recovery_sock_options() == game.recovery_sock_options(), "v1 disk-shaped JSON preserves pair and choices")
	game = restored
	game.refresh_time(now + 61)
	check(game.phase == Game.PHASE_DRY and not game.recovery_available(now + 61), "Completed machine resumes main drying")
	check(not game.match_recovery_sock(id,1,game.recovery_sock_id(),now + 61), "Cannot progress after timer ends")
	check(game.recovery_job() == pending and game.coins == 0, "Timer completion preserves unpaid pending job")
	check(not game.start_recovery_job(now + 61), "No restart offer after timer ends")
	wash(game,now + 100)
	for step in range(1,3):
		check(game.match_recovery_sock(id,step,game.recovery_sock_id(),now + 101), "Next wash resumes same task")
	check(game.coins == 5 and game.recovery_job().status == "completed", "Final pair pays five once")
	check(not game.match_recovery_sock(id,2,correct,now + 101) and game.coins == 5, "Late completion callback cannot repay")
	check(main_snapshot(game) == original, "Sock task preserves main work, hearts, stock and chapter")
	Save.apply_dictionary(restored, JSON.parse_string(JSON.stringify(Save.to_dictionary(game))))
	check(restored.coins == 5 and restored.recovery_job().status == "completed", "Earned gold survives reload")
	var seen := {}
	var positions := {}
	for index in range(32):
		game.save_extensions["recovery_sock_job_v1"] = {"version":1,"id":"%032x" % index,"step":index % 3,"status":"active","reward":5}
		var target: String = game.recovery_sock_id()
		var choices: Array[String] = game.recovery_sock_options()
		seen[target] = true
		positions[choices.find(target)] = true
		check(choices.size() == 3 and choices.count(target) == 1 and choices[0] != choices[1] and choices[1] != choices[2] and choices[0] != choices[2], "Deterministic unique choices")
	check(seen.size() == 8 and positions.size() == 3, "Eight socks and all target positions appear")
	var shapes := {}
	var palettes := {}
	var non_color := {}
	for definition in Socks.DEFINITIONS:
		shapes[definition.shape] = true
		palettes[definition.color] = true
		non_color[str(definition.shape) + ":" + str(definition.pattern)] = true
	check(shapes.size() == 3 and palettes.size() == 5 and non_color.size() == Socks.DEFINITIONS.size(), "Variety includes non-color identity, three shapes and five colors")
	game.save_blocked = true
	check(not game.start_recovery_job(now + 101) and not game.match_recovery_sock(game.recovery_job().id,game.recovery_job().step,game.recovery_sock_id(),now + 101), "Protected save blocks mutation")
	print("Wash-only socks: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
