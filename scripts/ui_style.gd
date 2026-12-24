class_name UIStyle
extends Resource
## Look and layout of the inventory and hotbar. Empty values keep the default look.

@export_group("Panel")
@export var panel_style: StyleBox
@export var panel_padding: float = 10.0
## Minimum panel size in pixels (0 = fit the slots)
@export var panel_min_size: Vector2 = Vector2.ZERO
@export var background_dim: Color = Color(0, 0, 0, 0)
@export var title: String = ""
@export var title_offset: Vector2 = Vector2(8, -6)
@export var title_size: int = 18
@export var title_color: Color = Color.WHITE

@export_group("Slots")
@export var slot_style: StyleBox
@export var selected_style: StyleBox
@export var craft_slot_style: StyleBox
@export var output_slot_style: StyleBox
## Empty space around the icon, as a fraction of the slot
@export_range(0.0, 0.45, 0.01) var icon_padding: float = 0.2
@export var font: Font
@export var font_size: int = 14
@export var font_color: Color = Color.WHITE

@export_group("Section Offsets (in slots)")
@export var craft_offset: Vector2 = Vector2.ZERO
@export var output_offset: Vector2 = Vector2.ZERO
@export var storage_offset: Vector2 = Vector2.ZERO
@export var hotbar_offset: Vector2 = Vector2.ZERO
