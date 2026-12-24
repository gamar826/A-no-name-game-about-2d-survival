extends TileMapLayer

@export var player: Node2D
## First Layer (non-solid background wall layer: cave walls & tree logs/branches)
@export var first_layer: TileMapLayer
@export var tile_size: int = 8
@export var chunk_width: int = 32
@export var chunk_height: int = 32
@export var world_height: int = 256

@export_group("2D Camera-Aware Chunk Culling")
@export var use_camera_frustum_culling: bool = true
@export var camera_padding_tiles: int = 24
@export var render_distance_x: int = 3
@export var render_distance_y: int = 2
@export_range(1, 5) var unload_buffer_chunks: int = 1

@export_group("Performance Optimization")
@export_range(1, 8) var chunks_generated_per_frame: int = 1
@export_range(1, 16) var chunks_unloaded_per_frame: int = 1
## Automatically ensures first_layer (background walls/logs) has no physics collision
@export var disable_first_layer_collisions: bool = true

@export_group("Tile Lighting")
@export var enable_tile_lighting: bool = true
## BlockData resources with Emits Light enabled are treated as light sources.
@export var light_source_blocks: Array[BlockData] = []
## Add leaves and water BlockData resources here to use attenuation cost 2.
@export var light_translucent_blocks: Array[BlockData] = []
@export_range(0, 15, 1) var ambient_light_level: int = 0
## Lowest sunlight that leaves can dim down to (15 = no shade)
@export_range(1, 15, 1) var canopy_min_light: int = 10
@export_range(1, 15, 1) var sunlight_level: int = 15
## Legacy setting retained so existing scenes keep their serialized property.
@export_range(1, 15, 1) var sunlight_falloff: int = 5

@export_group("Seed & Surface Terrain")
@export var fixed_seed: int = 0
@export var surface_base_y: int = 48
@export var terrain_amplitude: int = 28
@export_range(0.002, 0.1, 0.001) var surface_frequency: float = 0.015
@export_range(1, 6) var surface_octaves: int = 3
@export var min_dirt_depth: int = 8
@export var max_dirt_depth: int = 14

@export_group("Surface Trees (Logs = Layer 1, Leaves = Layer 2)")
@export var enable_trees: bool = true
@export_range(6, 40) var min_tree_spacing: int = 14
@export_range(0.05, 1.0, 0.05) var tree_spawn_chance: float = 0.65
@export_range(6, 30) var min_tree_height: int = 10
@export_range(10, 45) var max_tree_height: int = 22
@export var tree_spawn_safe_radius: int = 6

@export_group("Tree Tile IDs")
## Tree logs & branches are placed on First Layer (non-solid so player can walk past trunks)
var tree_wood_source_id: int = -1
var tile_tree_wood: Vector2i = Vector2i(3, 0)
## Tree leaves are placed on Second Layer (solid so player can land on canopies)
var tree_leaves_source_id: int = -1
var tile_tree_leaves: Vector2i = Vector2i(3, 1)

@export_group("Terraria-Style Caves")
@export var enable_caves: bool = true
@export_range(0.5, 3.0, 0.1) var tunnel_size_multiplier: float = 1.4
@export var cave_start_depth: int = 8
@export_range(0.005, 0.1, 0.001) var tunnel_frequency: float = 0.018
@export_range(0.0, 0.15, 0.002) var tunnel_width: float = 0.045
@export_range(0.005, 0.1, 0.001) var cavern_frequency: float = 0.025
@export_range(0.1, 1.0, 0.01) var cavern_threshold: float = 0.3
@export_range(0.0, 35.0, 0.5) var cave_warp_strength: float = 20.0

@export_group("Surface Cave Entrances")
@export var enable_surface_entrances: bool = true
@export var entrance_spacing: int = 90
@export var entrance_width: int = 6
@export var entrance_depth: int = 28
@export var spawn_safe_radius: int = 16

@export_group("World Boundaries & Bedrock")
@export var limit_world_width: bool = true
@export var world_width_chunks: int = 32
@export var build_edge_walls: bool = true
@export var build_bottom_bedrock: bool = true
@export_range(1, 10) var bottom_bedrock_thickness: int = 3
@export var unbreakable_bedrock: bool = true

@export_group("Second Layer (Solid) & First Layer (Wall) Tile IDs")
@export var override_source_id: int = -1
var grass_source_id: int = -1
var tile_grass: Vector2i = Vector2i(0, 0)
var dirt_source_id: int = -1
var tile_dirt: Vector2i = Vector2i(1, 0)
var stone_source_id: int = -1
var tile_stone: Vector2i = Vector2i(2, 0)
var bedrock_source_id: int = -1
var tile_bedrock: Vector2i = Vector2i(4, 0)

@export_group("First Layer (Background Wall) Settings")
@export var enable_first_layer_walls: bool = true
## Depth below surface grass where underground background walls start (0 = every terrain tile gets a matching First Layer wall)
@export var wall_start_depth: int = 0
var wall_grass_source_id: int = -1
var wall_grass_coords: Vector2i = Vector2i(0, 0)
var wall_dirt_source_id: int = -1
var wall_dirt_coords: Vector2i = Vector2i(1, 0)
var wall_stone_source_id: int = -1
var wall_stone_coords: Vector2i = Vector2i(2, 0)
var wall_bedrock_source_id: int = -1
var wall_bedrock_coords: Vector2i = Vector2i(4, 0)

@export_group("Block Durabilities (Seconds in Survival Mode)")
@export_range(0.05, 60.0, 0.05) var grass_durability: float = 0.35
@export_range(0.05, 60.0, 0.05) var dirt_durability: float = 0.30
@export_range(0.05, 60.0, 0.05) var stone_durability: float = 0.85
@export_range(0.05, 60.0, 0.05) var tree_wood_durability: float = 0.65
@export_range(0.05, 60.0, 0.05) var tree_leaves_durability: float = 0.15
@export_range(0.05, 120.0, 0.05) var bedrock_durability: float = 60.0
## Multiplier applied when mining a First Layer (background wall) tile
@export_range(0.1, 2.0, 0.05) var first_layer_durability_multiplier: float = 0.75
## Fallback durability for any tile not matched above or in underground_blocks
@export_range(0.05, 60.0, 0.05) var default_fallback_durability: float = 0.50

@export_group("Custom Underground Blocks")
@export_range(0.01, 0.5, 0.01) var ore_frequency: float = 0.12
@export var underground_blocks: Array[BlockData] = []

var default_source_id: int = 0
var default_first_source_id: int = 0

var g_src: int = 0
var d_src: int = 0
var s_src: int = 0
var b_src: int = 0
var tw_src: int = 0
var tl_src: int = 0
var tl_first_src: int = 0

var wg_src: int = 0
var wd_src: int = 0
var ws_src: int = 0
var wb_src: int = 0
var cached_ores: Array[Dictionary] = []
@export_group("Core Blocks")
@export var grass_block: BlockData
@export var dirt_block: BlockData
@export var stone_block: BlockData
@export var log_block: BlockData
@export var leaves_block: BlockData
@export var bedrock_block: BlockData
@export_group("Biomes")
@export var sand_block: BlockData
@export var snow_block: BlockData
@export_group("Surface Plants")
@export var short_grass_block: BlockData
@export var tall_grass_block: BlockData
@export_range(0.0, 1.0, 0.01) var short_grass_density: float = 0.3
@export_range(0.0, 1.0, 0.01) var tall_grass_density: float = 0.08
var _plant_materials: Array[ShaderMaterial] = []
@export var biome_frequency: float = 0.004
@export_group("Wind")
@export_range(0.0, 4.0, 0.05) var wind_strength: float = 1.0
@export_range(0.0, 4.0, 0.05) var wind_speed: float = 1.0
@export_range(0.0, 3.0, 0.05) var gust_strength: float = 0.6
## Lets light under platforms in the open (no background wall)
@export var open_air_light: bool = true
var _steps: Array = [] # [position, age] of recent footsteps
var _last_step = Vector2.ZERO
var biome_noise = FastNoiseLite.new()
var saplings: Dictionary = {} # cell -> seconds left
const BLOCK_SOURCE := 10
const ITEM_SOURCE := 11
## Pixel size of one block sprite. 0 = read "tile_size" from blocks_atlas.json
@export var art_tile_size: int = 0
## Size of one block in the world, in pixels. The player sprite is about 24 px tall
@export var block_size: int = 16
var art_tile: int = 16
var unit: float = 2.0 # art pixels per 1/8 of a cell, used to size things in terrain space

## "tile_size" from an atlas JSON, or `fallback`.
func _json_tile_size(path: String, fallback: int) -> int:
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	return int(data.get("tile_size", fallback)) if data is Dictionary else fallback
@export_group("")
var block_registry: Dictionary = {} # tile key -> BlockData
var _drop_cache: Dictionary = {}

var surface_noise = FastNoiseLite.new()
var dirt_noise = FastNoiseLite.new()
var tunnel_noise = FastNoiseLite.new()
var cavern_noise = FastNoiseLite.new()
var entrance_noise = FastNoiseLite.new()
var ore_noise = FastNoiseLite.new()
var world_seed_value: int = 0

var loaded_chunks: Dictionary = {} # Vector2i(chunk_x, chunk_y) -> true
var load_queue: Array[Vector2i] = []
var unload_queue: Array[Vector2i] = []
var chunk_load_active: bool = false
var chunk_unload_active: bool = false

# Cache of generated tree tiles per X-column: world_x -> Dictionary { y: type } (1 = log on layer 1, 2 = leaf on layer 2)
var tree_column_cache: Dictionary = {}
var generated_tree_strips: Dictionary = {}

