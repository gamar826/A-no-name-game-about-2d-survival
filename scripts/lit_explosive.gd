extends Node2D
## A lit explosive: either a placed block or a thrown item.

var item: ItemData
var builder: Node2D
var terrain: TileMapLayer
var fuse: float = 3.0
var velocity = Vector2.ZERO
var placed = false
var _sprite = Sprite2D.new()

func _ready() -> void:
	z_index = 3 # above the darkness so the flashing is visible
	_sprite.texture = item.get_icon()
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)

func _physics_process(delta: float) -> void:
	fuse -= delta
	_sprite.modulate = Color(3, 3, 3) if fmod(fuse, 0.4) < 0.2 else Color.WHITE
	if not placed:
		velocity.y += 400.0 * terrain.unit * delta
		var next = position + velocity * delta
		if terrain.is_solid_cell(terrain.local_to_map(next + Vector2(0, 4) * terrain.unit)):
			position = terrain.map_to_local(terrain.local_to_map(position))
			velocity = Vector2.ZERO
		else:
			position = next
	if fuse <= 0.0:
		queue_free()
		builder.call("explode", self)
