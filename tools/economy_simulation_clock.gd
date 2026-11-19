extends "res://scripts/game_state.gd"
# Test-only clock injection: every implicit/explicit time call remains on one
# monotonic timeline. No gameplay, payment, stock or life rules are overridden.
var simulated_now := 1700000000
func _resolve_time(now: int) -> int:
	return now if now >= 0 else simulated_now
