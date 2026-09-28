class_name LaundryFeedbackFX
extends Node

const Design = preload("res://scripts/design_tokens.gd")
const SAMPLE_RATE := 22050

var sound_enabled := true
var haptics_enabled := true
var _player: AudioStreamPlayer
var _success_tone: AudioStreamWAV
var _error_tone: AudioStreamWAV

func _ready() -> void:
	_player = AudioStreamPlayer.new()
	_player.volume_db = -12.0
	add_child(_player)
	_success_tone = build_tone(660.0, 0.10, 0.22)
	_error_tone = build_tone(190.0, 0.16, 0.20)

func play(success: bool, intensity: String, target: Control, host: Control) -> void:
	if sound_enabled and _player != null:
		_player.stream = _success_tone if success else _error_tone
		_player.play()
	if haptics_enabled and OS.has_feature("mobile"):
		Input.vibrate_handheld(22 if success else 65)
	_animate_target(target, success)
	if intensity == "celebrate":
		_spawn_confetti(host)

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
