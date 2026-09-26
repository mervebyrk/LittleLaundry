class_name LaundryFoldCloth
extends Control

# Retain UV patches after each fold so a sleeve stays folded on the next step.
var texture: Texture2D
var sequence: Array = []
var completed_folds := 0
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
		var split := _split(pieces, sequence[index])
		pieces = split.still
		for moving in split.moving:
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

func _split(pieces: Array[Dictionary], direction: String) -> Dictionary:
	var bounds: Rect2 = pieces[0].rect
	for piece in pieces:
		bounds = bounds.merge(piece.rect)
	var horizontal := direction in ["left", "right"]
	var from_end := direction in ["left", "up"]
	var fraction := 1.0 / 3.0 if horizontal else 0.5
	var extent := bounds.size.x if horizontal else bounds.size.y
	var origin := bounds.position.x if horizontal else bounds.position.y
	var hinge := origin + extent * ((1.0 - fraction) if from_end else fraction)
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
	var pieces := pieces_after(completed_folds)
	if progress <= 0.0 or completed_folds >= sequence.size():
		for piece in pieces:
			_paint(piece, area)
		return
	var split := _split(pieces, sequence[completed_folds])
	for piece in split.still:
		_paint(piece, area)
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
