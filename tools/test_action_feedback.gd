extends SceneTree

const FeedbackFx = preload("res://scripts/feedback_fx.gd")
const Settings = preload("res://scripts/app_settings.gd")

class FeedbackProbe extends FeedbackFx:
	var pulses: Array[int] = []
	var supported := true

	func _haptics_available() -> bool:
		return supported

	func _vibrate(milliseconds: int) -> void:
		pulses.append(milliseconds)

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var host := Control.new()
	host.size = Vector2(320, 568)
	root.add_child(host)
	var target := Control.new()
	host.add_child(target)
	var probe := FeedbackProbe.new()
	root.add_child(probe)
	probe.play(true, "light", target, host)
	_expect(probe.pulses == [22] and probe._player.stream == probe._streams.light, "Confirmation uses matching audio and pulse")
	for _repeat in range(5):
		probe.play(true, "light", target, host)
	_expect(probe.pulses.size() == 1, "Repeated events in one frame do not repeat tactile output")

	probe.sound_enabled = false
	_expect(not probe._player.playing, "Muting cuts the currently playing sound")
	await _wait_for_output_gap()
	probe.play(true, "apply", target, host)
	_expect(probe.pulses == [22, 14] and probe._player.stream == probe._streams.light, "Tool contact has its own pulse while audio stays muted")

	probe.sound_enabled = true
	probe.haptics_enabled = false
	probe.reduced_motion = true
	var count := host.get_child_count()
	await _wait_for_output_gap()
	probe.play(true, "celebrate", target, host)
	_expect(probe.pulses.size() == 2 and probe._player.stream == probe._streams.celebrate, "Reduced-motion reward keeps the reward sound with tactile feedback off")
	_expect(host.get_child_count() == count, "Reduced-motion reward omits falling particles")

	await _wait_for_output_gap()
	probe.play(false, "apply", target, host)
	await process_frame
	_expect(probe._player.stream == probe._streams.error and is_zero_approx(target.rotation), "Reduced-motion error uses the error sound without a shake")
	probe.haptics_enabled = true
	probe.supported = false
	probe.sound_enabled = false
	await _wait_for_output_gap()
	probe.play(true, "complete", target, host)
	_expect(probe.pulses.size() == 2 and not probe._player.playing, "An unsupported device with muted sound produces no sensory output")
	probe.reduced_motion = false
	probe.play(true, "celebrate", target, host)
	_expect(host.get_child_count() > count, "Normal visual feedback survives both sensory channels being unavailable")

	var settings := Settings.new()
	settings.path = "user://feedback-test-%d.cfg" % OS.get_process_id()
	settings.sound_enabled = false
	settings.haptics_enabled = true
	settings.reduced_motion = true
	_expect(settings.save_to_disk(), "Feedback preferences can be saved")
	var reopened := Settings.new()
	reopened.path = settings.path
	reopened.load_from_disk()
	_expect(not reopened.sound_enabled and reopened.haptics_enabled and reopened.reduced_motion, "The three preferences round-trip independently")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(settings.path))
	print("Action feedback: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


# The limiter uses the monotonic clock, independent of headless frame speed.
func _wait_for_output_gap() -> void:
	var end := Time.get_ticks_msec() + FeedbackFx.OUTPUT_GAP_MS + 10
	while Time.get_ticks_msec() < end:
		await process_frame

func _expect(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