var column_surface_cache: Dictionary = {} # world_x (int) -> Vector2i(surface_y, dirt_thickness)

var last_vis_rect: Rect2i = Rect2i(999999, 999999, 0, 0)
var last_focus_chunk: Vector2i = Vector2i(999999, 999999)

# Player edits for Second Layer (solid front blocks) and First Layer (non-solid back walls/logs)
var modified_second_layer: Dictionary = {}
var modified_first_layer: Dictionary = {}

var lighting_overlay: Node2D
var lighting_dirty: bool = true
var lighting_update_delay: float = 0.0
const LIGHTING_DEBOUNCE_SECONDS: float = 0.12
var light_source_lookup: Dictionary = {} # packed integer tile key -> emission level
var light_translucent_lookup: Dictionary = {} # packed integer tile key -> true (attenuation cost 2)

var min_chunk_x: int = 0
var max_chunk_x: int = 0
var max_chunk_y: int = 0
var left_edge_tile: int = 0
var right_edge_tile: int = 0

const SAVE_PATH := "user://world_save.dat"

## Adds the atlas tiles to both TileSets, so none have to be set up by hand.
func _install_atlases() -> void:
	# 16 px art on an 8 px world: draw at half size so nothing else changes size
	art_tile = art_tile_size if art_tile_size > 0 else _json_tile_size("res://assets/tilesets/blocks_atlas.json", 16)
	unit = art_tile / 8.0
	tile_size = art_tile
	scale = Vector2.ONE * (float(block_size) / art_tile)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	print("Block sprites: ", art_tile, " px, drawn in ", block_size, " px cells")
	for layer: TileMapLayer in [self, first_layer]:
		if layer == null or layer.tile_set == null or (layer != self and layer.tile_set == tile_set):
			continue
		var ts = layer.tile_set
		ts.tile_size = Vector2i(art_tile, art_tile)
		if ts.get_physics_layers_count() == 0:
			ts.add_physics_layer()
		_add_atlas(ts, BLOCK_SOURCE, "res://assets/tilesets/blocks_atlas.png", layer == self)
		_add_atlas(ts, ITEM_SOURCE, "res://assets/tilesets/items_atlas.png", false)

func _add_atlas(ts: TileSet, id: int, path: String, collide: bool) -> void:
	var texture: Texture2D = load(path)
	if texture == null:
		push_error("Atlas image not found: " + path)
		return
	if ts.has_source(id):
		ts.remove_source(id) # rebuild, in case an older or hand-made source uses this ID
	var source = TileSetAtlasSource.new()
	source.texture = texture
	var px = art_tile if id == BLOCK_SOURCE else _json_tile_size(path.get_basename() + ".json", art_tile)
	source.texture_region_size = Vector2i(px, px)
	ts.add_source(source, id)
	var grid = Vector2i(texture.get_size()) / px
	print("Atlas ", path, " is ", Vector2i(texture.get_size()), " px = ", grid, " tiles")
	for x in grid.x:
		for y in grid.y:
			var coords = Vector2i(x, y)
			source.create_tile(coords)
			if collide and source.has_tile(coords):
				var data = source.get_tile_data(coords, 0)
				data.add_collision_polygon(0)
				data.set_collision_polygon_points(0, 0, PackedVector2Array([Vector2(-4, -4) * unit, Vector2(4, -4) * unit, Vector2(4, 4) * unit, Vector2(-4, 4) * unit]))

## 0 = plains, 1 = desert, 2 = snow
func get_biome(world_x: int) -> int:
	var value = biome_noise.get_noise_1d(float(world_x))
	if value < -0.25 and sand_block != null:
		return 1
	if value > 0.25 and snow_block != null:
		return 2
	return 0

func _update_saplings(delta: float) -> void:
	for cell: Vector2i in saplings.keys():
		var block: BlockData = get_drop_block(cell) if has_second_layer_cell(cell) else null
		if block == null or block.grow_time <= 0.0:
			if loaded_chunks.has(Vector2i(floori(float(cell.x) / chunk_width), floori(float(cell.y) / chunk_height))):
				saplings.erase(cell)
			continue
		saplings[cell] -= delta
		if saplings[cell] <= 0.0:
			saplings.erase(cell)
			_grow_tree(cell)

func _grow_tree(base: Vector2i) -> void:
	if log_block == null or leaves_block == null:
		return
	erase_cell(base)
	modified_second_layer[base] = { "source": -1, "coords": Vector2i(-1, -1) }
	_on_cell_edited(base)
	var height = randi_range(5, 8)
	for i in height:
		var cell = base + Vector2i(0, -i)
		if not has_second_layer_cell(cell):
			if has_first_layer_cell(cell):
				first_layer.erase_cell(cell)
			place_first_layer_cell(cell, log_block)
	var top = base + Vector2i(0, -height)
	for dx in range(-3, 4):
		for dy in range(-2, 3):
			if dx * dx / 10.0 + dy * dy / 5.0 <= 1.0:
				place_cell(top + Vector2i(dx, dy), leaves_block)

func _ready() -> void:
	_install_atlases()
	if tile_set == null or tile_set.get_source_count() == 0:
		push_error("Second Layer (main TileMapLayer) has no TileSet or no Atlas texture added!")
		return
		
	default_source_id = override_source_id if (override_source_id >= 0 and tile_set.has_source(override_source_id)) else tile_set.get_source_id(0)

	# Ensure Second Layer (this node) draws in front of First Layer (z_index = 0 vs -1)
	z_index = 0

	if first_layer != null:
		first_layer.z_index = -1
		if disable_first_layer_collisions:
			first_layer.collision_enabled = false
		if first_layer.tile_set == null:
			first_layer.tile_set = tile_set
		if first_layer.tile_set.get_source_count() > 0:
			default_first_source_id = override_source_id if (override_source_id >= 0 and first_layer.tile_set.has_source(override_source_id)) else first_layer.tile_set.get_source_id(0)

	cache_tile_sources()
	_setup_lighting()
	for block in underground_blocks + light_source_blocks + light_translucent_blocks + [short_grass_block, tall_grass_block, sand_block, snow_block, bedrock_block, grass_block, dirt_block, stone_block, log_block, leaves_block]:
		register_block(block)

	var half_chunks = int(floor(world_width_chunks / 2.0))
	min_chunk_x = -half_chunks
	max_chunk_x = half_chunks - 1
	max_chunk_y = int(ceil(float(world_height) / float(chunk_height))) - 1
	left_edge_tile = min_chunk_x * chunk_width
	right_edge_tile = ((max_chunk_x + 1) * chunk_width) - 1

	var start_seed = fixed_seed if fixed_seed != 0 else randi()
	setup_noise(start_seed)
	await generate_initial_chunks_instant()

func _apply_core_blocks() -> void:
	if bedrock_block != null:
		tile_bedrock = bedrock_block.atlas_coords
		wall_bedrock_coords = bedrock_block.atlas_coords
		bedrock_source_id = bedrock_block.source_id
		wall_bedrock_source_id = bedrock_block.source_id
	if grass_block != null:
		tile_grass = grass_block.atlas_coords
		wall_grass_coords = grass_block.atlas_coords
		grass_source_id = grass_block.source_id
		wall_grass_source_id = grass_block.source_id
	if dirt_block != null:
		tile_dirt = dirt_block.atlas_coords
		wall_dirt_coords = dirt_block.atlas_coords
		dirt_source_id = dirt_block.source_id
		wall_dirt_source_id = dirt_block.source_id
	if stone_block != null:
		tile_stone = stone_block.atlas_coords
		wall_stone_coords = stone_block.atlas_coords
		stone_source_id = stone_block.source_id
		wall_stone_source_id = stone_block.source_id
	if log_block != null:
		tile_tree_wood = log_block.atlas_coords
		tree_wood_source_id = log_block.source_id
	if leaves_block != null:
		tile_tree_leaves = leaves_block.atlas_coords
		tree_leaves_source_id = leaves_block.source_id

func cache_tile_sources() -> void:
	_apply_core_blocks()
	var first_set = first_layer.tile_set if first_layer != null else tile_set

	# Second Layer (Solid) sources
	g_src = resolve_source(grass_source_id, default_source_id, tile_set)
	d_src = resolve_source(dirt_source_id, default_source_id, tile_set)
	s_src = resolve_source(stone_source_id, default_source_id, tile_set)
	b_src = resolve_source(bedrock_source_id, default_source_id, tile_set)
	tl_src = resolve_source(tree_leaves_source_id, default_source_id, tile_set)
	tl_first_src = resolve_source(tree_leaves_source_id, default_first_source_id, first_set)

	# First Layer (Non-solid walls & tree logs) sources
	tw_src = resolve_source(tree_wood_source_id, default_first_source_id, first_set)
	wg_src = resolve_source(wall_grass_source_id, default_first_source_id, first_set)
	wd_src = resolve_source(wall_dirt_source_id, default_first_source_id, first_set)
	ws_src = resolve_source(wall_stone_source_id, default_first_source_id, first_set)
	wb_src = resolve_source(wall_bedrock_source_id, default_first_source_id, first_set)

	# Nothing is generated for a core block that is not assigned
	if grass_block == null:
		g_src = -1
		wg_src = -1
	if dirt_block == null:
		d_src = -1
		wd_src = -1
	if stone_block == null:
		s_src = -1
		ws_src = -1
	if log_block == null:
		tw_src = -1
	if leaves_block == null:
		tl_src = -1
		tl_first_src = -1
	if bedrock_block == null:
		b_src = -1
		wb_src = -1

	cached_ores.clear()
	for block in underground_blocks:
		if block != null:
			cached_ores.append({
				"min_depth": block.min_depth,
				"max_depth": block.max_depth,
				"threshold": block.spawn_threshold,
				"offset": block.noise_offset,
				"durability": block.durability,
				"source": resolve_source(block.source_id, default_source_id, tile_set),
				"first_source": resolve_source(block.source_id, default_first_source_id, first_set),
				"coords": block.atlas_coords
			})

