class_name LaundryCareMotion
extends Node

signal finished

const MotionView = preload("res://scripts/care_motion_view.gd")
const Cloth = preload("res://scripts/fold_cloth.gd")
const Design = preload("res://scripts/design_tokens.gd")

var busy := false
var duration_scale := 1.0
var overlay: Control
var source: Control
var _original_modulate := Color.WHITE
var _original_position := Vector2.ZERO
var _tween: Tween
var _kind := ""
var _finish_stack := false
var _stain: CanvasItem
var _stain_from := 1.0
var _stain_to := 1.0

func _ready() -> void:
	add_to_group("care_motion")

func play(kind: String, host: Control, surface: Control, texture: Texture2D, destination := Rect2(), action_id := "", finish_stack := false) -> bool:
	if busy or not is_instance_valid(surface):
		return false
	busy = true
	_kind = kind
	_stain = null
	_finish_stack = finish_stack
	source = surface
	_original_modulate = source.modulate
	_original_position = source.position
	overlay = MotionView.new()
	overlay.name = "CareMotionOverlay"
	overlay.kind = kind
	overlay.texture = texture
	overlay.action_id = action_id
	overlay.finish_stack = finish_stack and not (source is Cloth and source.shirt_fold_layout)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	host.add_child(overlay)
	var area := surface.get_global_rect()
	area.position -= host.global_position
	overlay.source = Cloth.fit_rect(texture.get_size(), area) if texture != null else area
	overlay.destination = destination
	overlay.destination.position -= host.global_position
	if kind in ["sort", "hang", "flat", "flip"]:
		source.modulate.a = 0.0
	var duration := Design.care_motion_duration(kind, finish_stack)
	_tween = create_tween()
	# Dokunsal bakım hareketleri yumuşak, yer değiştiren ağır nesneler ise
	# hızlı başlayıp belirgin biçimde yerleşir.
	if kind in ["sort", "hang", "flat", "flip", "fold"]:
		_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_method(_advance, 0.0, 1.0, maxf(0.01, duration * duration_scale))
	_tween.tween_callback(_finish)
	return true

func fade_stain(layer: CanvasItem, opacity: float) -> void:
	if not busy:
		return
	_stain = layer
	_stain_from = layer.modulate.a
	_stain_to = clampf(opacity, 0.0, 1.0)

func _advance(value: float) -> void:
	if not is_instance_valid(overlay) or not is_instance_valid(source):
		cancel()
		return
	overlay.progress = value
	if is_instance_valid(_stain):
		_stain.modulate.a = lerpf(_stain_from, _stain_to, value)
	if _kind == "reject":
		source.pivot_offset = source.size * 0.5
		source.rotation = sin(value * TAU * 3) * 0.025 * (1.0 - value)
	if _kind == "fold":
		(source as Cloth).progress = minf(1.0, value / 0.78) if _finish_stack else value
		if _finish_stack and value > 0.78 and not (source as Cloth).shirt_fold_layout:
			var t := (value - 0.78) / 0.22
			source.pivot_offset = source.size * 0.5
			source.scale = Vector2.ONE * lerpf(1.0, 0.65, t)
			source.position = _original_position + source.size * Vector2(0.15, 0.32) * t

func cancel() -> void:
	if not busy:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_finish()

func _finish() -> void:
	if not busy:
		return
	if is_instance_valid(source):
		source.modulate = _original_modulate
		source.scale = Vector2.ONE
		source.rotation = 0.0
		source.position = _original_position
	if is_instance_valid(overlay):
		overlay.queue_free()
	overlay = null
	source = null
	_stain = null
	busy = false
	finished.emit()
