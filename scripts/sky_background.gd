extends CanvasLayer
## Add a Node to world.tscn and attach this script.

@export_group("Surface Sky")
@export var surface_top: Color = Color("4a86e8")
@export var surface_bottom: Color = Color("c4e4ff")
@export_group("Cave")
@export var cave_top: Color = Color("14121c")
@export var cave_bottom: Color = Color("050408")
## Tiles below the surface where the change begins
@export var cave_start_depth: float = 4.0
## Tiles over which it fades fully
@export var cave_fade_depth: float = 14.0
@export var transition_speed: float = 3.0

@export_group("Parallax")
@export var parallax_layers: Array[ParallaxEntry] = []
## World tile row used as the horizon
@export var horizon_row: int = 48

@export_group("Clouds")
@export var small_clouds: Array[Texture2D] = []
@export var mid_clouds: Array[Texture2D] = []
@export var large_clouds: Array[Texture2D] = []
@export var small_count: int = 8
@export var mid_count: int = 5
@export var large_count: int = 3
## Screen pixels per second for small, mid, large
@export var cloud_speeds: Vector3 = Vector3(6, 10, 16)
@export var cloud_scale: float = 4.0
## Top and bottom of the cloud band, as fractions of screen height
@export var cloud_height: Vector2 = Vector2(0.05, 0.4)
@export var cloud_tint: Color = Color(1, 1, 1, 0.9)

var _view = Control.new()
var _clouds: Array = [] # [texture, size group, x 0..1, y 0..1]
var _cave = 0.0
var _time = 0.0
var _terrain: TileMapLayer

func _ready() -> void:
	layer = -100
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.draw.connect(_draw_sky)
	add_child(_view)
	var sets = [small_clouds, mid_clouds, large_clouds]
	var counts = [small_count, mid_count, large_count]
	for group in 3:
		var textures: Array = sets[group]
		for i in counts[group]:
			if not textures.is_empty():
				_clouds.append([textures.pick_random(), group, (i + randf()) / counts[group], randf()])
	for node in get_parent().find_children("*", "TileMapLayer", true, false) + [get_parent()]:
		if node.has_method("get_column_surface_info"):
			_terrain = node

func _process(delta: float) -> void:
	_time += delta
	var camera = get_viewport().get_camera_2d()
	if camera != null and _terrain != null:
		var cell = _terrain.local_to_map(_terrain.to_local(camera.get_screen_center_position()))
		var surface: int = _terrain.call("get_column_surface_info", cell.x).x
		var target = clampf((cell.y - surface - cave_start_depth) / maxf(cave_fade_depth, 0.1), 0.0, 1.0)
		_cave = lerpf(_cave, target, minf(delta * transition_speed, 1.0))
	_view.queue_redraw()

func _draw_sky() -> void:
	var size = _view.size
	var top = surface_top.lerp(cave_top, _cave)
	var bottom = surface_bottom.lerp(cave_bottom, _cave)
	_view.draw_polygon(
			PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
			PackedColorArray([top, top, bottom, bottom]))

	var camera = get_viewport().get_camera_2d()
	if camera == null:
		return

	for cloud in _clouds:
		var texture: Texture2D = cloud[0]
		var tex_size = texture.get_size() * cloud_scale
		var span = size.x + tex_size.x
		var x = fposmod(cloud[2] * span + _time * cloud_speeds[cloud[1]], span) - tex_size.x
		var y = size.y * lerpf(cloud_height.x, cloud_height.y, cloud[3])
		_view.draw_texture_rect(texture, Rect2(Vector2(x, y), tex_size), false, Color(cloud_tint, cloud_tint.a * (1.0 - _cave)))

	var center = camera.get_screen_center_position()
	var zoom = camera.zoom.x
	var horizon: float = horizon_row * (float(_terrain.get("block_size")) if _terrain != null else 16.0)
	for entry in parallax_layers:
		if entry == null or entry.texture == null:
			continue
		var tint = entry.tint
		if entry.hide_in_caves:
			tint.a *= 1.0 - _cave
		var tex_size = entry.texture.get_size() * entry.scale * zoom
		# the bottom edge of the image rests on the horizon
		var y = size.y * 0.5 + ((horizon - center.y) * entry.scroll_scale.y + entry.offset.y) * zoom - tex_size.y
		var x = (-center.x * entry.scroll_scale.x + entry.offset.x) * zoom
		if not entry.repeat_x:
			_view.draw_texture_rect(entry.texture, Rect2(Vector2(size.x * 0.5 + x, y), tex_size), false, tint)
			continue
		x = fposmod(x, tex_size.x) - tex_size.x
		while x < size.x:
			_view.draw_texture_rect(entry.texture, Rect2(Vector2(x, y), tex_size), false, tint)
			x += tex_size.x
