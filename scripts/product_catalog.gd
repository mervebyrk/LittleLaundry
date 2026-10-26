class_name ProductCatalog
extends RefCounted

# Stable product definitions shared by gameplay, shelves and presentation.
# IDs, prices and doses remain compatible with existing saves.
const PRODUCTS := {
	"lemon": {"name": "Limon", "price": 8, "doses": 2, "color": Color("#e8c85c")},
	"salt": {"name": "Tuz", "price": 10, "doses": 6, "color": Color("#e8dfd2")},
	"vinegar": {"name": "Sirke", "price": 15, "doses": 5, "color": Color("#e8b477")},
	"baking_soda": {"name": "Karbonat", "price": 15, "doses": 5, "color": Color("#c9d9e7")},
	"talc": {"name": "Talk pudrası", "price": 18, "doses": 5, "color": Color("#e7d7cf")},
	"liquid_soap": {"name": "Sıvı sabun", "price": 20, "doses": 6, "color": Color("#8fc9b5")},
	"alcohol": {"name": "Tıbbi alkol", "price": 25, "doses": 4, "color": Color("#99c4d8")},
	"gall_soap": {"name": "Safra sabunu", "price": 28, "doses": 6, "color": Color("#d4b578")},
	"glycerin": {"name": "Gliserin", "price": 30, "doses": 4, "color": Color("#9dbed8")},
	"oxygen_bleach": {"name": "Oksijenli ağartıcı", "price": 35, "doses": 5, "color": Color("#a9cde1")},
}
