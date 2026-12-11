extends SceneTree

const Art = preload("res://scripts/paper_laundry_art.gd")
const Catalog = preload("res://scripts/stain_catalog.gd")
const Cloth = preload("res://scripts/fold_cloth.gd")
const GARMENTS := {
	"white_shirt": Art.SHIRT, "silk_blouse": Art.SILK, "tshirt": Art.TSHIRT,
	"wool_sweater": Art.WOOL, "jeans": Art.JEANS,
}

func _initialize() -> void:
	var checked := 0
	var failures := 0
	for area in [Rect2(5, 7, 148, 124), Rect2(17, 11, 202, 246), Rect2(46, 12, 438, 152)]:
		for entry in Catalog.STAINS:
			var stain: Texture2D = Art.STAINS[entry.id]
			for variant in entry.variants:
				var garment: Texture2D = GARMENTS[variant.garment]
				var fitted := Cloth.fit_rect(garment.get_size(), area)
				var spot := Art.stain_rect(fitted, garment, stain)
				checked += 1
				if not _ink_on_cloth(garment, stain, fitted, spot):
					push_error("%s:%s stain crosses its garment at size %s" % [entry.id, variant.id, area.size])
					failures += 1
	print("Stain placement: %d checks, %d failures" % [checked, failures])
	quit(1 if failures else 0)

func _ink_on_cloth(garment: Texture2D, stain: Texture2D, fitted: Rect2, spot: Rect2) -> bool:
	var ink := Cloth.fit_rect(stain.get_size(), spot)
	if not fitted.encloses(ink):
		return false
	var fabric := _resized_image(garment, fitted.size)
	var paint := _resized_image(stain, ink.size)
	var origin := Vector2i(ink.position.round()) - Vector2i(fitted.position.round())
	var weight := 0.0
	var spill := 0.0
	for y in range(paint.get_height()):
		for x in range(paint.get_width()):
			var alpha := paint.get_pixel(x, y).a
			if alpha < 0.08:
				continue
			weight += alpha
			if fabric.get_pixelv(origin + Vector2i(x, y)).a < 0.65:
				spill += alpha
	return weight > 0.0 and spill / weight <= 0.0045

func _resized_image(texture: Texture2D, extent: Vector2) -> Image:
	var copy := texture.get_image()
	if copy.is_compressed():
		copy.decompress()
	copy.convert(Image.FORMAT_RGBA8)
	copy.resize(roundi(extent.x), roundi(extent.y), Image.INTERPOLATE_LANCZOS)
	return copy
