class_name LootEntry
extends Resource

## Empty = the broken item itself
@export var item: ItemData
## Use this instead of "item" if Godot says "Recursion detected"
@export_file("*.tres") var item_file: String = ""
@export_range(0.0, 1.0, 0.01) var chance: float = 0.1
@export_range(1, 64) var count: int = 1
