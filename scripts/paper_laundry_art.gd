extends RefCounted

const TABLE: Texture2D = preload("res://assets/art/paper_laundry/table.webp")
const WASHER: Texture2D = preload("res://assets/art/paper_laundry/washer.webp")
const BASKET: Texture2D = preload("res://assets/art/paper_laundry/basket.webp")
const SILK: Texture2D = preload("res://assets/art/paper_laundry/silk.webp")
const TSHIRT: Texture2D = preload("res://assets/art/paper_laundry/tshirt.webp")
const WOOL: Texture2D = preload("res://assets/art/paper_laundry/wool.webp")
const JEANS: Texture2D = preload("res://assets/art/paper_laundry/jeans.webp")
const SHIRT: Texture2D = preload("res://assets/art/paper_laundry/shirt.webp")
const COFFEE: Texture2D = preload("res://assets/art/paper_laundry/coffee.webp")
const GLYCERIN: Texture2D = preload("res://assets/art/paper_laundry/glycerin.webp")
const SOAP: Texture2D = preload("res://assets/art/paper_laundry/liquid_soap.webp")
const GESTURE: Texture2D = preload("res://assets/art/paper_laundry/gesture.webp")

# The coffee sprite has transparent space around the smaller droplets.
static func stain_rect(garment: Rect2, stain: Texture2D) -> Rect2:
	if stain == COFFEE:
		return Rect2(garment.position + garment.size * Vector2(0.515, 0.22), garment.size * 0.245)
	return Rect2(garment.position + garment.size * Vector2(0.36, 0.40), garment.size * 0.32)