## Makes a BlockData's durability and drop known to the world.
func _apply_sway(block: BlockData) -> void:
	var sway_material = ShaderMaterial.new()
	sway_material.shader = preload("res://shaders/leaf_sway.gdshader")
	sway_material.set_shader_parameter("strength", block.sway_strength * unit * wind_strength)
	sway_material.set_shader_parameter("speed", block.sway_speed * wind_speed)
	sway_material.set_shader_parameter("gust_strength", gust_strength)
	for layer: TileMapLayer in [self, first_layer]:
		if layer == null:
			continue
		var fallback = default_source_id if layer == self else default_first_source_id
		var source = layer.tile_set.get_source(resolve_source(block.source_id, fallback, layer.tile_set)) as TileSetAtlasSource
		if source != null and source.has_tile(block.atlas_coords):
			source.get_tile_data(block.atlas_coords, 0).material = sway_material

## Bends grass around the player and leaves a wobble behind.
func _update_plants(delta: float) -> void:
	if player == null or _plant_materials.is_empty():
		return
	var feet: Vector2 = player.global_position + Vector2(0, 18.0 - block_size * 0.5)
	if feet.distance_to(_last_step) > block_size * 0.4:
		_last_step = feet
		_steps.push_front([feet, 0.0])
		if _steps.size() > 8:
			_steps.pop_back()
	var data = PackedVector4Array()
	data.resize(8)
	for i in _steps.size():
		_steps[i][1] += delta
		var fade = 1.0 if _steps[i][1] < 2.0 else 0.0
		data[i] = Vector4(_steps[i][0].x, _steps[i][0].y, _steps[i][1], fade)
	for plant_material in _plant_materials:
		plant_material.set_shader_parameter("player_world", feet)
		plant_material.set_shader_parameter("steps", data)

func _apply_plant(block: BlockData) -> void:
	var source = tile_set.get_source(resolve_source(block.source_id, default_source_id, tile_set)) as TileSetAtlasSource
	var data = source.get_tile_data(block.atlas_coords, 0)
	var sway_material = ShaderMaterial.new()
	sway_material.shader = preload("res://shaders/plant_sway.gdshader")
	sway_material.set_shader_parameter("strength", block.sway_strength * art_tile / 16.0 * wind_strength)
	sway_material.set_shader_parameter("gust_strength", gust_strength)
	sway_material.set_shader_parameter("speed", block.sway_speed * wind_speed)
	sway_material.set_shader_parameter("bend_strength", block.bend_strength * art_tile / 16.0)
	sway_material.set_shader_parameter("tile_px", float(art_tile))
	sway_material.set_shader_parameter("bend_radius", block.bend_radius * block_size / 8.0)
	sway_material.set_shader_parameter("block_size", float(block_size))
	data.material = sway_material
	_plant_materials.append(sway_material)

## True for blocks that items and falling blocks rest on.
func is_solid_cell(cell: Vector2i) -> bool:
	if not has_second_layer_cell(cell):
		return false
	var block = get_drop_block(cell)
	return block == null or block.solid

func _generate_plants(chunk: Vector2i) -> void:
	var rng = RandomNumberGenerator.new()
	for x in range(chunk.x * chunk_width, (chunk.x + 1) * chunk_width):
		var surface = get_column_surface_info(x).x
		var cell = Vector2i(x, surface - 1)
		if floori(float(cell.y) / chunk_height) != chunk.y or get_biome(x) != 0:
			continue
		if limit_world_width and (x <= left_edge_tile or x >= right_edge_tile):
			continue
		if has_second_layer_cell(cell) or modified_second_layer.has(cell) or modified_second_layer.has(cell + Vector2i.DOWN):
			continue
		if is_surface_entrance_air(x, surface, 0):
			continue
		rng.seed = hash(Vector2i(x, world_seed_value))
		var roll = rng.randf()
		var plant: BlockData = null
		if roll < tall_grass_density:
			plant = tall_grass_block
		elif roll < tall_grass_density + short_grass_density:
			plant = short_grass_block
		if plant != null:
			set_cell(cell, resolve_source(plant.source_id, default_source_id, tile_set), plant.atlas_coords)

func register_block(block: BlockData) -> void:
	if block == null:
		return
	var front_id = resolve_source(block.source_id, default_source_id, tile_set)
	var atlas_source = tile_set.get_source(front_id) as TileSetAtlasSource
	if atlas_source == null or not atlas_source.has_tile(block.atlas_coords):
		push_error("%s points to tile %s in source %d, which does not exist. Check source_id and atlas_coords." % [block.resource_path, block.atlas_coords, front_id])
		return
	if block.is_plant:
		block.solid = false
		_apply_plant(block)
	if block.is_leaves:
		_apply_sway(block)
	block_registry[_light_key(front_id, block.atlas_coords)] = block
	if not block.solid:
		var front = tile_set.get_source(front_id) as TileSetAtlasSource
		front.get_tile_data(block.atlas_coords, 0).set_collision_polygons_count(0, 0)
		light_translucent_lookup[_light_key(front_id, block.atlas_coords)] = true
	if first_layer != null:
		block_registry[_light_key(resolve_source(block.source_id, default_first_source_id, first_layer.tile_set), block.atlas_coords)] = block
	if block.emits_light:
		var keys = [_light_key(resolve_source(block.source_id, default_source_id, tile_set), block.atlas_coords)]
		if first_layer != null:
			keys.append(_light_key(resolve_source(block.source_id, default_first_source_id, first_layer.tile_set), block.atlas_coords))
		for key in keys:
			light_source_lookup[key] = block.light_strength
			light_translucent_lookup[key] = true
		chunk_light_cache.clear()
		request_lighting_update()

## 1 = pickaxe, 2 = axe, 3 = shovel (matches ItemData.Tool)
func get_preferred_tool(cell: Vector2i) -> int:
	var block = get_drop_block(cell)
	if block == null:
		return 0
	if block.preferred_tool != 0:
		return block.preferred_tool
	var atlas = block.atlas_coords
	if atlas == tile_stone:
		return 1
	if atlas == tile_tree_wood:
		return 2
	if atlas == tile_dirt or atlas == tile_grass:
		return 3
	return 0

## The item you get for breaking the top tile at `cell`.
func get_drop_block(cell: Vector2i) -> BlockData:
	var layer: TileMapLayer = self if has_second_layer_cell(cell) else first_layer
	if layer == null or layer.get_cell_source_id(cell) == -1:
		return null
	var source = layer.get_cell_source_id(cell)
	var atlas = layer.get_cell_atlas_coords(cell)
	var key = _light_key(source, atlas)
	if block_registry.has(key):
		return block_registry[key]
	# Built-in tiles: -1 means "use each layer's default source"
	var default_id = default_source_id if layer == self else default_first_source_id
	var id = -1 if source == default_id else source
	var drop_key = _light_key(id, atlas)
	if not _drop_cache.has(drop_key):
		var block = BlockData.new()
		block.source_id = id
		block.atlas_coords = atlas
		_drop_cache[drop_key] = block
	return _drop_cache[drop_key]

func get_block_icon(block: BlockData) -> AtlasTexture:
	var source = tile_set.get_source(resolve_source(block.source_id, default_source_id, tile_set)) as TileSetAtlasSource
	if source == null or not source.has_tile(block.atlas_coords):
		return null
	var icon = AtlasTexture.new()
	icon.atlas = source.texture
	icon.region = source.get_tile_texture_region(block.atlas_coords)
	return icon

func resolve_source(custom_id: int, fallback_id: int, target_set: TileSet) -> int:
	if custom_id >= 0 and target_set != null and target_set.has_source(custom_id):
		return custom_id
	return fallback_id


func _setup_lighting() -> void:
	light_source_lookup.clear()
	light_translucent_lookup.clear()
	for block in light_source_blocks:
		if block == null:
			continue
		var resolved = resolve_source(block.source_id, default_source_id, tile_set)
		light_source_lookup[_light_key(resolved, block.atlas_coords)] = clampi(block.light_strength, 1, 15)
		if first_layer != null:
			var back_resolved = resolve_source(block.source_id, default_first_source_id, first_layer.tile_set)
			light_source_lookup[_light_key(back_resolved, block.atlas_coords)] = clampi(block.light_strength, 1, 15)
	for block in light_translucent_blocks:
		if block == null:
			continue
		var resolved = resolve_source(block.source_id, default_source_id, tile_set)
		light_translucent_lookup[_light_key(resolved, block.atlas_coords)] = true
		if first_layer != null:
			var back_resolved = resolve_source(block.source_id, default_first_source_id, first_layer.tile_set)
			light_translucent_lookup[_light_key(back_resolved, block.atlas_coords)] = true

	# Built-in generated leaves are translucent even if not listed manually.
	var leaf_source = resolve_source(tree_leaves_source_id, default_source_id, tile_set)
	light_translucent_lookup[_light_key(leaf_source, tile_tree_leaves)] = true

	if not enable_tile_lighting:
		return
	lighting_overlay = Node2D.new()
	lighting_overlay.name = "TileLightingOverlay"
	lighting_overlay.set_script(load("res://scripts/world_lighting.gd"))
	lighting_overlay.z_index = 2
	lighting_overlay.y_sort_enabled = false
	lighting_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(lighting_overlay)
	lighting_dirty = true

