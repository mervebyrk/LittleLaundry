class_name LaundryFoldCloth
extends Control

const Design = preload("res://scripts/design_tokens.gd")

# Retain UV patches after each fold so a sleeve stays folded on the next step.
var texture: Texture2D
var cloth_pixels: Image
var sequence: Array = []
var completed_folds := 0
const CREASES := {
	"white_shirt": [0.68, 0.34, 0.54],
	"silk_blouse": [0.67, 0.33, 0.54],
	"tshirt": [0.69, 0.35, 0.53],
	"wool_sweater": [0.67, 0.34, 0.56],
	"jeans": [0.50, 0.53, 0.30],
}
var garment_id := ""
var reduced_motion := false
var progress := 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		queue_redraw()

func _ready() -> void:
	if texture != null:
		cloth_pixels = texture.get_image()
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
		moving_pieces.reverse()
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
	var creases: Array = CREASES.get(garment_id, [])
	if step < creases.size():
		hinge = clampf(creases[step], origin, origin + extent)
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
	return {"still": still, "moving": moving, "hinge": hinge, "horizontal": horizontal, "bounds": bounds}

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
	if progress >= 1.0 or (reduced_motion and progress >= 0.5):
		var folded := pieces_after(completed_folds + 1)
		for piece in folded:
			_paint(piece, area)
		_draw_fold_edges(folded, area, completed_folds + 1)
		return
	var pieces := pieces_after(completed_folds)
	if progress <= 0.0 or completed_folds >= sequence.size() or reduced_motion:
		for piece in pieces:
			_paint(piece, area)
		_draw_fold_edges(pieces, area, completed_folds)
		if completed_folds < sequence.size():
			_draw_crease(area, _split(pieces, sequence[completed_folds], completed_folds))
		return
	var split := _split(pieces, sequence[completed_folds], completed_folds)
	for piece in split.still:
		_paint(piece, area)
	var moving: Array = split.moving
	if progress >= 0.5:
		moving.reverse()
	for piece in moving:
		_draw_lifted_patch(piece, area, split)

func _paint(piece: Dictionary, area: Rect2) -> void:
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
	var tint := Color("#f8ebdb") if piece.flip_x != piece.flip_y else Color.WHITE
	draw_texture_rect_region(texture, Rect2(Vector2.ZERO, extent.abs()), Rect2(uv.position * texture.get_size(), uv.size * texture.get_size()), tint)
	draw_set_transform(Vector2.ZERO)

# A UV patch stops at the crease. Draw the rounded edge only where cloth
# reaches that line, so seams never cross transparent parts of the silhouette.
func _draw_fold_edges(pieces: Array[Dictionary], area: Rect2, folds: int) -> void:
	if folds <= 0 or cloth_pixels == null or cloth_pixels.is_empty():
		return
	var bounds: Rect2 = pieces[0].rect
	for piece in pieces:
		bounds = bounds.merge(piece.rect)
	for step in range(mini(folds, sequence.size())):
		var split := _split(pieces_after(step), sequence[step], step)
		var hinge: float = split.hinge
		var horizontal: bool = split.horizontal
		var low := bounds.position.x if horizontal else bounds.position.y
		var high := bounds.end.x if horizontal else bounds.end.y
		if not (is_equal_approx(hinge, low) or is_equal_approx(hinge, high)):
			continue
		var first := Vector2(hinge, bounds.position.y) if horizontal else Vector2(bounds.position.x, hinge)
		var last := Vector2(hinge, bounds.end.y) if horizontal else Vector2(bounds.end.x, hinge)
		var inward := Vector2.RIGHT if horizontal else Vector2.DOWN
		inward *= 0.008 if is_equal_approx(hinge, low) else -0.008
		var segment := -1
		for sample in range(41):
			var point := first.lerp(last, sample / 40.0)
			var on_cloth := _cloth_covers(pieces, point + inward)
			if on_cloth and segment < 0:
				segment = sample
			if segment >= 0 and (not on_cloth or sample == 40):
				var end := sample if on_cloth else sample - 1
				var start_at := area.position + first.lerp(last, segment / 40.0) * area.size
				var end_at := area.position + first.lerp(last, end / 40.0) * area.size
				draw_line(start_at, end_at, Color(0.31, 0.19, 0.14, 0.49), 1.6, true)
				segment = -1

