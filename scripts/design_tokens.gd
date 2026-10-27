class_name DesignTokens
extends RefCounted

# Little Laundry'nin "Sakin Atölye" görsel dilinin tek kod kaynağı.
# Ekranlar yeni sisteme taşınırken yerel renk ve ölçü tanımları buraya alınır.

const PAPER := Color("#fff9ef")
const CREAM := Color("#f7e9dd")
const INK := Color("#473a3f")
const MUTED := Color("#806d71")
const PLUM := Color("#537d69")
const GREEN_DARK := Color("#365f4e")
const GREEN := Color("#537d69")
const GOLD := Color("#d89d32")
const RED := Color("#c75d53")
const WOOD := Color("#b9784d")

const CANVAS_LAVENDER := Color("#eadde8")
const CANVAS_WARM := Color("#f2e3d8")
const CANVAS_COOL := Color("#deebef")
const FLOOR := Color("#d7aa82")
const FLOOR_EDGE := Color("#ebc7a2")
const WALL_SHADOW := Color("#bca8b8")
const WINDOW_SKY := Color("#cfe4e7")
const FOLIAGE_DARK := Color("#5f8067")
const FOLIAGE := Color("#7f9f7e")
const FOLIAGE_LIGHT := Color("#a7bea0")
const LAMP_GREEN := Color("#526f5b")

const SAGE_LIGHT := Color("#dcebe1")
const ERROR_LIGHT := Color("#f7e0da")
const HONEY_LIGHT := Color("#fbe7b8")
const TILE := Color("#fffdf8")
const TILE_EDGE := Color("#ecdfd2")
const CARD := Color("#f7e9dd")
const BORDER := Color("#ecdfd2")
const FUTURE := Color("#eadcc4")
const TABLE_WOOD := Color("#dcae7e")
const TRAY_WOOD := Color("#a6714b")

const TOUCH_MIN := 48.0
const RADIUS_CONTROL := 16
const RADIUS_CARD := 24
const MOTION_QUICK := 0.14
const MOTION_STANDARD := 0.24
const MOTION_TASK := 0.42
const MOTION_SORT := 0.48
const MOTION_HANG := 0.52
const MOTION_RUB := 0.66
const MOTION_FOLD := 0.68
const MOTION_FOLD_FINISH := 0.96
const MOTION_REJECT := 0.32
const MOTION_AMBIENT_CYCLE := 5.6

static func care_motion_duration(kind: String, finish_stack := false) -> float:
	if kind == "fold":
		return MOTION_FOLD_FINISH if finish_stack else MOTION_FOLD
	match kind:
		"rub":
			return MOTION_RUB
		"hang", "flat":
			return MOTION_HANG
		"sort", "flip":
			return MOTION_SORT
		"reject":
			return MOTION_REJECT
	return MOTION_TASK

# Contrast uses linear-light sRGB, including hover and pressed backgrounds.
static func contrast(a: Color, b: Color) -> float:
	var al := a.srgb_to_linear()
	var bl := b.srgb_to_linear()
	var la := al.r * 0.2126 + al.g * 0.7152 + al.b * 0.0722
	var lb := bl.r * 0.2126 + bl.g * 0.7152 + bl.b * 0.0722
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)

static func readable_ink(background: Color, preferred: Color) -> Color:
	if contrast(background, preferred) >= 4.5:
		return preferred
	if contrast(background, INK) >= 4.5:
		return INK
	return Color.BLACK if contrast(background, Color.BLACK) > contrast(background, Color.WHITE) else Color.WHITE