func _light_key(source: int, atlas: Vector2i) -> int:
	return (int(source) << 32) | ((atlas.x & 0xFFFF) << 16) | (atlas.y & 0xFFFF)

func request_lighting_update() -> void:
	if enable_tile_lighting:
		lighting_dirty = true
		lighting_update_delay = LIGHTING_DEBOUNCE_SECONDS

# Per-chunk copy of what lighting needs, so an edit only re-reads one cell.
var chunk_light_cache: Dictionary = {} # Vector2i -> [PackedByteArray kind, PackedByteArray emit]
var _light_task_id: int = -1
var _light_result: Dictionary = {}
const LIGHT_AIR := 0
const LIGHT_SOLID := 1
const LIGHT_LEAF := 2
const LIGHT_UNLOADED := 255

## Returns Vector2i(kind, emission) for one cell.
func _light_cell(cell: Vector2i) -> Vector3i:
	var kind = LIGHT_AIR
	var emit = 0
	var wall = 0
	var source = get_cell_source_id(cell)
	if source != -1:
		var key = _light_key(source, get_cell_atlas_coords(cell))
		kind = LIGHT_LEAF if light_translucent_lookup.has(key) else LIGHT_SOLID
		emit = light_source_lookup.get(key, 0)
	if first_layer != null:
		var back = first_layer.get_cell_source_id(cell)
		if back != -1:
			wall = 1
			emit = maxi(emit, light_source_lookup.get(_light_key(back, first_layer.get_cell_atlas_coords(cell)), 0))
	return Vector3i(kind, emit, wall)

func _build_light_cache(chunk: Vector2i) -> Array:
	var kinds = PackedByteArray()
	var emits = PackedByteArray()
	var walls = PackedByteArray()
	kinds.resize(chunk_width * chunk_height)
	emits.resize(chunk_width * chunk_height)
	walls.resize(chunk_width * chunk_height)
	var origin = Vector2i(chunk.x * chunk_width, chunk.y * chunk_height)
	for y in range(chunk_height):
		for x in range(chunk_width):
			var info = _light_cell(origin + Vector2i(x, y))
			kinds[y * chunk_width + x] = info.x
			emits[y * chunk_width + x] = info.y
			walls[y * chunk_width + x] = info.z
	return [kinds, emits, walls]

func is_cell_loaded(cell: Vector2i) -> bool:
	return loaded_chunks.has(Vector2i(floori(float(cell.x) / chunk_width), floori(float(cell.y) / chunk_height)))

## Removes the front block without drops.
func remove_front_cell(cell: Vector2i) -> void:
	erase_cell(cell)
	modified_second_layer[cell] = { "source": -1, "coords": Vector2i(-1, -1) }
	_on_cell_edited(cell)

## Starts a gravity block falling if nothing holds it up.
func check_gravity(cell: Vector2i) -> void:
	if not has_second_layer_cell(cell):
		return
	# Plants and saplings pop off when their soil goes
	var rooted = get_drop_block(cell)
	if rooted != null and rooted.needs_soil and is_cell_loaded(cell + Vector2i.DOWN):
		var soil: BlockData = get_drop_block(cell + Vector2i.DOWN) if has_second_layer_cell(cell + Vector2i.DOWN) else null
		if soil == null or not soil.is_soil:
			destroy_front_cell(cell)
		return
	if is_solid_cell(cell + Vector2i.DOWN):
		return
	if not is_cell_loaded(cell) or not is_cell_loaded(cell + Vector2i.DOWN):
		return
	var block = get_drop_block(cell)
	if block == null or not block.has_gravity:
		return
	remove_front_cell(cell)
	var falling: Node2D = preload("res://scripts/falling_block.gd").new()
	falling.block = block
	falling.terrain = self
	falling.builder = get_tree().get_first_node_in_group("player_builder")
	falling.position = map_to_local(cell)
	add_child(falling)

func _on_cell_edited(cell: Vector2i) -> void:
	check_gravity.call_deferred(cell)
	check_gravity.call_deferred(cell + Vector2i.UP)
	var chunk = Vector2i(floori(float(cell.x) / chunk_width), floori(float(cell.y) / chunk_height))
	if chunk_light_cache.has(chunk):
		var info = _light_cell(cell)
		var i = (cell.y - chunk.y * chunk_height) * chunk_width + (cell.x - chunk.x * chunk_width)
		chunk_light_cache[chunk][0][i] = info.x
		chunk_light_cache[chunk][1][i] = info.y
		chunk_light_cache[chunk][2][i] = info.z
	lighting_dirty = true
	lighting_update_delay = 0.0

## Main thread: copy the cached data, then do the heavy work on a worker thread.
func _update_lighting_if_needed() -> void:
	if not enable_tile_lighting or lighting_overlay == null or not lighting_dirty or _light_task_id != -1:
		return
	lighting_dirty = false
	if loaded_chunks.is_empty():
		return

	var lo = Vector2i(2147483647, 2147483647)
	var hi = Vector2i(-2147483647, -2147483647)
	for chunk: Vector2i in loaded_chunks:
		lo = lo.min(chunk)
		hi = hi.max(chunk)
		if not chunk_light_cache.has(chunk):
			chunk_light_cache[chunk] = _build_light_cache(chunk)

	var min_x = lo.x * chunk_width
	var min_y = lo.y * chunk_height
	var width = (hi.x - lo.x + 1) * chunk_width
	var height = mini((hi.y + 1) * chunk_height, world_height) - min_y

	var unloaded = PackedByteArray()
	unloaded.resize(chunk_width)
	unloaded.fill(LIGHT_UNLOADED)
	var no_emit = PackedByteArray()
	no_emit.resize(chunk_width)

	var kinds = PackedByteArray()
	var emits = PackedByteArray()
	var walls = PackedByteArray()
	for y in range(height):
		var cy = lo.y + floori(float(y) / chunk_height)
		var start = (y % chunk_height) * chunk_width
		for cx in range(lo.x, hi.x + 1):
			var chunk = Vector2i(cx, cy)
			if loaded_chunks.has(chunk):
				kinds.append_array(chunk_light_cache[chunk][0].slice(start, start + chunk_width))
				emits.append_array(chunk_light_cache[chunk][1].slice(start, start + chunk_width))
				walls.append_array(chunk_light_cache[chunk][2].slice(start, start + chunk_width))
			else:
				kinds.append_array(unloaded)
				emits.append_array(no_emit)
				walls.append_array(no_emit)

	var surface = PackedInt32Array()
	surface.resize(width)
	for x in range(width):
		surface[x] = get_column_surface_info(min_x + x).x

	var job = {
		"kinds": kinds, "emits": emits, "walls": walls, "open_air": open_air_light, "surface": surface,
		"width": width, "height": height, "min_y": min_y,
		"sun": sunlight_level, "canopy": canopy_min_light,
		"origin": map_to_local(Vector2i(min_x, min_y)) - Vector2(tile_size, tile_size) * 0.5,
	}
	_light_task_id = WorkerThreadPool.add_task(_compute_light.bind(job))

## Worker thread: only touches the data in `job`, never the scene.
func _compute_light(job: Dictionary) -> void:
	var kinds: PackedByteArray = job.kinds
	var emits: PackedByteArray = job.emits
	var surface: PackedInt32Array = job.surface
	var width: int = job.width
	var height: int = job.height
	var count = width * height
	var values = PackedByteArray()
	values.resize(count)
	var buckets: Array = []
	for level in range(16):
		buckets.append([])

	# Sunlight: solid blocks stop it, leaves only dim it.
	for x in range(width):
		if surface[x] < job.min_y:
			continue
		var sun: int = job.sun
		for y in range(height):
			var i = y * width + x
			var kind = kinds[i]
			if kind == LIGHT_SOLID or kind == LIGHT_UNLOADED:
				break
			if kind == LIGHT_LEAF:
				sun = maxi(sun - 1, mini(job.canopy, job.sun))
			values[i] = sun

	# Above the natural ground, a cell with no background wall is open sky.
	if job.open_air:
		var walls: PackedByteArray = job.walls
		for i in range(count):
			if walls[i] == 0 and (kinds[i] == LIGHT_AIR or kinds[i] == LIGHT_LEAF):
				@warning_ignore("integer_division")
				if job.min_y + i / width < surface[i % width]:
					values[i] = maxi(values[i], job.sun)

	for i in range(count):
		if emits[i] > values[i]:
			values[i] = emits[i]
		if values[i] > 0:
			buckets[values[i]].append(i)

	var offsets = PackedInt32Array([-width, width, -1, 1])
	for level in range(15, 0, -1):
		var bucket: Array = buckets[level]
		var head = 0
		while head < bucket.size():
			var i: int = bucket[head]
			head += 1
			if values[i] != level:
				continue
			var x = i % width
			for d in range(4):
				if (d == 2 and x == 0) or (d == 3 and x == width - 1):
					continue
				var n = i + offsets[d]
				if n < 0 or n >= count or kinds[n] == LIGHT_UNLOADED:
					continue
				if kinds[i] == LIGHT_SOLID and emits[i] == 0 and kinds[n] != LIGHT_SOLID:
					continue
				var next = level - (3 if kinds[n] == LIGHT_SOLID else 1)
				if next > values[n]:
					values[n] = next
					buckets[next].append(n)

	var terrain = PackedByteArray()
	terrain.resize(count * 4)
	var light = PackedByteArray()
	light.resize(count * 4)
	for i in range(count):
		var b = i * 4
		var v = values[i] * 17
		light[b] = v
		light[b + 1] = v
		light[b + 2] = v
		light[b + 3] = 255
		terrain[b] = 255 if kinds[i] == LIGHT_SOLID else 0
		terrain[b + 1] = 0 if kinds[i] == LIGHT_UNLOADED else 255

	_light_result = {
		"light": Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, light),
		"terrain": Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, terrain),
		"origin": job.origin,
		"size": Vector2i(width, height),
	}

