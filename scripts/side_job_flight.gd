extends Node2D

const Design = preload("res://scripts/design_tokens.gd")

var frame_size: Vector2
var _height := 0.0
var _progress := 0.0

func _init(art: Control, extent: Vector2) -> void:
	frame_size = extent
	art.size = extent
	art.position = -extent * 0.5
	add_child(art)

func place(from: Rect2, to: Rect2, progress: float, lift: float, lean: float) -> void:
	_progress = progress
	_height = sin(PI * progress) * lift
	var center := from.get_center().lerp(to.get_center(), progress)
	global_position = center - Vector2(0.0, _height)
	scale = from.size.lerp(to.size, progress) / get_parent().get_global_transform().get_scale().abs() / frame_size
	rotation = sin(TAU * progress) * lean
	queue_redraw()

func _draw() -> void:
	var opacity := lerpf(0.23, 0.10, sin(PI * _progress))
	var position_on_table := Vector2(1, frame_size.y * 0.31) + Vector2(0, _height / maxf(scale.y, 0.05))
	draw_set_transform(position_on_table.rotated(-rotation), -rotation, Vector2(1.0, 0.23))
	draw_circle(Vector2.ZERO, frame_size.x * 0.34, Color(Design.INK, opacity), true, -1.0, true)
