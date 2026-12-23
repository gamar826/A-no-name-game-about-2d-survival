extends Node2D

@export_group("Appearance")
## Size of the cursor box in pixels (8x8 matches your tile size)
@export var cursor_size: Vector2 = Vector2(8, 8)
## Border thickness in pixels
@export var line_width: float = 1.0
## Outline color when the tile is within reach
@export var in_reach_color: Color = Color(1.0, 1.0, 1.0, 0.9)
## Outline color when the tile is too far away
@export var out_of_reach_color: Color = Color(1.0, 0.25, 0.25, 0.45)
## Render order (higher values draw on top of terrain blocks)
@export var draw_z_index: int = 10

var is_in_reach: bool = false
var mining_progress: float = 0.0


func _ready() -> void:
	# Detach transform from player (prevents flipping/scaling bugs) and draw above terrain
	top_level = true
	z_index = draw_z_index


func update_cursor(target_global_pos: Vector2, in_reach: bool) -> void:
	global_position = target_global_pos
	is_in_reach = in_reach
	queue_redraw()


func set_mining_progress(progress: float) -> void:
	var clamped: float = clampf(progress, 0.0, 1.0)
	if not is_equal_approx(mining_progress, clamped):
		mining_progress = clamped
		queue_redraw()


func _draw() -> void:
	var offset: Vector2 = -cursor_size * 0.5

	var color: Color = in_reach_color if is_in_reach else out_of_reach_color
	draw_rect(Rect2(offset, cursor_size), color, false, line_width)