func _apply_light_result() -> void:
	if _light_task_id == -1 or not WorkerThreadPool.is_task_completed(_light_task_id):
		return
	WorkerThreadPool.wait_for_task_completion(_light_task_id)
	_light_task_id = -1
	var size: Vector2i = _light_result.size
	lighting_overlay.call("set_lighting_data", _light_result.light, _light_result.terrain, _light_result.origin, Vector2(size * tile_size), size, float(ambient_light_level))

func _exit_tree() -> void:
	if _light_task_id != -1:
		WorkerThreadPool.wait_for_task_completion(_light_task_id)
		_light_task_id = -1

func setup_noise(world_seed: int) -> void:
	world_seed_value = world_seed
	column_surface_cache.clear()
	tree_column_cache.clear()
	generated_tree_strips.clear()

	surface_noise.seed = world_seed
	surface_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	surface_noise.frequency = surface_frequency
	surface_noise.fractal_octaves = surface_octaves

	dirt_noise.seed = world_seed + 1
	dirt_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	dirt_noise.frequency = 0.05
	dirt_noise.fractal_octaves = 2
	
	tunnel_noise.seed = world_seed + 2
	tunnel_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	tunnel_noise.frequency = tunnel_frequency
	tunnel_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	tunnel_noise.fractal_octaves = 2
	tunnel_noise.domain_warp_enabled = cave_warp_strength > 0.0
	tunnel_noise.domain_warp_amplitude = cave_warp_strength
	tunnel_noise.domain_warp_frequency = 0.035

	cavern_noise.seed = world_seed + 3
	cavern_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	cavern_noise.frequency = cavern_frequency
	cavern_noise.fractal_octaves = 3
	
	ore_noise.seed = world_seed + 4
	ore_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ore_noise.frequency = ore_frequency
	ore_noise.fractal_octaves = 1

	biome_noise.seed = world_seed + 6
	biome_noise.frequency = biome_frequency

	entrance_noise.seed = world_seed + 5
	entrance_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	entrance_noise.frequency = 0.15

# --- 2D CAMERA-AWARE CULLING WINDOW ---

func get_visible_chunk_data() -> Dictionary:
	var cam = get_viewport().get_camera_2d() if get_viewport() else null
	var chunk_px_x = float(chunk_width * tile_size)
	var chunk_px_y = float(chunk_height * tile_size)

	var min_cx: int
	var max_cx: int
	var min_cy: int
	var max_cy: int
	var focus: Vector2i

	if use_camera_frustum_culling and cam != null:
		var screen_center = cam.get_screen_center_position()
		var view_size = get_viewport_rect().size
		var half_w = (view_size.x * 0.5) / maxf(cam.zoom.x, 0.05)
		var half_h = (view_size.y * 0.5) / maxf(cam.zoom.y, 0.05)
		var pad_px = float(camera_padding_tiles * tile_size) * scale.x

		var top_left_local = to_local(Vector2(screen_center.x - half_w - pad_px, screen_center.y - half_h - pad_px))
		var bot_right_local = to_local(Vector2(screen_center.x + half_w + pad_px, screen_center.y + half_h + pad_px))
		var center_local = to_local(screen_center)

		min_cx = int(floor(top_left_local.x / chunk_px_x))
		max_cx = int(floor(bot_right_local.x / chunk_px_x))
		min_cy = int(floor(top_left_local.y / chunk_px_y))
		max_cy = int(floor(bot_right_local.y / chunk_px_y))
		focus = Vector2i(int(floor(center_local.x / chunk_px_x)), int(floor(center_local.y / chunk_px_y)))
	else:
		var target_pos: Vector2 = player.global_position if player else Vector2.ZERO
		var local_pos = to_local(target_pos)
		focus = Vector2i(int(floor(local_pos.x / chunk_px_x)), int(floor(local_pos.y / chunk_px_y)))
		min_cx = focus.x - render_distance_x
		max_cx = focus.x + render_distance_x
		min_cy = focus.y - render_distance_y
		max_cy = focus.y + render_distance_y

	if limit_world_width:
		min_cx = maxi(min_cx, min_chunk_x)
		max_cx = mini(max_cx, max_chunk_x)

	min_cy = maxi(min_cy, 0)
	max_cy = mini(max_cy, max_chunk_y)

	var rect = Rect2i(min_cx, min_cy, maxi(max_cx - min_cx + 1, 0), maxi(max_cy - min_cy + 1, 0))
	return { "rect": rect, "focus": focus }

func _process(delta: float) -> void:
	var data = get_visible_chunk_data()
	var vis_rect: Rect2i = data["rect"]
	var focus: Vector2i = data["focus"]

	if vis_rect != last_vis_rect or focus != last_focus_chunk:
		last_vis_rect = vis_rect
		last_focus_chunk = focus
		refresh_chunk_queues(vis_rect, focus)

	process_load_stream()
	process_unload_stream()
	_apply_light_result()
	_update_saplings(delta)
	_update_plants(delta)
	if lighting_update_delay > 0.0:
		lighting_update_delay = maxf(0.0, lighting_update_delay - delta)
	if lighting_update_delay <= 0.0 and load_queue.is_empty() and unload_queue.is_empty() and not chunk_load_active and not chunk_unload_active:
		_update_lighting_if_needed()

func generate_initial_chunks_instant() -> void:
	# Prevent the streaming scheduler from starting a second chunk job while
	# the initial visible area is being generated incrementally.
	chunk_load_active = true
	var data = get_visible_chunk_data()
	var vis_rect: Rect2i = data["rect"]
	last_vis_rect = vis_rect
	last_focus_chunk = data["focus"]

	for cx in range(vis_rect.position.x, vis_rect.end.x):
		for cy in range(vis_rect.position.y, vis_rect.end.y):
			var coord = Vector2i(cx, cy)
			await generate_chunk_2d(coord)
			loaded_chunks[coord] = true
	request_lighting_update()
	chunk_load_active = false

func refresh_chunk_queues(vis_rect: Rect2i, focus: Vector2i) -> void:
	var needed: Array[Vector2i] = []
	for cx in range(vis_rect.position.x, vis_rect.end.x):
		for cy in range(vis_rect.position.y, vis_rect.end.y):
			var coord = Vector2i(cx, cy)
			unload_queue.erase(coord)
			if not loaded_chunks.has(coord) and not load_queue.has(coord):
				needed.append(coord)

	needed.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.distance_squared_to(focus) < b.distance_squared_to(focus)
	)
	load_queue.append_array(needed)

	var cull_rect = Rect2i(
		vis_rect.position.x - unload_buffer_chunks,
		vis_rect.position.y - unload_buffer_chunks,
		vis_rect.size.x + unload_buffer_chunks * 2,
		vis_rect.size.y + unload_buffer_chunks * 2
	)

	var filtered_load: Array[Vector2i] = []
	for coord in load_queue:
		if cull_rect.has_point(coord):
			filtered_load.append(coord)
	load_queue = filtered_load

	var to_unload: Array[Vector2i] = []
	for coord in loaded_chunks.keys():
		if not cull_rect.has_point(coord):
			if not unload_queue.has(coord):
				to_unload.append(coord)

	to_unload.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.distance_squared_to(focus) > b.distance_squared_to(focus)
	)
	unload_queue.append_array(to_unload)

func process_load_stream() -> void:
	# Generate a configurable number of chunks per job. Each chunk yields
	# between columns so no single frame has to build the entire chunk.
	if chunk_load_active or load_queue.is_empty():
		return
	chunk_load_active = true
	var count = 0
	while count < chunks_generated_per_frame and not load_queue.is_empty():
		var coord: Vector2i = load_queue.pop_front()
		if not loaded_chunks.has(coord):
			await generate_chunk_2d(coord)
			loaded_chunks[coord] = true
			request_lighting_update()
			count += 1
	chunk_load_active = false

func process_unload_stream() -> void:
	if chunk_unload_active or unload_queue.is_empty():
		return
	chunk_unload_active = true
	var count = 0
	while count < chunks_unloaded_per_frame and not unload_queue.is_empty():
		var coord: Vector2i = unload_queue.pop_front()
		if loaded_chunks.has(coord):
			await unload_chunk_2d(coord)
			loaded_chunks.erase(coord)
			request_lighting_update()
			count += 1
	chunk_unload_active = false

# --- PLAYER EDIT API (Second Layer = Solid Front, First Layer = Non-Solid Wall/Log) ---

func is_within_world_bounds(cell: Vector2i) -> bool:
	if limit_world_width and (cell.x < left_edge_tile or cell.x > right_edge_tile):
		return false
	return cell.y >= 0 and cell.y < world_height

