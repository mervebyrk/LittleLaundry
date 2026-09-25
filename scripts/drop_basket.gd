class_name DropBasket
extends Button

signal garment_dropped(group: String)

var group_id := ""

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.get("kind", "") == "garment"

func _drop_data(_at_position: Vector2, _data: Variant) -> void:
	garment_dropped.emit(group_id)

