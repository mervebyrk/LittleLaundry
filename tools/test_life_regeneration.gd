extends "res://tools/test_recovery_job.gd"
func _init() -> void:
	var now := int(Time.get_unix_time_from_system())
	var game = Game.new()
	game.hearts = 0
	game.next_life_at = now+1800
	for count in range(1,6):
		check(not game.refresh_time(now+count*1800-1) and game.hearts == count-1,"No early life before interval")
		check(game.refresh_time(now+count*1800) and game.hearts == count,"One life at each thirty-minute boundary")
		check(not game.refresh_time(now+count*1800) and game.hearts == count,"Same tick cannot refill twice")
	check(game.next_life_at == 0 and game.hearts == 5,"All five ready after exactly 150 minutes")
	game.hearts = 0
	game.next_life_at = now+1800
	check(game.refresh_time(now+9000) and game.hearts == 5,"Offline catch-up restores five in 150 minutes")
	game.hearts = 0
	game.next_life_at = now+7200
	check(game.refresh_time(now) and game.next_life_at == now+1800,"Long legacy/shifted deadline capped at one interval")
	check(not game.refresh_time(now+10) and game.next_life_at == now+1800,"Valid countdown never restarts on refresh")
	game.phase = Game.PHASE_DELIVERY
	check(game.refresh_time(now+10) and game.save_extensions.life_wait_delivery_v1 == game.order_job_id,"Persist resume marker only for waiting completed order")
	var loaded = Game.new()
	check(Save.apply_dictionary(loaded,JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))) and loaded.next_life_at == now+1800,"Save keeps current deadline")
	check(loaded.save_extensions.life_wait_delivery_v1 == game.order_job_id,"Disk-shaped resume marker survives load")
	check(loaded.refresh_time(now+1800) and loaded.hearts == 1,"First life available without full refill")
	var gold: int = loaded.coins
	check(loaded.reset(now+1800) and loaded.coins == gold and loaded.hearts == 1,"One regenerated life permits next order without price or full refill")
	print("Life regeneration: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
