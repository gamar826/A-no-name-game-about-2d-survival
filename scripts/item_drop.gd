extends Node2D

var item: ItemData
var used: int = 0
var count: int = 1
var pickup_delay: float = 0.4
var terrain: TileMapLayer
var player: Node2D
var hotbar: Node
var builder: Node
var velocity = Vector2(randf_range(-40.0, 40.0), -120.0)
var _age = 0.0

func _ready() -> void:
	if absf(velocity.x) <= 40.0:
		velocity *= terrain.unit / 2.0
	add_to_group("item_drop")
	z_index = 1 # under the lighting overlay, so drops are shaded too
	var sprite = Sprite2D.new()
	sprite.texture = item.get_icon()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if sprite.texture != null:
		sprite.scale = Vector2.ONE * (5.0 * terrain.unit / maxf(sprite.texture.get_width(), 1.0))
		if item.block == null:
			sprite.scale *= builder.dropped_tool_scale
	add_child(sprite)
	if item.can_glow and item.glow_when_dropped:
		var glow = preload("res://scripts/glow.gd").new()
		glow.item = item
		add_child(glow)

## Thrown by a blast.
func knock(push: Vector2) -> void:
	velocity = push
	pickup_delay = _age + 0.8

func _physics_process(delta: float) -> void:
	var cell = terrain.local_to_map(position)
	var chunk = Vector2i(floori(cell.x / float(terrain.chunk_width)), floori(cell.y / float(terrain.chunk_height)))
	if not terrain.loaded_chunks.has(chunk):
		return # don't fall through unloaded terrain
	_age += delta
	if _age > 300.0:
		builder.spawn_item_fx(item, position)
		queue_free()
		return

	var to_player = terrain.to_local(player.global_position + Vector2(0, 8)) - position
	if _age > pickup_delay and to_player.length() < builder.pickup_range * terrain.unit:
		position = position.move_toward(position + to_player, 140.0 * terrain.unit * delta)
		if to_player.length() < 8.0 * terrain.unit and hotbar.call("add_item", item, used):
			count -= 1
			if count <= 0:
				queue_free()
		return

	velocity.y = minf(velocity.y + 400.0 * terrain.unit * delta, 200.0 * terrain.unit)
	velocity.x = move_toward(velocity.x, 0.0, 40.0 * terrain.unit * delta)
	var next = position + velocity * delta
	if terrain.is_solid_cell(terrain.local_to_map(Vector2(next.x, position.y))):
		next.x = position.x
		velocity.x = 0.0
	if terrain.is_solid_cell(terrain.local_to_map(next + Vector2(0, 3) * terrain.unit)):
		next.y = position.y
		velocity.y = 0.0
	if velocity.y < 0.0 and terrain.is_solid_cell(terrain.local_to_map(next - Vector2(0, 3) * terrain.unit)):
		next.y = position.y
		velocity.y = 0.0
	position = next
