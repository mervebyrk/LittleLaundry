class_name LaundryFoldCloth
extends Control

# Retain UV patches after each fold so a sleeve stays folded on the next step.
var texture: Texture2D
var sequence: Array = []
var completed_folds := 0
var shirt_fold_layout := false
var reduced_motion := false
var progress := 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

static func fit_rect(texture_size: Vector2, area: Rect2) -> Rect2:
	var ratio := minf(area.size.x / maxf(1, texture_size.x), area.size.y / maxf(1, texture_size.y))
	var fitted := texture_size * ratio
	return Rect2(area.get_center() - fitted * 0.5, fitted)

func pieces_after(count: int) -> Array[Dictionary]:
	var pieces: Array[Dictionary] = [{"rect": Rect2(0, 0, 1, 1), "uv": Rect2(0, 0, 1, 1), "flip_x": false, "flip_y": false}]
	for index in range(mini(count, sequence.size())):
		var split := _split(pieces, sequence[index], index)
		pieces = split.still
		var moving_pieces: Array = split.moving
		if shirt_fold_layout: moving_pieces.reverse()
		for moving in moving_pieces:
			var folded: Dictionary = moving.duplicate()
			var rect: Rect2 = folded.rect
			if split.horizontal:
				rect.position.x = 2.0 * split.hinge - rect.end.x
				folded.flip_x = not folded.flip_x
			else:
				rect.position.y = 2.0 * split.hinge - rect.end.y
				folded.flip_y = not folded.flip_y
			folded.rect = rect
			pieces.append(folded)
	return pieces

func _split(pieces: Array[Dictionary], direction: String, step: int) -> Dictionary:
	var bounds: Rect2 = pieces[0].rect
	for piece in pieces:
		bounds = bounds.merge(piece.rect)
	var horizontal := direction in ["left", "right"]
	var from_end := direction in ["left", "up"]
	var fraction := 1.0 / 3.0 if horizontal else 0.5
	var extent := bounds.size.x if horizontal else bounds.size.y
	var origin := bounds.position.x if horizontal else bounds.position.y
	var hinge := origin + extent * ((1.0 - fraction) if from_end else fraction)
	if shirt_fold_layout:
		hinge = [0.68, 0.34, 0.54][step]
	var first := bounds
	var second := bounds
	if horizontal:
		first.size.x = hinge - origin
		second.position.x = hinge
		second.size.x = bounds.end.x - hinge
	else:
		first.size.y = hinge - origin
		second.position.y = hinge
		second.size.y = bounds.end.y - hinge
	var still: Array[Dictionary] = []
	var moving: Array[Dictionary] = []
	for piece in pieces:
		var stationary := _crop(piece, first if from_end else second)
		var flap := _crop(piece, second if from_end else first)
		if not stationary.is_empty():
			still.append(stationary)
		if not flap.is_empty():
			moving.append(flap)
	return {"still": still, "moving": moving, "hinge": hinge, "horizontal": horizontal}

func _crop(piece: Dictionary, clip: Rect2) -> Dictionary:
	var original: Rect2 = piece.rect
	var clipped := original.intersection(clip)
	if not clipped.has_area():
		return {}
	var uv: Rect2 = piece.uv
	var start := (clipped.position - original.position) / original.size
	var fraction := clipped.size / original.size
	if piece.flip_x:
		start.x = 1.0 - start.x - fraction.x
	if piece.flip_y:
		start.y = 1.0 - start.y - fraction.y
	return {"rect": clipped, "uv": Rect2(uv.position + start * uv.size, fraction * uv.size), "flip_x": piece.flip_x, "flip_y": piece.flip_y}

