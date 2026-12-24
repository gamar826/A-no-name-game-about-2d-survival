extends Sprite2D
## Soft additive glow. Items with the same settings share one material.

static var _white: ImageTexture
static var _materials: Dictionary = {}
var item: ItemData

func _ready() -> void:
	if _white == null:
		var image = Image.create(8, 8, false, Image.FORMAT_RGBA8)
		image.fill(Color.WHITE)
		_white = ImageTexture.create_from_image(image)
	if not _materials.has(item):
		var glow = ShaderMaterial.new()
		glow.shader = preload("res://shaders/glow.gdshader")
		glow.set_shader_parameter("glow_color", item.glow_color)
		glow.set_shader_parameter("intensity", item.glow_intensity)
		glow.set_shader_parameter("softness", item.glow_softness)
		glow.set_shader_parameter("pulse_speed", item.glow_pulse_speed)
		glow.set_shader_parameter("pulse_amount", item.glow_pulse_amount)
		_materials[item] = glow
	texture = _white
	material = _materials[item]
	z_as_relative = false
	z_index = 3
	_resize()

func _process(_delta: float) -> void:
	_resize()

## Keeps the radius in world pixels whatever the parent's scale is.
func _resize() -> void:
	var parent = get_parent() as Node2D
	if parent != null:
		var s: Vector2 = parent.global_scale.abs()
		scale = Vector2.ONE * (item.glow_radius * 2.0 / 8.0) / Vector2(maxf(s.x, 0.001), maxf(s.y, 0.001))
