extends Node2D

var item: ItemData
var builder: Node2D
var terrain: TileMapLayer
var velocity = Vector2.ZERO
var _travelled = 0.0
var _age = 0.0
var _sprite = Sprite2D.new()

func _ready() -> void:
	z_index = 1
	_sprite.texture = item.get_icon()
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if _sprite.texture != null:
		_sprite.scale = Vector2.ONE * (6.0 * terrain.unit / _sprite.texture.get_width())
	add_child(_sprite)
	if item.can_glow:
		var glow = preload("res://scripts/glow.gd").new()
		glow.item = item
		add_child(glow)

func _physics_process(delta: float) -> void:
	_age += delta
	if _age > 10.0:
		_land(position)
		return
	# past the throw distance it loses speed and falls
	if item.throw_distance > 0.0 and _travelled > item.throw_distance * 8.0 * terrain.unit:
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * terrain.unit * delta)
		velocity.y += 300.0 * terrain.unit * delta
	velocity.y += item.throw_gravity * terrain.unit * delta
	var step = velocity * delta
	var parts = ceili(step.length() / (2.0 * terrain.unit)) + 1
	for i in parts:
		var next = position + step / parts
		if terrain.is_solid_cell(terrain.local_to_map(next)):
			_land(position)
			return
		position = next
	_travelled += step.length()
	if item.throw_spin == 0.0:
		_sprite.rotation = velocity.angle() + deg_to_rad(item.throw_rotation_offset)
	else:
		_sprite.rotation_degrees += item.throw_spin * delta * signf(velocity.x)

func _land(at: Vector2) -> void:
	set_physics_process(false)
	builder.call("land_thrown", self, at)