func is_bedrock_cell(cell: Vector2i) -> bool:
	if limit_world_width and build_edge_walls and (cell.x == left_edge_tile or cell.x == right_edge_tile):
		return true
	if build_bottom_bedrock and cell.y >= (world_height - bottom_bedrock_thickness) and cell.y < world_height:
		return true
	# Elsewhere, identify bedrock by tile only if it is not shared with leaves
	if tile_bedrock == tile_tree_leaves:
		return false
	if get_cell_source_id(cell) == b_src and get_cell_atlas_coords(cell) == tile_bedrock:
		return true
	if first_layer != null and first_layer.get_cell_source_id(cell) == wb_src and first_layer.get_cell_atlas_coords(cell) == wall_bedrock_coords:
		return true
	return false

func is_protected_border(cell: Vector2i) -> bool:
	return unbreakable_bedrock and is_bedrock_cell(cell)

## Second Layer (Solid front block) checks
func has_second_layer_cell(cell: Vector2i) -> bool:
	return get_cell_source_id(cell) != -1

## First Layer (Non-solid background wall / tree log) checks
func has_first_layer_cell(cell: Vector2i) -> bool:
	if first_layer == null:
		return false
	return first_layer.get_cell_source_id(cell) != -1

## Combined check: true if either layer has a tile at `cell`
func has_cell(cell: Vector2i) -> bool:
	return has_second_layer_cell(cell) or has_first_layer_cell(cell)

## Returns which layer will be placed next: 1 (First Layer), 2 (Second Layer), or 0 (Full/Invalid)
func get_next_placement_layer(cell: Vector2i) -> int:
	if not is_within_world_bounds(cell) or is_protected_border(cell):
		return 0
	if not has_first_layer_cell(cell) and not has_second_layer_cell(cell):
		return 1
	if not has_second_layer_cell(cell):
		return 2
	return 0

## Returns which layer will be broken next: 2 (Second Layer), 1 (First Layer), or 0 (Empty)
func get_target_break_layer(cell: Vector2i) -> int:
	if has_second_layer_cell(cell):
		return 2
	if has_first_layer_cell(cell):
		return 1
	return 0

func is_tree_leaf_cell(cell: Vector2i) -> bool:
	if not has_second_layer_cell(cell):
		return false
	return get_cell_source_id(cell) == tl_src and get_cell_atlas_coords(cell) == tile_tree_leaves

func can_break_cell(cell: Vector2i, allow_bedrock: bool = false) -> bool:
	if not is_within_world_bounds(cell):
		return false
	if not has_cell(cell):
		return false
	# Tree leaves are explicitly breakable even if their TileSet source/atlas
	# happens to overlap a configured bedrock identifier.
	if is_tree_leaf_cell(cell):
		return true
	if not allow_bedrock and is_protected_border(cell):
		return false
	return true

func get_block_durability_at(cell: Vector2i) -> float:
	var target_layer = get_target_break_layer(cell)
	if target_layer == 0:
		return 0.0

	var src_id: int = -1
	var atlas: Vector2i = Vector2i.ZERO
	if target_layer == 2:
		src_id = get_cell_source_id(cell)
		atlas = get_cell_atlas_coords(cell)
	else:
		src_id = first_layer.get_cell_source_id(cell)
		atlas = first_layer.get_cell_atlas_coords(cell)

	var base_durability = _lookup_tile_durability(src_id, atlas, target_layer)
	if target_layer == 1:
		return maxf(0.05, base_durability * first_layer_durability_multiplier)
	return maxf(0.05, base_durability)

func _lookup_tile_durability(src_id: int, atlas: Vector2i, target_layer: int) -> float:
	var registered: BlockData = block_registry.get(_light_key(src_id, atlas))
	if registered != null:
		return registered.durability

	for ore in cached_ores:
		var ore_src: int = ore["source"] if target_layer == 2 else ore["first_source"]
		if ore_src == src_id and ore["coords"] == atlas:
			return ore["durability"]

	if target_layer == 2:
		if src_id == g_src and atlas == tile_grass:
			return grass_durability
		if src_id == d_src and atlas == tile_dirt:
			return dirt_durability
		if src_id == s_src and atlas == tile_stone:
			return stone_durability
		if src_id == tl_src and atlas == tile_tree_leaves:
			return tree_leaves_durability
		if src_id == tw_src and atlas == tile_tree_wood:
			return tree_wood_durability
		if src_id == b_src and atlas == tile_bedrock:
			return bedrock_durability
	else:
		if src_id == wg_src and atlas == wall_grass_coords:
			return grass_durability
		if src_id == wd_src and atlas == wall_dirt_coords:
			return dirt_durability
		if src_id == ws_src and atlas == wall_stone_coords:
			return stone_durability
		if src_id == tw_src and atlas == tile_tree_wood:
			return tree_wood_durability
		if src_id == tl_first_src and atlas == tile_tree_leaves:
			return tree_leaves_durability
		if src_id == wb_src and atlas == wall_bedrock_coords:
			return bedrock_durability

	return default_fallback_durability

func has_adjacent_support(cell: Vector2i) -> bool:
	if has_cell(cell):
		return true
	var neighbors = [
		cell + Vector2i.UP,
		cell + Vector2i.DOWN,
		cell + Vector2i.LEFT,
		cell + Vector2i.RIGHT
	]
	for n in neighbors:
		if has_second_layer_cell(n) or has_first_layer_cell(n):
			return true
	return false

## Breaks the Second Layer (solid front block) FIRST. Only breaks the First Layer (wall/log) if NO Second Layer block exists at `cell`.
## Sent for every destroyed block, so effects are never skipped.
signal block_destroyed(cell: Vector2i, block: BlockData)

## Destroys the front block with effects (no drops).
func destroy_front_cell(cell: Vector2i) -> void:
	var block = get_drop_block(cell)
	remove_front_cell(cell)
	if block != null:
		block_destroyed.emit(cell, block)

func break_cell(cell: Vector2i, allow_bedrock: bool = false) -> bool:
	var block = get_drop_block(cell)
	if not _break_cell_now(cell, allow_bedrock):
		return false
	if block != null:
		block_destroyed.emit(cell, block)
	return true

func _break_cell_now(cell: Vector2i, allow_bedrock: bool) -> bool:
	if not is_within_world_bounds(cell):
		return false

	# Tree leaves are generated on the solid Second Layer. Handle them explicitly
	# before the bedrock guard so they remain mineable even if TileSet IDs overlap.
	if is_tree_leaf_cell(cell):
		erase_cell(cell)
		modified_second_layer[cell] = { "source": -1, "coords": Vector2i(-1, -1) }
		_on_cell_edited(cell)
		return true

	if not allow_bedrock and is_protected_border(cell):
		return false

	# Priority 1: Break front solid block (Second Layer) first
	if has_second_layer_cell(cell):
		erase_cell(cell)
		modified_second_layer[cell] = { "source": -1, "coords": Vector2i(-1, -1) }
		_on_cell_edited(cell)
		return true

	# Priority 2: Only break background wall / log (First Layer) if there is NO front block
	if has_first_layer_cell(cell):
		first_layer.erase_cell(cell)
		modified_first_layer[cell] = { "source": -1, "coords": Vector2i(-1, -1) }
		_on_cell_edited(cell)
		return true

	return false

## Places a First Layer (background) block if empty, or a Second Layer (foreground) block if First Layer already exists.
## Returns 1 if placed on First Layer, 2 if placed on Second Layer, or 0 if nothing could be placed.
func place_sequential_cell(cell: Vector2i, block: BlockData) -> int:
	if block == null:
		return 0
	var next_layer = get_next_placement_layer(cell)
	if next_layer == 1:
		if place_first_layer_cell(cell, block):
			return 1
	elif next_layer == 2:
		if place_cell(cell, block):
			return 2
	return 0

## Places a solid block on the Second Layer
func place_cell(cell: Vector2i, block: BlockData) -> bool:
	if is_protected_border(cell) or has_second_layer_cell(cell):
		return false
	if limit_world_width and (cell.x < left_edge_tile or cell.x > right_edge_tile):
		return false
	if cell.y < 0 or cell.y >= world_height:
		return false

	var target_source = resolve_source(block.source_id, default_source_id, tile_set)
	set_cell(cell, target_source, block.atlas_coords)
	if block.grow_time > 0.0:
		saplings[cell] = block.grow_time * randf_range(0.7, 1.3)
	modified_second_layer[cell] = { "source": target_source, "coords": block.atlas_coords }
	_on_cell_edited(cell)
	return true

## Explicit First Layer (wall) placement if needed
func place_first_layer_cell(cell: Vector2i, block: BlockData) -> bool:
	if first_layer == null or is_protected_border(cell) or has_first_layer_cell(cell):
		return false
	if limit_world_width and (cell.x < left_edge_tile or cell.x > right_edge_tile):
		return false
	if cell.y < 0 or cell.y >= world_height:
		return false

	var target_source = resolve_source(block.source_id, default_first_source_id, first_layer.tile_set)
	first_layer.set_cell(cell, target_source, block.atlas_coords)
	modified_first_layer[cell] = { "source": target_source, "coords": block.atlas_coords }
	_on_cell_edited(cell)
	return true

# --- SAVE & LOAD SYSTEM ---

func save_world() -> void:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_var({
			"seed": surface_noise.seed,
			"modified_second_layer": modified_second_layer,
			"modified_first_layer": modified_first_layer
		})

func load_world() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
		
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var save_data: Dictionary = file.get_var()
		modified_second_layer = save_data.get("modified_second_layer", {})
		modified_first_layer = save_data.get("modified_first_layer", {})
		setup_noise(save_data.get("seed", randi()))
		
		for coord in loaded_chunks.keys():
			await unload_chunk_2d(coord)
		loaded_chunks.clear()
		load_queue.clear()
		unload_queue.clear()
		await generate_initial_chunks_instant()
		return true
	return false

