class_name ProductVisualRegistry
extends RefCounted

# Game IDs remain stable: economy, recipes and saves do not depend on art versions.
const PRODUCT_IDS: Array[String] = ["lemon", "salt", "vinegar", "baking_soda", "talc", "liquid_soap", "alcohol", "gall_soap", "glycerin", "oxygen_bleach"]
const MODEL_DIRECTORY := "res://assets/3d/products/"
const ICON_DIRECTORY := "res://assets/art/products_3d/"

static func model_path(id: String) -> String:
	return MODEL_DIRECTORY + id + ".glb" if id in PRODUCT_IDS else ""

static func thumbnail_path(id: String) -> String:
	return ICON_DIRECTORY + id + ".png" if id in PRODUCT_IDS else ""

static func has_runtime_model(id: String) -> bool:
	var path := model_path(id)
	return not path.is_empty() and ResourceLoader.exists(path)
