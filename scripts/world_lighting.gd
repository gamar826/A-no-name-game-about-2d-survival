extends Node2D

var lightmap_texture: ImageTexture
var terrain_texture: ImageTexture
var light_material: ShaderMaterial
var white_texture: ImageTexture
var texture_origin: Vector2 = Vector2.ZERO
var texture_size: Vector2 = Vector2.ZERO

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	light_material = ShaderMaterial.new()
	light_material.shader = load("res://shaders/world_lighting.gdshader") as Shader
	material = light_material
	var white_image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
	white_image.fill(Color.WHITE)
	white_texture = ImageTexture.create_from_image(white_image)

func set_lighting_data(lightmap_image: Image, terrain_image: Image, origin: Vector2, draw_size: Vector2, map_size: Vector2i, ambient: float) -> void:
	if lightmap_image == null or lightmap_image.is_empty() or terrain_image == null or terrain_image.is_empty():
		return
	lightmap_texture = _update_texture(lightmap_texture, lightmap_image)
	terrain_texture = _update_texture(terrain_texture, terrain_image)
	texture_origin = origin
	texture_size = draw_size
	light_material.set_shader_parameter("lightmap_data", lightmap_texture)
	light_material.set_shader_parameter("terrain_data", terrain_texture)
	light_material.set_shader_parameter("map_size", Vector2(map_size))
	light_material.set_shader_parameter("ambient_level", clampf(ambient / 15.0, 0.0, 1.0))
	queue_redraw()

func set_dynamic_lights(lights: Array[Vector4]) -> void:
	if light_material == null or texture_size.x <= 0.0:
		return
	var tile_px = texture_size.x / lightmap_texture.get_width()
	var data = PackedVector4Array()
	data.resize(32)
	for i in mini(lights.size(), 32):
		var at = (Vector2(lights[i].x, lights[i].y) - texture_origin) / tile_px
		data[i] = Vector4(at.x, at.y, lights[i].z, lights[i].w)
	light_material.set_shader_parameter("lights", data)
	light_material.set_shader_parameter("light_count", mini(lights.size(), 32))

func _update_texture(existing: ImageTexture, image: Image) -> ImageTexture:
	if existing != null and existing.get_width() == image.get_width() and existing.get_height() == image.get_height():
		existing.update(image)
		return existing
	return ImageTexture.create_from_image(image)

func _draw() -> void:
	if lightmap_texture == null:
		return
	draw_texture_rect(white_texture, Rect2(texture_origin, texture_size), false)
