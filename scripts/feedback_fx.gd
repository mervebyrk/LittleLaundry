class_name LaundryFeedbackFX
extends Node

const Design = preload("res://scripts/design_tokens.gd")
const SAMPLE_RATE := 22050
const OUTPUT_GAP_MS := 140
# Each tone gives its frequency, duration in seconds and amplitude.
const CUES := {
	"light": {"tone": Vector3(660.0, 0.10, 0.22), "haptic_ms": 22},
	"apply": {"tone": Vector3(455.0, 0.09, 0.24), "haptic_ms": 14},
	"complete": {"tone": Vector3(784.0, 0.14, 0.23), "haptic_ms": 30},
	"celebrate": {"tone": Vector3(990.0, 0.20, 0.24), "haptic_ms": 42},
	"error": {"tone": Vector3(190.0, 0.16, 0.20), "haptic_ms": 65},
}

var sound_enabled := true:
	set(enabled):
		sound_enabled = enabled
		if not enabled and is_instance_valid(_player):
			_player.stop()
var haptics_enabled := true
var reduced_motion := false
var _player: AudioStreamPlayer
var _streams: Dictionary[String, AudioStreamWAV] = {}
var _last_output_ms := -OUTPUT_GAP_MS

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.volume_db = -12.0
	add_child(_player)
	for cue in CUES:
		var tone: Vector3 = CUES[cue].tone
		_streams[cue] = build_tone(tone.x, tone.y, tone.z)

func play(success: bool, intensity: String, target: Control, host: Control) -> void:
	var cue := intensity if success else "error"
	if not CUES.has(cue):
		cue = "light"
	if not reduced_motion:
		_animate_target(target, success)
		if cue == "celebrate":
			_spawn_confetti(host)

	# Only the sensory output is coalesced. The caller still publishes the
	# latest icon, explanation and model result for every accepted action.
	var audible := sound_enabled and is_instance_valid(_player)
	var tactile := haptics_enabled and _haptics_available()
	var now := Time.get_ticks_msec()
	if (not audible and not tactile) or now - _last_output_ms < OUTPUT_GAP_MS:
		return
	_last_output_ms = now
	if audible:
		_player.stream = _streams[cue]
		_player.play()
	if tactile:
		_vibrate(CUES[cue].haptic_ms)

func _haptics_available() -> bool:
	return OS.has_feature("mobile")

func _vibrate(milliseconds: int) -> void:
	Input.vibrate_handheld(milliseconds)

func _animate_target(target: Control, success: bool) -> void:
	if not is_instance_valid(target):
		return
	target.pivot_offset = target.size * 0.5
	target.rotation = 0.0
	target.modulate = Color.WHITE
	var tween := target.create_tween()
	if success:
		target.modulate = Design.SAGE_LIGHT
		tween.tween_property(target, "modulate", Color.WHITE, Design.MOTION_STANDARD)
	else:
		tween.tween_property(target, "rotation", -0.018, Design.MOTION_QUICK * 0.34)
		tween.tween_property(target, "rotation", 0.018, Design.MOTION_QUICK * 0.5)
		tween.tween_property(target, "rotation", 0.0, Design.MOTION_QUICK * 0.34)

func _spawn_confetti(host: Control) -> void:
	if not is_instance_valid(host):
		return
	var colors := [Design.GOLD, Design.RED.lightened(0.12), Design.GREEN.lightened(0.18), Design.WINDOW_SKY.darkened(0.12), Design.HONEY_LIGHT]
	var viewport_size := host.get_viewport_rect().size
	var random := RandomNumberGenerator.new()
	random.seed = 1847
	for index in range(18):
		var piece := ColorRect.new()
		piece.color = colors[index % colors.size()]
		piece.size = Vector2(7, 12)
		piece.position = Vector2(random.randf_range(12.0, maxf(13.0, viewport_size.x - 12.0)), -16.0)
		piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.add_child(piece)
		var destination := piece.position + Vector2(random.randf_range(-45.0, 45.0), random.randf_range(220.0, 410.0))
		var tween := piece.create_tween()
		tween.tween_interval(index * 0.018)
		tween.tween_property(piece, "position", destination, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(piece, "rotation", random.randf_range(-4.0, 4.0), 0.75)
		tween.parallel().tween_property(piece, "modulate:a", 0.0, 0.75)
		tween.tween_callback(piece.queue_free)

static func build_tone(frequency: float, duration: float, volume: float) -> AudioStreamWAV:
	var frame_count := maxi(1, roundi(SAMPLE_RATE * duration))
	var bytes := PackedByteArray()
	bytes.resize(frame_count * 2)
	for frame in range(frame_count):
		var envelope := 1.0 - float(frame) / frame_count
		var sample := sin(TAU * frequency * frame / SAMPLE_RATE) * volume * envelope
		bytes.encode_s16(frame * 2, roundi(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	return stream
