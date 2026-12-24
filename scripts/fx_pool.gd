extends Node2D
## Draws every built-in particle in one node, so bursts stay cheap.

const MAX_PARTICLES = 500
var unit: float = 1.0
var _list: Array = []
var _images: Dictionary = {}
var _palettes: Dictionary = {}

func _ready() -> void:
	z_index = 3
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_process(false)

## Opaque colours found in a texture or atlas region (cached).
func palette(texture: Texture2D) -> Array:
	if texture == null:
		return [Color(0.8, 0.8, 0.8)]
	var sheet: Texture2D = texture
	var region = Rect2i(Vector2i.ZERO, Vector2i(texture.get_size()))
	if texture is AtlasTexture:
		sheet = texture.atlas
		region = Rect2i(texture.region)
	var key = [sheet.get_rid(), region]
	if not _palettes.has(key):
		if not _images.has(sheet.get_rid()):
			var full: Image = sheet.get_image()
			if full != null and full.is_compressed():
				full.decompress()
			_images[sheet.get_rid()] = full
		var image: Image = _images[sheet.get_rid()]
		var found: Array = []
		if image != null:
			for y in range(region.position.y, mini(region.end.y, image.get_height())):
				for x in range(region.position.x, mini(region.end.x, image.get_width())):
					var c = image.get_pixel(x, y)
					if c.a > 0.5:
						found.append(c)
		if found.is_empty():
			found.append(Color(0.8, 0.8, 0.8))
		_palettes[key] = found
	return _palettes[key]

func emit(settings: ParticleSettings, at: Vector2, source: Texture2D = null) -> void:
	var colors: Array = palette(source)
	for i in settings.amount:
		if _list.size() >= MAX_PARTICLES:
			break
		var angle = deg_to_rad(-90.0 + randf_range(-settings.spread, settings.spread))
		var color: Color = colors[randi() % colors.size()]
		if settings.texture != null or settings.colors != null:
			color = Color.WHITE
		_list.append({
			"pos": at + Vector2.from_angle(randf() * TAU) * randf() * settings.area * unit,
			"vel": Vector2.from_angle(angle) * randf_range(settings.speed_min, settings.speed_max) * unit,
			"gravity": settings.gravity * unit,
			"age": 0.0,
			"life": settings.lifetime * randf_range(0.7, 1.0),
			"size": randf_range(settings.size_min, settings.size_max) * unit * 1.2,
			"color": color,
			"ramp": settings.colors,
			"texture": settings.texture,
		})
	set_process(true)

func _process(delta: float) -> void:
	var i = _list.size() - 1
	while i >= 0:
		var p: Dictionary = _list[i]
		p.age += delta
		if p.age >= p.life:
			_list[i] = _list[_list.size() - 1]
			_list.pop_back()
		else:
			p.vel += p.gravity * delta
			p.pos += p.vel * delta
		i -= 1
	queue_redraw()
	if _list.is_empty():
		set_process(false)

func _draw() -> void:
	for p in _list:
		var t: float = p.age / p.life
		var color: Color = p.ramp.sample(t) if p.ramp != null else p.color
		if p.ramp == null:
			color.a *= clampf((1.0 - t) * 3.0, 0.0, 1.0)
		var rect = Rect2(p.pos - Vector2.ONE * p.size * 0.5, Vector2.ONE * p.size)
		if p.texture != null:
			draw_texture_rect(p.texture, rect, false, color)
		else:
			draw_rect(rect, color)