# --- ORGANIC CURVED & BRANCHED TREE GENERATION ---

func ensure_trees_prepared_for_chunk(chunk_x: int) -> void:
	if not enable_trees:
		return

	var start_x = (chunk_x - 1) * chunk_width
	var end_x = (chunk_x + 2) * chunk_width

	if limit_world_width:
		start_x = maxi(start_x, left_edge_tile + 2)
		end_x = mini(end_x, right_edge_tile - 1)

	var spacing = maxi(min_tree_spacing, 6)
	var first_strip = int(floor(float(start_x) / float(spacing)))
	var last_strip = int(floor(float(end_x) / float(spacing)))

	for strip in range(first_strip, last_strip + 1):
		if generated_tree_strips.has(strip):
			continue
		generated_tree_strips[strip] = true

		var rng = RandomNumberGenerator.new()
		rng.seed = hash(Vector2i(world_seed_value, strip))

		if rng.randf() > tree_spawn_chance:
			continue

		var strip_start = strip * spacing + 2
		var strip_end = (strip + 1) * spacing - 3
		if strip_end < strip_start:
			continue

		var root_x = rng.randi_range(strip_start, strip_end)
		if absi(root_x) < tree_spawn_safe_radius:
			continue
		if limit_world_width and (root_x <= left_edge_tile + 4 or root_x >= right_edge_tile - 4):
			continue

		var surf_y = get_column_surface_info(root_x).x
		if get_biome(root_x) == 1:
			continue
		if surf_y <= 4 or surf_y >= world_height - bottom_bedrock_thickness - 2:
			continue
		if is_surface_entrance_air(root_x, surf_y, 0):
			continue

		var left_y = get_column_surface_info(root_x - 1).x
		var right_y = get_column_surface_info(root_x + 1).x
		if absi(left_y - surf_y) > 2 or absi(right_y - surf_y) > 2:
			continue

		build_organic_tree_data(root_x, surf_y - 1, rng)

func record_tree_tile(x: int, y: int, tile_type: int) -> void:
	# tile_type: 1 = log/wood (placed on First Layer), 2 = leaf (placed on Second Layer so player can land)
	if y < 1 or y >= world_height:
		return
	if limit_world_width and (x <= left_edge_tile or x >= right_edge_tile):
		return

	var surf_y = get_column_surface_info(x).x
	if y >= surf_y:
		return

	if not tree_column_cache.has(x):
		tree_column_cache[x] = {}

	var col_dict: Dictionary = tree_column_cache[x]
	if tile_type == 1:
		col_dict[y] = 1
	elif not col_dict.has(y):
		col_dict[y] = 2

func build_organic_tree_data(root_x: int, root_y: int, rng: RandomNumberGenerator) -> void:
	var height = rng.randi_range(min_tree_height, maxi(max_tree_height, min_tree_height + 1))
	var lean_dir = -1 if rng.randf() < 0.5 else 1
	var lean_strength = rng.randf_range(0.18, 0.48)
	var curve_power = rng.randf_range(1.1, 1.85)

	var cur_x = root_x
	var cur_y = root_y
	record_tree_tile(cur_x, cur_y, 1)

	var trunk_points: Array[Vector2i] = [Vector2i(cur_x, cur_y)]
	var branch_tips: Array[Dictionary] = []

	for step in range(1, height):
		var t = float(step) / float(height)
		var curve_offset = pow(t, curve_power) * float(height) * lean_strength * float(lean_dir)
		var wave = sin(t * PI * rng.randf_range(1.0, 2.2)) * 1.1
		var target_x = root_x + int(round(curve_offset + wave))

		while cur_x != target_x:
			cur_x += 1 if target_x > cur_x else -1
			record_tree_tile(cur_x, cur_y, 1)
			trunk_points.append(Vector2i(cur_x, cur_y))

		cur_y -= 1
		record_tree_tile(cur_x, cur_y, 1)
		trunk_points.append(Vector2i(cur_x, cur_y))

	var crown_scale = clampf(float(height) / 14.0, 0.75, 1.65)
	branch_tips.append({
		"pos": Vector2i(cur_x, cur_y),
		"radius_x": int(round(rng.randf_range(3.5, 5.0) * crown_scale)),
		"radius_y": int(round(rng.randf_range(2.2, 3.4) * crown_scale)),
		"droop": rng.randf() < 0.35
	})

	var branch_count = clampi(int(round(float(height) / 5.5)) + rng.randi_range(0, 1), 2, 5)
	var min_branch_y = root_y - int(round(float(height) * 0.38))
	var max_branch_y = root_y - int(round(float(height) * 0.85))
	var next_side = -lean_dir

	for b in range(branch_count):
		var frac = float(b) / float(maxi(branch_count - 1, 1))
		var desired_y = int(round(lerpf(float(min_branch_y), float(max_branch_y), frac)))

		var origin: Vector2i = trunk_points[trunk_points.size() - 1]
		var best_dist: int = 999
		for pt: Vector2i in trunk_points:
			var d: int = absi(pt.y - desired_y)
			if d < best_dist:
				best_dist = d
				origin = pt

		var height_factor = lerpf(1.15, 0.55, frac)
		var branch_len = maxi(int(round(float(height) * 0.28 * height_factor * rng.randf_range(0.85, 1.2))), 2)
		var bx = origin.x
		var by = origin.y

		for s in range(branch_len):
			bx += next_side
			record_tree_tile(bx, by, 1)
			if s > 0 and rng.randf() < 0.55:
				by -= 1
				record_tree_tile(bx, by, 1)

		var pad_rx = clampi(int(round(float(branch_len) * 0.85 * crown_scale)), 2, 6)
		var pad_ry = clampi(int(round(float(pad_rx) * 0.65)), 2, 4)
		branch_tips.append({
			"pos": Vector2i(bx, by),
			"radius_x": pad_rx,
			"radius_y": pad_ry,
			"droop": rng.randf() < 0.3
		})

		next_side = -next_side

	for tip_data in branch_tips:
		var center: Vector2i = tip_data["pos"]
		var rx: int = tip_data["radius_x"]
		var ry: int = tip_data["radius_y"]
		var has_droop: bool = tip_data["droop"]

		for dx in range(-rx, rx + 1):
			for dy in range(-ry, ry + 1):
				var nx = float(dx) / float(maxi(rx, 1))
				var ny = float(dy) / float(maxi(ry, 1))
				var dist_sq = nx * nx + ny * ny
				var jitter = rng.randf_range(-0.18, 0.18)

				if dist_sq + jitter <= 1.0:
					var lx = center.x + dx
					var ly = center.y + dy
					record_tree_tile(lx, ly, 2)

					if has_droop and dy >= ry - 1 and absi(dx) >= rx - 1 and rng.randf() < 0.45:
						var strand_len = rng.randi_range(1, 3)
						for drop in range(1, strand_len + 1):
							record_tree_tile(lx, ly + drop, 2)

# --- TERRAIN & CAVE HELPERS ---

## Nearest column to `near_x` with flat ground and no leaves overhead.
func find_spawn_cell(near_x: int) -> Vector2i:
	for step in range(0, 200):
		var x = near_x + ((step + 1) >> 1) * (1 if step % 2 == 1 else -1)
		var ground = get_column_surface_info(x).x
		var is_open = true
		for dx in range(-2, 3):
			var column = x + dx
			ensure_trees_prepared_for_chunk(floori(float(column) / chunk_width))
			var surface = get_column_surface_info(column).x
			if absi(surface - ground) > 1 or is_surface_entrance_air(column, surface, 0):
				is_open = false
			var trees: Dictionary = tree_column_cache.get(column, {})
			for y in range(ground - 8, ground + 1):
				if trees.get(y, 0) == 2:
					is_open = false
		if is_open:
			return Vector2i(x, ground - 1 if get_column_surface_info(x - 1).x < ground or get_column_surface_info(x + 1).x < ground else ground)
	return Vector2i(near_x, get_column_surface_info(near_x).x - 1)

func get_column_surface_info(world_x: int) -> Vector2i:
	if column_surface_cache.has(world_x):
		return column_surface_cache[world_x]

	var n = surface_noise.get_noise_1d(float(world_x))
	var surface_y = surface_base_y + int(round(n * terrain_amplitude))
	var d_norm = (dirt_noise.get_noise_1d(float(world_x)) + 1.0) * 0.5
	var dirt_thickness = int(lerp(float(min_dirt_depth), float(max_dirt_depth), d_norm))

	var info = Vector2i(surface_y, dirt_thickness)
	column_surface_cache[world_x] = info
	return info

func is_surface_entrance_air(world_x: int, world_y: int, depth: int) -> bool:
	if not enable_surface_entrances or depth < 0 or depth > entrance_depth:
		return false

	var spacing = maxi(entrance_spacing, 24)
	var region = int(floor(float(world_x) / float(spacing)))

	for r in range(region - 1, region + 2):
		var n_pos = (entrance_noise.get_noise_1d(float(r) * 37.0) + 1.0) * 0.5
		var margin = entrance_width + 4
		var mouth_x = r * spacing + margin + int(round(n_pos * float(maxi(spacing - margin * 2, 1))))

		if absi(mouth_x) < spawn_safe_radius:
			continue
		if limit_world_width and (mouth_x <= left_edge_tile + entrance_width or mouth_x >= right_edge_tile - entrance_width):
			continue

		var slant_dir = 1.0 if entrance_noise.get_noise_1d(float(r) * 91.0) >= 0.0 else -1.0
		var wobble = tunnel_noise.get_noise_2d(float(world_x), float(world_y)) * 5.0
		var shaft_center_x = float(mouth_x) + slant_dir * (float(depth) * 0.65) + wobble

		var funnel_bonus = clampf(1.0 - (float(depth) / 6.0), 0.0, 1.0) * 1.5
		var half_w = (float(entrance_width) * 0.5) + funnel_bonus

		if absf(float(world_x) - shaft_center_x) <= half_w:
			return true

	return false

