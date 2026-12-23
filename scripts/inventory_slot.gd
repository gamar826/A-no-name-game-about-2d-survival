extends Control
## Place these in your inventory layout scene. The node's rectangle is the slot.

@export_enum("Hotbar", "Storage", "Craft", "Output") var kind: int = 1
## Which slot of that kind, starting at 0
@export var index: int = 0

func _enter_tree() -> void:
	add_to_group("inventory_slot")
