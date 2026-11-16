class_name DropBasket
extends Button

signal garment_dropped(group: String)

var group_id := ""
var expected_payload: Dictionary = {}

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.get("kind", "") == "garment" and (expected_payload.is_empty() or data == expected_payload)

func _drop_data(at_position: Vector2, data: Variant) -> void:
	if _can_drop_data(at_position, data): garment_dropped.emit(group_id)