func _draw() -> void:
	if texture == null:
		return
	var area := fit_rect(texture.get_size(), Rect2(Vector2.ZERO, size))
	if shirt_fold_layout and (progress >= 1.0 or (reduced_motion and progress >= 0.5)):
		for piece in pieces_after(completed_folds + 1):
			_paint(piece, area)
		return
	var pieces := pieces_after(completed_folds)
	if progress <= 0.0 or completed_folds >= sequence.size() or (shirt_fold_layout and reduced_motion):
		for piece in pieces:
			_paint(piece, area)
		if shirt_fold_layout and completed_folds < sequence.size():
			_draw_crease(area, _split(pieces, sequence[completed_folds], completed_folds))
		return
	var split := _split(pieces, sequence[completed_folds], completed_folds)
	for piece in split.still:
		_paint(piece, area)
	if shirt_fold_layout:
		var moving: Array = split.moving
		if progress >= 0.5: moving.reverse()
		for piece in moving:
			_draw_lifted_patch(piece, area, split)
		return
	var turn := cos(PI * progress)
	for piece in split.moving:
		var transformed: Dictionary = piece.duplicate()
		var rect: Rect2 = piece.rect
		if split.horizontal:
			rect.position.x = split.hinge + (rect.position.x - split.hinge) * turn
			rect.size.x *= turn
		else:
			rect.position.y = split.hinge + (rect.position.y - split.hinge) * turn
			rect.size.y *= turn
		transformed.rect = rect
		_paint(transformed, area, Color.WHITE.darkened(sin(progress * PI) * 0.24))
	draw_set_transform(Vector2.ZERO)

func _paint(piece: Dictionary, area: Rect2, tint := Color.WHITE) -> void:
	var rect: Rect2 = piece.rect
	var position_px := area.position + rect.position * area.size
	var extent := rect.size * area.size
	if absf(extent.x) < 0.01 or absf(extent.y) < 0.01:
		return
	if piece.flip_x:
		position_px.x += extent.x
		extent.x = -extent.x
	if piece.flip_y:
		position_px.y += extent.y
		extent.y = -extent.y
	draw_set_transform(position_px, 0.0, Vector2(signf(extent.x), signf(extent.y)))
	var uv: Rect2 = piece.uv
	draw_texture_rect_region(texture, Rect2(Vector2.ZERO, extent.abs()), Rect2(uv.position * texture.get_size(), uv.size * texture.get_size()), tint)
	draw_set_transform(Vector2.ZERO)

func _draw_crease(area: Rect2, split: Dictionary) -> void:
	var hinge: float = split.hinge
	var first := Vector2(hinge, 0.16) if split.horizontal else Vector2(0.37, hinge)
	var last := Vector2(hinge, 0.88) if split.horizontal else Vector2(0.65, hinge)
	draw_dashed_line(area.position + first * area.size, area.position + last * area.size, Color("#795947"), 2.0, 6.0, true, true)
	var axis := Vector2.RIGHT if split.horizontal else Vector2.DOWN
	var direction := -axis if sequence[completed_folds] in ["left", "up"] else axis
	var center := area.position + (first + last) * 0.5 * area.size
	var tip := center + direction * 6.0
	var side := direction.orthogonal() * 4.0
	var ink := Color("#795947")
	draw_line(center - direction * 14.0, tip, ink, 2.5, true)
	draw_polyline(PackedVector2Array([tip - direction * 6.0 + side, tip, tip - direction * 6.0 - side]), ink, 2.5, true)


func _draw_lifted_patch(piece: Dictionary, area: Rect2, split: Dictionary) -> void:
	var rect: Rect2 = piece.rect
	var uv: Rect2 = piece.uv
	var corners := [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]
	var points := PackedVector2Array()
	var coordinates := PackedVector2Array()
	var angle := PI * progress
	var hinge: float = split.hinge
	for corner: Vector2 in corners:
		var point := rect.position + rect.size * corner
		var offset := (point.x if split.horizontal else point.y) - hinge
		var lift := absf(offset) * sin(angle)
		if split.horizontal:
			point.x = hinge + offset * cos(angle)
			point.y -= lift * 0.62
		else:
			point.y = hinge + offset * cos(angle) - lift * 0.32
			point.x += (point.x - rect.get_center().x) * lift * 0.55
		points.append(area.position + point * area.size)
		var sample := Vector2(1.0 - corner.x if piece.flip_x else corner.x, 1.0 - corner.y if piece.flip_y else corner.y)
		coordinates.append(uv.position + uv.size * sample)
	if absf((points[1] - points[0]).cross(points[3] - points[0])) < 0.2:
		return
	var shadow := PackedVector2Array()
	for point in points:
		shadow.append(point + Vector2(4.0, 10.0) * sin(angle))
	draw_polygon(shadow, PackedColorArray([Color(0.23, 0.13, 0.08, 0.21 * sin(angle))]), coordinates, texture)
	var tint := Color.WHITE.darkened(sin(angle) * 0.14)
	draw_polygon(points, PackedColorArray([tint]), coordinates, texture)