func _cloth_covers(pieces: Array[Dictionary], point: Vector2) -> bool:
	for piece in pieces:
		var rect: Rect2 = piece.rect
		if not rect.has_point(point):
			continue
		var fraction := (point - rect.position) / rect.size
		if piece.flip_x:
			fraction.x = 1.0 - fraction.x
		if piece.flip_y:
			fraction.y = 1.0 - fraction.y
		var uv: Rect2 = piece.uv
		var at := Vector2i((uv.position + uv.size * fraction) * Vector2(cloth_pixels.get_size() - Vector2i.ONE))
		if cloth_pixels.get_pixelv(at).a > 0.55:
			return true
	return false

func _draw_crease(area: Rect2, split: Dictionary) -> void:
	var hinge: float = split.hinge
	var bounds: Rect2 = split.bounds
	var first := Vector2(hinge, bounds.position.y + bounds.size.y * 0.15) if split.horizontal else Vector2(bounds.position.x + bounds.size.x * 0.15, hinge)
	var last := Vector2(hinge, bounds.end.y - bounds.size.y * 0.12) if split.horizontal else Vector2(bounds.end.x - bounds.size.x * 0.15, hinge)
	if garment_id == "jeans" and not split.horizontal:
		first.x = 0.53
		last.x = 0.74
	draw_dashed_line(area.position + first * area.size, area.position + last * area.size, Color("#795947"), 2.0, 6.0, true, true)
	var axis := Vector2.RIGHT if split.horizontal else Vector2.DOWN
	var direction := -axis if sequence[completed_folds] in ["left", "up"] else axis
	var grip := _swipe_origin(split, direction)
	if grip == Vector2.INF:
		return
	var origin := area.position + grip * area.size
	var crease := area.position + (first + last) * 0.5 * area.size
	var tip := origin + direction * clampf(absf((crease - origin).dot(direction)) + 14.0, 36.0, 70.0)
	var side := direction.orthogonal() * 7.0
	var arrow := PackedVector2Array([tip - direction * 11.0 + side, tip, tip - direction * 11.0 - side])
	draw_line(origin, tip, Design.PAPER, 7.0, true)
	draw_polyline(arrow, Design.PAPER, 7.0, true)
	draw_line(origin, tip, Design.GREEN_DARK, 3.5, true)
	draw_polyline(arrow, Design.GREEN_DARK, 3.5, true)
	draw_circle(origin, 11.0, Design.PAPER, true, -1.0, true)
	draw_circle(origin, 8.0, Design.GREEN_DARK, true, -1.0, true)
	draw_circle(origin, 3.0, Design.PAPER, true, -1.0, true)

# Transparent margins and previous folds change the usable edge. Sample the
# moving cloth only so the grip never sits on a clear texel or a stationary flap.
func _swipe_origin(split: Dictionary, direction: Vector2) -> Vector2:
	var moving: Array = split.moving
	if moving.is_empty() or cloth_pixels == null or cloth_pixels.is_empty():
		return Vector2.INF
	var edge: Rect2 = moving[0].rect
	for piece in moving:
		edge = edge.merge(piece.rect)
	var from_end := direction.x < 0.0 or direction.y < 0.0
	for across in [0.5, 0.36, 0.64, 0.22, 0.78]:
		for inward in [0.26, 0.42, 0.56, 0.72, 0.87]:
			var distance: float = 1.0 - inward if from_end else inward
			var fraction := Vector2(distance, across) if split.horizontal else Vector2(across, distance)
			var sample := edge.position + edge.size * fraction
			if _cloth_covers(moving, sample):
				return sample
	return Vector2.INF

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
	var face := Color("#f8ebdb") if (piece.flip_x != piece.flip_y) != (progress >= 0.5) else Color.WHITE
	var tint := face.darkened(sin(angle) * 0.14)
	draw_polygon(points, PackedColorArray([tint]), coordinates, texture)
