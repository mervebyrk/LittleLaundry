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
const SHIRT: Texture2D = preload("res://assets/art/paper_laundry/shirt.webp")
const COFFEE: Texture2D = preload("res://assets/art/paper_laundry/coffee.webp")
const GLYCERIN: Texture2D = preload("res://assets/art/paper_laundry/glycerin.webp")
const SOAP: Texture2D = preload("res://assets/art/paper_laundry/liquid_soap.webp")
const GESTURE: Texture2D = preload("res://assets/art/paper_laundry/gesture.webp")

const GOLD_COIN: Texture2D = preload("res://assets/art/paper_laundry/gold_coin.webp")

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

static func stain_rect(garment: Rect2, garment_texture: Texture2D, stain: Texture2D) -> Rect2:
	# Coffee matches the reference shirt and its separate painted droplets.
	if stain == COFFEE:
		return Rect2(garment.position + garment.size * Vector2(0.515, 0.22), garment.size * 0.245)
	var at := Vector2(0.52, 0.56)
	var extent := garment.size * 0.32
	if garment_texture == JEANS:
		# Position the stain on one leg so its edges never cross the inner seam.
		at = Vector2(0.38, 0.53) if stain == STAINS["mud"] else Vector2(0.62, 0.47)
		extent = garment.size * 0.28
	elif stain == STAINS["sweat"]:
		at = Vector2(0.43, 0.38)
	return Rect2(garment.position + garment.size * at - extent * 0.5, extent)

static func brush_rect(contact: Vector2, width: float) -> Rect2:
	var extent := BRUSH.get_size() * (width / BRUSH.get_width())
	return Rect2(contact - extent * Vector2(0.43, 0.88), extent)
