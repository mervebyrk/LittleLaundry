extends RefCounted

const MAGNIFIER: Texture2D = preload("res://assets/art/paper_laundry/magnifier.webp")
const TABLE: Texture2D = preload("res://assets/art/paper_laundry/table.webp")
const WASHER: Texture2D = preload("res://assets/art/paper_laundry/washer.webp")
const BASKET: Texture2D = preload("res://assets/art/paper_laundry/basket.webp")
const SILK: Texture2D = preload("res://assets/art/paper_laundry/silk.webp")
const TSHIRT: Texture2D = preload("res://assets/art/paper_laundry/tshirt.webp")
const WOOL: Texture2D = preload("res://assets/art/paper_laundry/wool.webp")
const JEANS: Texture2D = preload("res://assets/art/paper_laundry/jeans.webp")
const TOWEL: Texture2D = preload("res://assets/art/paper_laundry/towel.webp")
const FOLDED_SHIRT: Texture2D = preload("res://assets/art/paper_laundry/folded_shirt.webp")
const FOLDED_TOWEL: Texture2D = preload("res://assets/art/paper_laundry/folded_towel.webp")
const FOLDED_DENIM: Texture2D = preload("res://assets/art/paper_laundry/folded_denim.webp")
const SEWING_SPOOL: Texture2D = preload("res://assets/art/paper_laundry/sewing_spool.webp")
const SHIRT: Texture2D = preload("res://assets/art/paper_laundry/shirt.webp")
const COFFEE: Texture2D = preload("res://assets/art/paper_laundry/coffee.webp")
const GLYCERIN: Texture2D = preload("res://assets/art/paper_laundry/glycerin.webp")
const SOAP: Texture2D = preload("res://assets/art/paper_laundry/liquid_soap.webp")
const GESTURE: Texture2D = preload("res://assets/art/paper_laundry/gesture.webp")

const GOLD_COIN: Texture2D = preload("res://assets/art/paper_laundry/gold_coin.webp")

const WORKSHOP_DECOR: Dictionary[String, Texture2D] = {
	"lavender_vase": preload("res://assets/art/paper_laundry/decor_lavender_vase.webp"),
	"gingham_linen": preload("res://assets/art/paper_laundry/decor_gingham_linen.webp"),
	"notions_basket": preload("res://assets/art/paper_laundry/decor_notions_basket.webp"),
}

const POWDERS: Array[String] = ["salt", "talc", "baking_soda", "oxygen_bleach"]
const BRUSH: Texture2D = preload("res://assets/art/paper_laundry/cloth_brush.webp")

const GOLD_PACKS: Dictionary[String, Texture2D] = {
	"gold_250": preload("res://assets/art/paper_laundry/gold_stack.webp"),
	"gold_700": preload("res://assets/art/paper_laundry/gold_bundle.webp"),
}

const PRODUCTS: Dictionary[String, Texture2D] = {
	"lemon": preload("res://assets/art/paper_laundry/lemon.webp"),
	"salt": preload("res://assets/art/paper_laundry/salt.webp"),
	"vinegar": preload("res://assets/art/paper_laundry/vinegar.webp"),
	"baking_soda": preload("res://assets/art/paper_laundry/baking_soda.webp"),
	"talc": preload("res://assets/art/paper_laundry/talc.webp"),
	"liquid_soap": SOAP,
	"alcohol": preload("res://assets/art/paper_laundry/alcohol.webp"),
	"gall_soap": preload("res://assets/art/paper_laundry/gall_soap.webp"),
	"glycerin": GLYCERIN,
	"oxygen_bleach": preload("res://assets/art/paper_laundry/oxygen_bleach.webp"),
}

const BASKETS: Dictionary[String, Texture2D] = {
	"white": BASKET,
	"colored": preload("res://assets/art/paper_laundry/colored_basket.webp"),
	"dark": preload("res://assets/art/paper_laundry/dark_basket.webp"),
}

const STAINS: Dictionary[String, Texture2D] = {
	"coffee": COFFEE,
	"wine": preload("res://assets/art/paper_laundry/stain_wine.webp"),
	"grass": preload("res://assets/art/paper_laundry/stain_grass.webp"),
	"oil": preload("res://assets/art/paper_laundry/stain_oil.webp"),
	"ink": preload("res://assets/art/paper_laundry/stain_ink.webp"),
	"mud": preload("res://assets/art/paper_laundry/stain_mud.webp"),
	"sweat": preload("res://assets/art/paper_laundry/stain_sweat.webp"),
	"rust": preload("res://assets/art/paper_laundry/stain_rust.webp"),
}

# Coordinates point to the printed surface of the illustrated garment.
# The third value sets the stain box as a fraction of the shorter cloth edge.
const STAIN_PLACEMENTS := {
	SHIRT: {
		"coffee": Vector3(0.6375, 0.3425, 0.245),
		"wine": Vector3(0.66, 0.55, 0.29),
		"ink": Vector3(0.36, 0.345, 0.235),
		"sweat": Vector3(0.34, 0.35, 0.26),
		"rust": Vector3(0.70, 0.70, 0.225),
	},
	JEANS: {
		"grass": Vector3(0.64, 0.58, 0.28),
		"mud": Vector3(0.345, 0.73, 0.30),
	},
	TSHIRT: {"oil": Vector3(0.385, 0.54, 0.29)},
	WOOL: {"oil": Vector3(0.62, 0.49, 0.29)},
	SILK: {"ink": Vector3(0.64, 0.39, 0.235)},
}

static func stain_rect(garment: Rect2, garment_texture: Texture2D, stain: Texture2D) -> Rect2:
	var placements: Dictionary = STAIN_PLACEMENTS.get(garment_texture, {})
	var placement: Vector3 = placements.get(STAINS.find_key(stain), Vector3(0.42, 0.56, 0.27))
	var center := garment.position + garment.size * Vector2(placement.x, placement.y)
	var extent := Vector2.ONE * minf(garment.size.x, garment.size.y) * placement.z
	return Rect2(center - extent * 0.5, extent)

static func brush_rect(contact: Vector2, width: float) -> Rect2:
	var extent := BRUSH.get_size() * (width / BRUSH.get_width())
	return Rect2(contact - extent * Vector2(0.43, 0.88), extent)