func is_cave_air(world_x: int, world_y: int, depth: int) -> bool:
	if not enable_caves:
		return false

	if is_surface_entrance_air(world_x, world_y, depth):
		return true

	if depth < cave_start_depth:
		return false
	
	var taper = clampf(float(depth - cave_start_depth) / 10.0, 0.35, 1.0)
	var width = tunnel_width * tunnel_size_multiplier * taper
	
	var t_val = tunnel_noise.get_noise_2d(float(world_x), float(world_y))
	if absf(t_val) < width:
		return true

	# A second set of passages that crosses the first and links it up
	var link = tunnel_noise.get_noise_2d(float(world_x) * 0.8 + 913.0, float(world_y) * 1.3 + 517.0)
	if absf(link) < width * 0.7:
		return true
		
	var c_val = cavern_noise.get_noise_2d(float(world_x), float(world_y) * 1.5)
	if c_val > (cavern_threshold + (1.0 - taper) * 0.25):
		return true
		
	return false

func is_natural_air_tile(world_x: int, world_y: int, surface_y: int) -> bool:
	var depth = world_y - surface_y
	if depth < 0:
		return true
	return is_cave_air(world_x, world_y, depth)

func generate_chunk_2d(chunk_coord: Vector2i) -> void:
	ensure_trees_prepared_for_chunk(chunk_coord.x)

	var start_x = chunk_coord.x * chunk_width
	var start_y = chunk_coord.y * chunk_height
	var end_y = mini(start_y + chunk_height, world_height)

	var has_first = first_layer != null
	var has_mod_second = not modified_second_layer.is_empty()
	var has_mod_first = not modified_first_layer.is_empty()
	var bedrock_start_y = world_height - bottom_bedrock_thickness

	for local_x in range(chunk_width):
		if local_x > 0 and local_x % 8 == 0:
			await get_tree().process_frame
		var world_x = start_x + local_x

		# Left & Right World Edge Walls (both layers sealed)
		if limit_world_width and build_edge_walls and (world_x == left_edge_tile or world_x == right_edge_tile):
			for y in range(start_y, end_y):
				var edge_cell = Vector2i(world_x, y)
				set_cell(edge_cell, b_src, tile_bedrock)
				if has_first:
					first_layer.set_cell(edge_cell, wb_src, wall_bedrock_coords)
			continue

		var surf_info = get_column_surface_info(world_x)
		var surface_y = surf_info.x
		var dirt_thickness = surf_info.y
		var col_trees: Dictionary = tree_column_cache.get(world_x, {})
		var top_src = g_src
		var top_atlas = tile_grass
		var fill_src = d_src
		var fill_atlas = tile_dirt
		var biome = get_biome(world_x)
		if biome == 1:
			top_src = sand_block.source_id
			top_atlas = sand_block.atlas_coords
			fill_src = top_src
			fill_atlas = top_atlas
		elif biome == 2:
			top_src = snow_block.source_id
			top_atlas = snow_block.atlas_coords

		if end_y <= surface_y and col_trees.is_empty() and not has_mod_second and not has_mod_first:
			continue

		var prev_was_air = true
		if start_y > 0:
			var above_cell = Vector2i(world_x, start_y - 1)
			if has_mod_second and modified_second_layer.has(above_cell):
				prev_was_air = modified_second_layer[above_cell]["source"] == -1
			else:
				prev_was_air = is_natural_air_tile(world_x, start_y - 1, surface_y)

		for y in range(start_y, end_y):
			var cell = Vector2i(world_x, y)
			var depth = y - surface_y

			# --- BOTTOM BEDROCK FLOOR (Both First & Second Layers) ---
			if build_bottom_bedrock and y >= bedrock_start_y:
				if not unbreakable_bedrock and has_mod_second and modified_second_layer.has(cell):
					var b_edit: Dictionary = modified_second_layer[cell]
					if b_edit["source"] == -1:
						erase_cell(cell)
					else:
						set_cell(cell, b_edit["source"], b_edit["coords"])
				else:
					set_cell(cell, b_src, tile_bedrock)

				if has_first:
					if not unbreakable_bedrock and has_mod_first and modified_first_layer.has(cell):
						var bf_edit: Dictionary = modified_first_layer[cell]
						if bf_edit["source"] == -1:
							first_layer.erase_cell(cell)
						else:
							first_layer.set_cell(cell, bf_edit["source"], bf_edit["coords"])
					else:
						first_layer.set_cell(cell, wb_src, wall_bedrock_coords)

				prev_was_air = false
				continue

			# --- ABOVE SURFACE (y < surface_y): Tree Logs on First Layer, Tree Leaves on Second Layer ---
			if y < surface_y:
				var tree_type: int = col_trees.get(y, 0)

				# 1. First Layer (non-solid tree logs AND leaf backing tiles)
				if has_first:
					if has_mod_first and modified_first_layer.has(cell):
						var f_edit: Dictionary = modified_first_layer[cell]
						if f_edit["source"] == -1:
							first_layer.erase_cell(cell)
						else:
							first_layer.set_cell(cell, f_edit["source"], f_edit["coords"])
					elif tree_type == 1:
						first_layer.set_cell(cell, tw_src, tile_tree_wood)
					elif tree_type == 2:
						# Leaves also receive a non-solid backing tile on First Layer.
						first_layer.set_cell(cell, tl_first_src, tile_tree_leaves)

				# 2. Second Layer (Tree Leaves - solid so player can land on them)
				if has_mod_second and modified_second_layer.has(cell):
					var s_edit: Dictionary = modified_second_layer[cell]
					if s_edit["source"] == -1:
						erase_cell(cell)
					else:
						set_cell(cell, s_edit["source"], s_edit["coords"])
				elif tree_type == 2:
					set_cell(cell, tl_src, tile_tree_leaves)

				prev_was_air = true
				continue

			# --- AT OR BELOW SURFACE (y >= surface_y): Every terrain block has First Layer + Second Layer ---
			var is_air_cave = is_cave_air(world_x, y, depth)
			var is_exposed_top = (not is_air_cave) and ((depth == 0) or (depth < dirt_thickness and prev_was_air))

			# 1. FIRST LAYER (Non-Solid Background Wall matching the terrain layer)
			if has_first:
				if has_mod_first and modified_first_layer.has(cell):
					var wf_edit: Dictionary = modified_first_layer[cell]
					if wf_edit["source"] == -1:
						first_layer.erase_cell(cell)
					else:
						first_layer.set_cell(cell, wf_edit["source"], wf_edit["coords"])
				elif enable_first_layer_walls and depth >= wall_start_depth:
					if is_exposed_top:
						first_layer.set_cell(cell, top_src, top_atlas)
					elif depth < dirt_thickness:
						first_layer.set_cell(cell, fill_src, fill_atlas)
					else:
						first_layer.set_cell(cell, ws_src, wall_stone_coords)

			# 2. SECOND LAYER (Solid Foreground Block player can land on)
			if has_mod_second and modified_second_layer.has(cell):
				var edit: Dictionary = modified_second_layer[cell]
				if edit["source"] == -1:
					erase_cell(cell)
					prev_was_air = true
				else:
					set_cell(cell, edit["source"], edit["coords"])
					prev_was_air = false
				continue

			if is_air_cave:
				prev_was_air = true
				continue

			prev_was_air = false

			if is_exposed_top:
				set_cell(cell, top_src, top_atlas)
			elif depth < dirt_thickness:
				set_cell(cell, fill_src, fill_atlas)
			else:
				var ore_placed = false
				for ore in cached_ores:
					if depth >= ore["min_depth"] and depth <= ore["max_depth"]:
						var val = ore_noise.get_noise_2d(float(world_x) + ore["offset"], float(y))
						if val > ore["threshold"]:
							set_cell(cell, ore["source"], ore["coords"])
							ore_placed = true
							break
				if not ore_placed:
					set_cell(cell, s_src, tile_stone)

	_generate_plants(chunk_coord)
	chunk_light_cache.erase(chunk_coord)
	request_lighting_update()

func unload_chunk_2d(chunk_coord: Vector2i) -> void:
	var start_x = chunk_coord.x * chunk_width
	var start_y = chunk_coord.y * chunk_height
	var end_y = mini(start_y + chunk_height, world_height)
	var has_first = first_layer != null

	for local_x in range(chunk_width):
		if local_x > 0 and local_x % 8 == 0:
			await get_tree().process_frame
		var world_x = start_x + local_x
		for y in range(start_y, end_y):
			var cell = Vector2i(world_x, y)
			erase_cell(cell)
			if has_first:
				first_layer.erase_cell(cell)

	chunk_light_cache.erase(chunk_coord)
	request_lighting_update()

func apply_camera_limits(cam: Camera2D) -> void:
	if cam == null:
		return
	cam.limit_bottom = int(to_global(Vector2(0, world_height * tile_size)).y)
	if limit_world_width:
		cam.limit_left = int(to_global(Vector2(left_edge_tile * tile_size, 0)).x)
		cam.limit_right = int(to_global(Vector2((right_edge_tile + 1) * tile_size, 0)).x)
	else:
		cam.limit_left = -10000000
		cam.limit_right = 10000000
