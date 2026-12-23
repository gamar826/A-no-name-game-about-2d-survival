extends Node2D

var block: BlockData
var terrain: TileMapLayer
var builder: Node2D
var _speed = 0.0

func _ready() -> void:
	z_index = 1
	var sprite = Sprite2D.new()
	sprite.texture = terrain.call("get_block_icon", block)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(sprite)

func _physics_process(delta: float) -> void:
	var cell = terrain.local_to_map(position)
	if not terrain.call("is_cell_loaded", cell):
		return
	_speed = minf(_speed + 400.0 * terrain.unit * delta, 180.0 * terrain.unit)
	position.y += _speed * delta
	cell = terrain.local_to_map(position)
	var below = cell + Vector2i.DOWN
	if position.y < terrain.map_to_local(cell).y:
		return
	if below.y >= terrain.world_height or terrain.is_solid_cell(below):
		if terrain.has_second_layer_cell(cell):
			terrain.destroy_front_cell(cell) # crush plants
		if not terrain.call("place_cell", cell, block):
			builder.call("drop_stack_at", builder.call("_item_for_block", block), position)
		queue_free()
