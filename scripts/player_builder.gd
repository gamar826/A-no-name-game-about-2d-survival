extends Node2D

signal mining_progress_changed(cell: Vector2i, progress: float, is_mining: bool)
signal game_mode_changed(is_creative: bool)

@export_group("Scene References")
@export var terrain_scene: PackedScene
@export var camera: Camera2D
@export var cursor: Node2D

@export_group("Items")
## Every custom ItemData, so broken blocks drop the right item
@export var all_items: Array[ItemData] = []
## Every .tres in these folders is loaded automatically
@export_dir var items_folder: String = "res://resources/items"
@export_dir var recipes_folder: String = "res://resources/recipes"
var _folder_items: Array = []
## Up to 9 items, in slot order
@export var starting_items: Array[ItemData] = []
@export var starting_count: int = 64
@export var slot_keys: Array[Key] = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9]
@export var drop_key: Key = KEY_Q
@export var slot_texture: Texture2D
@export var selected_texture: Texture2D

@export_group("UI Layout")
@export_range(0.25, 4.0, 0.05) var ui_scale: float = 1.0
@export var slot_size: float = 48.0
@export var slot_spacing: float = 0.0
@export_enum("Top Left", "Top", "Top Right", "Left", "Center", "Right", "Bottom Left", "Bottom", "Bottom Right") var hotbar_anchor: int = 7
@export var hotbar_offset: Vector2 = Vector2(0, -8)

@export_group("Inventory & Menu")
@export_range(0, 90) var storage_slots: int = 27
@export_range(1, 15) var inventory_columns: int = 9
@export_enum("Top Left", "Top", "Top Right", "Left", "Center", "Right", "Bottom Left", "Bottom", "Bottom Right") var inventory_anchor: int = 4
@export var inventory_offset: Vector2 = Vector2.ZERO
@export var panel_texture: Texture2D
@export var inventory_key: Key = KEY_E
@export var menu_key: Key = KEY_ESCAPE
@export var menu_scene: PackedScene
## Optional extra scene shown together with the inventory
@export var inventory_attachment: PackedScene

@export_group("Crafting")
@export_range(2, 3) var crafting_grid_size: int = 2
@export var recipes: Array[RecipeData] = []
## Your own inventory design using inventory_slot.gd nodes (optional)
@export var inventory_layout_scene: PackedScene

@export_group("Hearts")
@export var heart_full: Texture2D
@export var heart_half: Texture2D
@export var heart_empty: Texture2D
@export var heart_size: float = 24.0
@export_enum("Top Left", "Top", "Top Right", "Left", "Center", "Right", "Bottom Left", "Bottom", "Bottom Right") var heart_anchor: int = 6
@export var heart_offset: Vector2 = Vector2(8, -64)

@export_group("Pickup & Explosions")
## Distance in pixels at which items fly to you (8 = one tile)
@export var pickup_range: float = 24.0
@export var explosion_damage: int = 12

@export_group("View")
## 3 = a 16 px block is 48 screen pixels. 0 = keep the Camera2D's own zoom
@export_range(0.0, 12.0, 0.5) var camera_zoom: float = 3.0

@export_group("UI Style")
@export var ui_style: UIStyle

@export_group("Crack Overlay")
@export var crack_tint: Color = Color.WHITE
@export var crack_offset: Vector2 = Vector2.ZERO
## Pixels of shaking while mining
@export var crack_shake: float = 0.3
## How much the overlay pulses (0 = none)
@export_range(0.0, 0.5, 0.01) var crack_pulse: float = 0.05
## Seconds between chips while mining. 0 = off
@export var hit_particle_interval: float = 0.2

@export_group("Effects")
@export var default_explosion_fx: ParticleSettings
@export var default_destroy_fx: ParticleSettings

@export_group("Break Particles")
## Used for every block without its own particle scene. Empty = built-in chips
@export var default_break_particles: PackedScene
@export var particle_amount: int = 10

@export_group("Hand Animation")
@export var arm_point: Node2D
## Child of arm_point where the held item sits
@export var item_point: Node2D
@export_subgroup("Facing Right")
@export var arm_position_right: Vector2 = Vector2(-3.5, 7)
## Extra nudge added to where you placed item_point
@export var item_position_right: Vector2 = Vector2.ZERO
@export var item_rotation_right: float = 0.0
@export_subgroup("Facing Left")
@export var arm_position_left: Vector2 = Vector2(3.5, 7)
@export var item_position_left: Vector2 = Vector2.ZERO
@export var item_rotation_left: float = 0.0
@export_subgroup("")
## Width of the held item in pixels
@export var held_item_size: float = 9.0
## Width of held tools, food, materials and other non-block items
@export var held_tool_size: float = 14.0
## How much bigger non-block items look on the ground
@export var dropped_tool_scale: float = 1.4
## Degrees. Positive swings forward and up
@export var break_from_angle: float = 40.0
@export var break_to_angle: float = 120.0
@export var break_swings_per_second: float = 4.0
@export var place_angle: float = 90.0
@export var place_duration: float = 0.18

@export_group("Breaking Animation")
## Assign an AnimatedSprite2D with a breaking animation (for example, 10 frames: 0-9).
## The sprite frame is synchronized to mining progress.
@export var breaking_sprite: AnimatedSprite2D
@export var breaking_animation: StringName = &"default"
@export var breaking_sprite_scale: Vector2 = Vector2.ONE

@export_group("Game Mode")
## Toggle between Survival Mode (durability timers, reach limits) and Creative Mode (instant break/place)
@export var is_creative_mode: bool = false:
	set(value):
		is_creative_mode = value
		_reset_mining()
		game_mode_changed.emit(is_creative_mode)

## Optional keyboard shortcut to toggle Creative/Survival at runtime (set to KEY_NONE to disable)
@export var toggle_mode_key: Key = KEY_G
@export var creative_ignore_reach_distance: bool = true
@export var creative_allow_place_in_air: bool = true
@export var creative_allow_break_bedrock: bool = true
@export var creative_prevent_player_overlap: bool = true

@export_group("Survival & Breaking Settings")
@export var reach_distance: float = 48.0
## Multiplier applied to block breaking speed (1.0 = normal, 2.0 = twice as fast)
@export_range(0.1, 20.0, 0.1) var mining_speed_multiplier: float = 1.0
## Cooldown in seconds while holding right-click so First Layer and Second Layer place cleanly one after another
@export_range(0.02, 1.0, 0.01) var place_repeat_delay: float = 0.16
## Pause after each broken block before mining the next one while holding left-click.
@export_range(0.0, 1.0, 0.01) var break_repeat_delay: float = 0.12
@export var prevent_player_overlap: bool = true
## When false, blocks can only be placed next to an existing block or background wall (like Terraria)
@export var allow_place_in_air: bool = false
## Set this to the Physics Layer your Player CharacterBody2D is on (default is Layer 1 = 1)
@export_flags_2d_physics var player_collision_mask: int = 1

const HealthScript := preload("res://scripts/health_bar.gd")
const UIScript := preload("res://scripts/ui_manager.gd")
const HotbarScript := preload("res://scripts/hotbar.gd")
const ItemDropScript := preload("res://scripts/item_drop.gd")

var hotbar: CanvasLayer
var terrain: TileMapLayer
var _held = AnimatedSprite2D.new()
var _swing_time: float = 0.0
var _place_time: float = 0.0
var _front_arm: Node2D
var _item_base: Vector2 = Vector2.ZERO
var ui: CanvasLayer
var rig: Node2D
var _stepped: Array[Vector2i] = []
var _trigger_ready: Dictionary = {} # trigger -> time it may fire again
var _hit_cell = Vector2i(999999, 0)
var _hit_timer: float = 0.0
var _throw_timer: float = 0.0
var bow_charge: float = 0.0
var _bow_timer: float = 0.0
var _glow_item: ItemData
var _glow: Node2D
var _fx: Node2D
var _known_cache: Array = []
var _item_cache: Dictionary = {}
var _default_crack: SpriteFrames
var health_bar: CanvasLayer
var _behaviors: Dictionary = {} # Resource -> ItemBehavior
var _last_item: ItemData
var _right_was_down: bool = false
var _wait_release: bool = false
var _front_arm_x: float = 0.0
var _block_items: Dictionary = {} # BlockData -> ItemData made for it
var hovered_cell: Vector2i = Vector2i.ZERO
var can_interact: bool = false

var _mining_cell: Vector2i = Vector2i(-99999, -99999)
var _mining_layer: int = 0
var _mining_elapsed: float = 0.0
var _mining_duration: float = 0.0
var _place_cooldown_timer: float = 0.0
var _break_cooldown_timer: float = 0.0


func _ready() -> void:
	if terrain_scene != null:
		var instance: Node = terrain_scene.instantiate()
		get_tree().current_scene.add_child.call_deferred(instance)

		if instance is TileMapLayer and instance.has_method("break_cell"):
			terrain = instance as TileMapLayer
		else:
			for child: Node in instance.find_children("*", "TileMapLayer", true, false):
				if child.has_method("break_cell"):
					terrain = child as TileMapLayer
					break

	await get_tree().process_frame
	add_to_group("player_builder")
	_folder_items = _load_folder(items_folder)
	if terrain != null:
		terrain.set("player", get_parent())
		_fx = preload("res://scripts/fx_pool.gd").new()
		_fx.unit = terrain.unit
		terrain.add_child(_fx)
		if terrain.has_signal("block_destroyed"):
			terrain.connect("block_destroyed", _on_block_destroyed)
		else:
			push_error("The tilemap runs an old script. Set its Script to res://scripts/world_gen.gd")
		var block_px: float = terrain.get("block_size")
		get_parent().set("block_size", block_px)
		get_parent().set("step_height", block_px + 0.5)
		if cursor != null:
			cursor.set("cursor_size", Vector2(block_px, block_px))
		_move_player_to_spawn()
		if camera != null and terrain.has_method("apply_camera_limits"):
			if camera_zoom > 0.0:
				camera.zoom = Vector2.ONE * camera_zoom
			terrain.call("apply_camera_limits", camera)
		_setup_hotbar()

	rig = get_parent().find_children("*", "Node2D", true, false).filter(func(n): return n is CharacterRig).pop_front()
	if rig != null:
		arm_point = null # the rig animates the arms
		if item_point == null:
			item_point = rig.front_arm

	if arm_point != null:
		_front_arm = arm_point.get_node_or_null("front_arm") as Node2D
		if _front_arm != null:
			_front_arm_x = _front_arm.position.x
	if item_point == null:
		item_point = get_parent().find_child("item_point") as Node2D
	if item_point != null:
		_item_base = item_point.position
	var holder: Node2D = item_point if item_point != null else arm_point
	if holder != null:
		_held.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		holder.add_child(_held)

	if breaking_sprite != null:
		breaking_sprite.top_level = true
		breaking_sprite.visible = false
		breaking_sprite.scale = breaking_sprite_scale
		_default_crack = breaking_sprite.sprite_frames
		if breaking_sprite.sprite_frames != null and breaking_sprite.sprite_frames.has_animation(breaking_animation):
			breaking_sprite.animation = breaking_animation
			breaking_sprite.stop()


## Puts the player on open ground, and holds them until the ground has loaded.
func _move_player_to_spawn() -> void:
	var body = get_parent() as CharacterBody2D
	var near: int = terrain.local_to_map(terrain.to_local(body.global_position)).x
	var cell: Vector2i = terrain.call("find_spawn_cell", near)
	body.set_physics_process(false)
	# Hitbox bottom is 18 px below the player's origin
	body.global_position = terrain.to_global(Vector2((cell.x + 0.5), cell.y) * 8.0 * terrain.unit) - Vector2(0, 19)
	body.velocity = Vector2.ZERO
	body.set("_peak_y", INF)
	if camera != null:
		camera.reset_smoothing()
	var chunk = Vector2i(floori(cell.x / 32.0), floori(cell.y / 32.0))
	while not terrain.get("loaded_chunks").has(chunk):
		await get_tree().process_frame
	await get_tree().physics_frame
	body.set_physics_process(true)


func _setup_hotbar() -> void:
	hotbar = HotbarScript.new()
	hotbar.terrain = terrain
	hotbar.style = ui_style if ui_style != null else UIStyle.new()
	hotbar.slot_texture = slot_texture
	hotbar.selected_texture = selected_texture
	hotbar.slot_keys = slot_keys
	hotbar.slot_px = slot_size
	hotbar.spacing = slot_spacing
	hotbar.ui_scale = ui_scale
	hotbar.anchor = hotbar_anchor
	hotbar.offset_px = hotbar_offset
	hotbar.storage_size = storage_slots
	hotbar.craft_size = crafting_grid_size
	hotbar.hand_craft_size = crafting_grid_size
	hotbar.recipes = recipes + _load_folder(recipes_folder)
	add_child(hotbar)
	ui = UIScript.new()
	ui.builder = self
	ui.hotbar = hotbar
	ui.columns = inventory_columns
	ui.inventory_anchor = inventory_anchor
	ui.inventory_offset = inventory_offset
	ui.panel_texture = panel_texture
	ui.inventory_key = inventory_key
	ui.menu_key = menu_key
	ui.menu_scene = menu_scene
	ui.inventory_attachment = inventory_attachment
	ui.layout_scene = inventory_layout_scene
	add_child(ui)
	health_bar = HealthScript.new()
	health_bar.player = get_parent()
	health_bar.full = heart_full
	health_bar.half = heart_half
	health_bar.empty = heart_empty
	health_bar.size_px = heart_size
	health_bar.anchor = heart_anchor
	health_bar.offset_px = heart_offset
	add_child(health_bar)
	get_parent().connect("died", _on_player_died, CONNECT_DEFERRED)
	for item: ItemData in _known_items():
		if item != null and item.block != null:
			if item.has_gravity:
				item.block.has_gravity = true
			terrain.call("register_block", item.block)
	for i in mini(starting_items.size(), 9):
		var item = starting_items[i]
		if item != null:
			hotbar.set_slot(i, item, mini(starting_count, item.max_stack))


func _item_for_block(block: BlockData) -> ItemData:
	if not _item_cache.has(block):
		_item_cache[block] = _find_item_for_block(block)
	return _item_cache[block]


func _find_item_for_block(block: BlockData) -> ItemData:
	if _known_cache.is_empty():
		_known_cache = _known_items()
	for item: ItemData in _known_cache:
		if item == null or item.block == null or item.block.atlas_coords != block.atlas_coords:
			continue
		if item.block.source_id == block.source_id or item.block.source_id < 0 or block.source_id < 0:
			return item
	if not _block_items.has(block):
		var item = ItemData.new()
		item.block = block
		item.frames = SpriteFrames.new()
		item.frames.add_frame(&"default", terrain.call("get_block_icon", block))
		_block_items[block] = item
	return _block_items[block]


func _spawn_drop(item: ItemData, at: Vector2) -> Node2D:
	var drop: Node2D = ItemDropScript.new()
	drop.item = item
	drop.terrain = terrain
	drop.player = get_parent()
	drop.hotbar = hotbar
	drop.builder = self
	drop.position = at
	terrain.add_child(drop)
	return drop


func _drop_selected() -> void:
	var item: ItemData = hotbar.get_item()
	if item == null:
		return
	var facing = _facing()
	var drop = _spawn_drop(item, terrain.to_local(global_position))
	drop.used = hotbar.wear[hotbar.selected]
	drop.pickup_delay = 1.2
	drop.velocity = Vector2(90.0 * facing, -80.0) * terrain.unit
	hotbar.consume_selected()


func _known_items() -> Array:
	var known: Array = []
	known.append_array(all_items)
	known.append_array(starting_items)
	known.append_array(_folder_items)
	for recipe in recipes:
		if recipe != null:
			known.append_array(recipe.ingredients)
			known.append(recipe.result)
	return known


func _load_folder(path: String) -> Array:
	var found: Array = []
	for file in DirAccess.get_files_at(path):
		var res = load(path.path_join(file.trim_suffix(".remap")))
		if res != null:
			found.append(res)
	return found


func _drop_loot(block: BlockData, at: Vector2) -> void:
	var tool: ItemData = hotbar.get_item()
	var tier = tool.tool_tier if tool != null and tool.tool_type == ItemData.Tool.PICKAXE else 0
	if tier < block.required_tier:
		return
	var own = _item_for_block(block)
	if not own.custom_drops.is_empty():
		_roll(own.custom_drops, own, at)
		return
	var replacement = _drop_target(block.drop_item, block.drop_item_file)
	if replacement != null:
		_spawn_drop(replacement, at).count = block.drop_count
	elif block.drop_self:
		_spawn_drop(own, at)
	_roll(block.extra_drops, own, at)


func _roll(entries: Array, own: ItemData, at: Vector2) -> void:
	for entry: LootEntry in entries:
		if entry != null and randf() < entry.chance:
			var target = _drop_target(entry.item, entry.item_file)
			_spawn_drop(target if target != null else own, at).count = entry.count


func _chip_texture(block: BlockData) -> Texture2D:
	return terrain.call("get_block_icon", block)


## Every effect goes through here. With no settings a default burst is used.
func spawn_fx(settings: ParticleSettings, at: Vector2, texture: Texture2D = null) -> void:
	if settings == null:
		settings = ParticleSettings.new()
	if settings.scene == null:
		if _fx != null:
			_fx.emit(settings, at, texture)
		return
	var node = settings.scene.instantiate() as Node2D
	if node == null:
		return
	node.position = at
	node.scale = Vector2.ONE * terrain.unit
	node.z_index = 3
	terrain.add_child(node)
	if node is CPUParticles2D or node is GPUParticles2D:
		node.set("one_shot", true)
		node.set("emitting", true)
	get_tree().create_timer(maxf(settings.lifetime, 0.1) + 1.0).timeout.connect(node.queue_free)


## Called by the world for every destroyed block, whatever destroyed it.
func _on_block_destroyed(cell: Vector2i, block: BlockData) -> void:
	var at: Vector2 = terrain.map_to_local(cell)
	var settings: ParticleSettings = block.break_fx
	if settings == null and (block.break_particles != null or default_break_particles != null):
		settings = ParticleSettings.new()
		settings.scene = block.break_particles if block.break_particles != null else default_break_particles
	if settings == null:
		settings = ParticleSettings.new()
		settings.amount = particle_amount
	spawn_fx(settings, at, _chip_texture(block))
	_play_sound(block.break_sound, at)


func spawn_item_fx(item: ItemData, at: Vector2) -> void:
	var settings: ParticleSettings = item.destroy_fx if item.destroy_fx != null else default_destroy_fx
	spawn_fx(settings, at, item.get_icon())


func _play_sound(stream: AudioStream, at: Vector2) -> void:
	if stream == null:
		return
	var audio = AudioStreamPlayer2D.new()
	audio.stream = stream
	audio.position = at
	terrain.add_child(audio)
	audio.finished.connect(audio.queue_free)
	audio.play()


func _explosion_effects(item: ItemData, at: Vector2) -> void:
	var settings: ParticleSettings = item.explosion_fx
	if settings == null and item.block != null:
		settings = item.block.explosion_fx
	if settings == null:
		settings = default_explosion_fx
	if settings != null:
		spawn_fx(settings, at)
		return
	# built-in fire and smoke
	for look in [[Color(1, 0.85, 0.3), Color(1, 0.25, 0.05, 0), 40, 90.0, -20.0], [Color(0.4, 0.4, 0.4, 0.9), Color(0.15, 0.15, 0.15, 0), 30, 35.0, -40.0]]:
		var fx = ParticleSettings.new()
		fx.colors = Gradient.new()
		fx.colors.set_color(0, look[0])
		fx.colors.set_color(1, look[1])
		fx.amount = look[2]
		fx.speed_max = look[3]
		fx.gravity = Vector2(0, look[4])
		fx.lifetime = 0.8
		fx.size_min = 2.0
		fx.size_max = 5.0
		fx.area = item.explosion_size * 3.0
		spawn_fx(fx, at)


## True while the held throwable is using its mouse button.
## True while the held bow is using its mouse button. Releasing shoots.
func _update_bow(delta: float) -> bool:
	_bow_timer -= delta
	var item: ItemData = hotbar.get_item()
	var player = get_parent()
	if item == null or not item.is_bow:
		bow_charge = 0.0
		player.set("speed_multiplier", 1.0)
		return false
	var button = MOUSE_BUTTON_LEFT if item.bow_button == 0 else MOUSE_BUTTON_RIGHT
	var held_down = Input.is_mouse_button_pressed(button)
	var slot = _find_ammo(item)
	if held_down and _bow_timer <= 0.0 and (slot >= 0 or is_creative_mode):
		bow_charge = minf(bow_charge + delta / item.draw_time, 1.0)
		player.set("speed_multiplier", item.draw_walk_speed)
		return true
	if bow_charge > 0.0:
		if not held_down and bow_charge >= item.min_draw:
			_shoot(item, slot)
		bow_charge = 0.0
		player.set("speed_multiplier", 1.0)
	return held_down


func _find_ammo(bow: ItemData) -> int:
	if bow.ammo_item == null:
		return -1
	if not bow.ammo_item.is_throwable:
		push_warning("Ammo %s needs Is Throwable turned on" % bow.ammo_item.item_name)
		return -1
	for i in 9 + hotbar.storage_size:
		if hotbar.items[i] == bow.ammo_item:
			return i
	return -1


func _shoot(bow: ItemData, slot: int) -> void:
	if bow.ammo_item == null or not bow.ammo_item.is_throwable:
		return
	var aim: Vector2 = (terrain.get_local_mouse_position() - terrain.to_local(global_position)).normalized()
	var speed = lerpf(bow.arrow_speed_min, bow.arrow_speed_max, bow_charge) * terrain.unit
	for n in bow.arrows_per_shot:
		var arrow: Node2D = preload("res://scripts/thrown_item.gd").new()
		arrow.item = bow.ammo_item
		arrow.builder = self
		arrow.terrain = terrain
		arrow.position = terrain.to_local(global_position)
		var turn = deg_to_rad((n - (bow.arrows_per_shot - 1) * 0.5) * bow.spread_degrees)
		arrow.velocity = aim.rotated(turn) * speed
		terrain.add_child(arrow)
	_bow_timer = bow.bow_cooldown
	_play_sound(bow.shot_sound, terrain.to_local(global_position))
	if bow.consume_ammo and not is_creative_mode and slot >= 0:
		hotbar.set_slot(slot, hotbar.items[slot], hotbar.counts[slot] - 1, hotbar.wear[slot])
	if not is_creative_mode:
		hotbar.wear_selected()


func _update_throw(delta: float) -> bool:
	_throw_timer -= delta
	var item: ItemData = hotbar.get_item()
	if item == null or not item.is_throwable:
		return false
	var button = MOUSE_BUTTON_LEFT if item.throw_button == 0 else MOUSE_BUTTON_RIGHT
	if not Input.is_mouse_button_pressed(button):
		return false
	if _throw_timer > 0.0:
		return true
	_throw_timer = item.throw_cooldown
	var thrown: Node2D = preload("res://scripts/thrown_item.gd").new()
	thrown.item = item
	thrown.builder = self
	thrown.terrain = terrain
	thrown.position = terrain.to_local(global_position)
	thrown.velocity = (terrain.get_local_mouse_position() - thrown.position).normalized() * item.throw_speed * terrain.unit
	terrain.add_child(thrown)
	if rig != null:
		rig.play_animation(item.throw_animation)
	fire_triggers(5, terrain.local_to_map(thrown.position), null, item)
	if item.consume_on_throw and not is_creative_mode:
		hotbar.consume_selected()
	return true


func land_thrown(thrown: Node2D, at: Vector2) -> void:
	var item: ItemData = thrown.item
	fire_triggers(6, terrain.local_to_map(at), null, item)
	match item.on_land:
		0:
			_spawn_drop(item, at)
		1:
			spawn_item_fx(item, at)
		2:
			thrown.position = at
			explode(thrown)
		3:
			return # stays where it hit
	thrown.queue_free()


## Runs the BlockData and ItemData triggers for one event.
func fire_triggers(event: int, cell: Vector2i, block: BlockData, item: ItemData) -> void:
	var all: Array = block.triggers.duplicate() if block != null else []
	if item != null:
		all.append_array(item.triggers)
		if _behavior(item) != null:
			_behavior(item).on_trigger(self, cell, event)
	if _behavior(block) != null:
		_behavior(block).on_trigger(self, cell, event)
	var now = Time.get_ticks_msec() / 1000.0
	for trigger: Resource in all:
		if trigger != null and trigger.event == event and now >= _trigger_ready.get(trigger, 0.0):
			_trigger_ready[trigger] = now + trigger.cooldown
			_run_trigger(trigger, cell)


func _run_trigger(trigger: Resource, cell: Vector2i) -> void:
	var player = get_parent() as CharacterBody2D
	var at: Vector2 = terrain.map_to_local(cell)
	if trigger.animation != &"" and rig != null:
		rig.play_animation(trigger.animation)
	if trigger.sound != null:
		var audio = AudioStreamPlayer2D.new()
		audio.stream = trigger.sound
		audio.position = at
		terrain.add_child(audio)
		audio.finished.connect(audio.queue_free)
		audio.play()
	if trigger.spawn_scene != null:
		var node = trigger.spawn_scene.instantiate() as Node2D
		if node != null:
			node.position = at
			terrain.add_child(node)
	if trigger.open_menu != null:
		ui.open_menu(trigger.open_menu)
	if trigger.damage > 0:
		player.call("damage", trigger.damage)
	if trigger.heal > 0:
		player.call("heal", trigger.heal)
	if trigger.launch != Vector2.ZERO:
		player.velocity = trigger.launch
	if trigger.remove_block or trigger.replace_with != null:
		terrain.call("destroy_front_cell", cell)
		if trigger.replace_with != null:
			terrain.call("register_block", trigger.replace_with)
			terrain.call("place_cell", cell, trigger.replace_with)


## Fires "Stepped" for the cell at your feet and the one under them.
func _check_stepped() -> void:
	var feet: Vector2 = get_parent().global_position + Vector2(0, 17)
	var cells: Array[Vector2i] = [
		terrain.local_to_map(terrain.to_local(feet)),
		terrain.local_to_map(terrain.to_local(feet + Vector2(0, 3))),
	]
	for cell in cells:
		if not _stepped.has(cell) and terrain.call("has_second_layer_cell", cell):
			var block: BlockData = terrain.call("get_drop_block", cell)
			if block != null:
				fire_triggers(0, cell, block, _item_for_block(block))
	_stepped = cells


## A drop can be given as a resource or as a file path.
func _drop_target(item: ItemData, file: String) -> ItemData:
	if item != null:
		return item
	return load(file) as ItemData if file != "" else null


func drop_stack_at(item: ItemData, at: Vector2) -> void:
	_spawn_drop(item, at)


func _light_fuse(item: ItemData, at: Vector2, placed: bool, fuse: float) -> Node2D:
	var lit: Node2D = preload("res://scripts/lit_explosive.gd").new()
	lit.item = item
	lit.builder = self
	lit.terrain = terrain
	lit.fuse = fuse
	lit.placed = placed
	lit.position = at
	terrain.add_child(lit)
	return lit


## Lights a placed explosive block. The block itself becomes the flashing entity.
func _ignite_cell(cell: Vector2i, item: ItemData, fuse: float) -> void:
	var block: BlockData = terrain.call("get_drop_block", cell)
	terrain.call("remove_front_cell", cell)
	var falls = block != null and block.fall_when_ignited
	_light_fuse(item, terrain.map_to_local(cell), not falls, fuse)


func explode(source: Node2D) -> void:
	var item: ItemData = source.item
	_explosion_effects(item, source.position)
	var reach = (item.explosion_size + 2) * 8.0 * terrain.unit
	for drop in get_tree().get_nodes_in_group("item_drop"):
		var away: Vector2 = drop.position - source.position
		if away.length() > reach:
			continue
		if item.destroys_items:
			spawn_item_fx(drop.item, drop.position)
			drop.queue_free()
		elif drop.item.can_be_knocked:
			var strength = 1.0 - away.length() / reach
			drop.knock((away.normalized() * item.knock_force + Vector2(0, -item.knock_up)) * strength * terrain.unit)
	var radius = item.explosion_size
	var center = terrain.local_to_map(source.position)
	for dx in range(-radius, radius + 1):
		for dy in range(-radius, radius + 1):
			if dx * dx + dy * dy > radius * radius:
				continue
			var cell = center + Vector2i(dx, dy)
			var block: BlockData = terrain.call("get_drop_block", cell)
			if block == null:
				continue
			var other = _item_for_block(block)
			if other.is_explosive and terrain.call("has_second_layer_cell", cell):
				_ignite_cell(cell, other, randf_range(0.2, 0.6)) # chain reaction
				continue
			for layer in 2: # front block, then the wall behind it
				block = terrain.call("get_drop_block", cell)
				if block != null and terrain.call("break_cell", cell, false) and randf() < 0.3:
					_drop_loot(block, terrain.map_to_local(cell))
	if item.block_after_explosion != null:
		terrain.call("register_block", item.block_after_explosion)
		terrain.call("place_cell", center, item.block_after_explosion)
	var player = get_parent() as Node2D
	var distance: float = terrain.to_local(player.global_position).distance_to(source.position) / (8.0 * terrain.unit)
	if distance < radius + 1.0:
		player.call("damage", ceili(explosion_damage * (1.0 - distance / (radius + 1.0))))
	if distance < radius + 2.0:
		var away: Vector2 = terrain.to_local(player.global_position) - source.position
		var strength = 1.0 - distance / (radius + 2.0)
		var side = signf(away.x) if absf(away.x) > 1.0 else 1.0
		player.call("apply_knockback", Vector2(side * item.knock_force, -item.knock_up) * strength)


## Respawn with full health. Items are kept.
func _on_player_died() -> void:
	ui.close()
	get_parent().call("reset_health")
	_move_player_to_spawn()


func drop_stack(item: ItemData, amount: int, used: int) -> void:
	var drop = _spawn_drop(item, terrain.to_local(global_position))
	drop.count = amount
	drop.used = used
	drop.pickup_delay = 1.2
	drop.velocity = Vector2(90.0 * _facing(), -80.0) * terrain.unit


func _behavior(res: Resource) -> ItemBehavior:
	if res == null or res.get("behavior") == null:
		return null
	if not _behaviors.has(res):
		var script: Script = res.get("behavior")
		_behaviors[res] = script.new() as ItemBehavior
	return _behaviors[res]


func _facing() -> float:
	return get_parent().get("facing")


func _update_hand(delta: float) -> void:
	var item: ItemData = hotbar.get_item()
	var facing = _facing()

	if item != _last_item:
		if _behavior(_last_item) != null:
			_behavior(_last_item).on_deselected(self)
		if _behavior(item) != null:
			_behavior(item).on_selected(self)
		_last_item = item
	if _behavior(item) != null:
		_behavior(item).on_held(self, delta)

	var overlay: Node = terrain.get("lighting_overlay")
	if overlay != null:
		var lights: Array[Vector4] = [] # x, y (local pixels), radius (tiles), strength
		if item != null and item.held_light_strength > 0.0:
			var at = terrain.to_local(global_position)
			lights.append(Vector4(at.x, at.y, item.held_light_radius, item.held_light_strength))
		for node in get_tree().get_nodes_in_group("item_drop"):
			if lights.size() < 32 and node.item.dropped_light_strength > 0.0:
				lights.append(Vector4(node.position.x, node.position.y, node.item.dropped_light_radius, node.item.dropped_light_strength))
		overlay.call("set_dynamic_lights", lights)

	if rig != null:
		_held.flip_h = false
		_held.position = item_position_right
		_held.rotation_degrees = item_rotation_right
	elif item_point != null:
		var base = Vector2(absf(_item_base.x) * signf(_item_base.x) * facing, _item_base.y)
		item_point.position = base + (item_position_right if facing > 0.0 else item_position_left)
	elif arm_point != null:
		_held.position = item_position_right if facing > 0.0 else item_position_left
	if rig == null and item_point != null:
		_held.position = Vector2.ZERO

	_held.visible = item != null and item.frames != null and item.frames.has_animation(item.animation)
	if _held.visible:
		if _held.sprite_frames != item.frames or _held.animation != item.animation:
			_held.sprite_frames = item.frames
			_held.play(item.animation)
		var width = item.get_icon().get_width() if item.get_icon() != null else 8
		_held.scale = Vector2.ONE * (held_item_size if item.block != null else held_tool_size) / maxf(width, 1.0)
		if rig == null:
			_held.rotation_degrees = item_rotation_right if facing > 0.0 else item_rotation_left
			_held.flip_h = facing < 0.0
		# per item position, size and rotation
		var mirror = 1.0 if rig != null else facing
		_held.position += Vector2(item.held_offset.x * mirror, item.held_offset.y)
		_held.scale *= item.held_scale
		_held.rotation_degrees += item.held_rotation * mirror
		if item.is_bow and item.bow_frames != null and item.bow_frames.has_animation(item.bow_animation):
			if bow_charge > 0.0:
				_held.sprite_frames = item.bow_frames
				_held.animation = item.bow_animation
				_held.stop()
				_held.frame = int(bow_charge * (item.bow_frames.get_frame_count(item.bow_animation) - 1))
			elif _held.sprite_frames == item.frames:
				_held.frame = 0
	var glowing = item if item != null and item.can_glow and item.glow_when_held else null
	if glowing != _glow_item:
		_glow_item = glowing
		if _glow != null:
			_glow.queue_free()
			_glow = null
		if glowing != null:
			_glow = preload("res://scripts/glow.gd").new()
			_glow.item = glowing
			_held.add_child(_glow)

	if arm_point == null:
		return
	arm_point.position = arm_position_right if facing > 0.0 else arm_position_left
	if _front_arm != null:
		_front_arm.position.x = _front_arm_x * facing

	var angle = 0.0
	if _place_time > 0.0:
		_place_time -= delta
		var custom = item != null and item.custom_swing
		var duration = item.use_duration if custom else place_duration
		angle = (item.use_angle if custom else place_angle) * sin(PI * clampf(1.0 - _place_time / duration, 0.0, 1.0))
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not ui.is_open():
		var custom = item != null and item.custom_swing
		_swing_time += delta * (item.swings_per_second if custom else break_swings_per_second)
		angle = lerpf(item.swing_from_angle if custom else break_from_angle,
				item.swing_to_angle if custom else break_to_angle, pingpong(_swing_time * 2.0, 1.0))
	else:
		_swing_time = 0.0
	arm_point.rotation_degrees = -angle * facing


## Breaks a cell and, in Survival, drops the block as an item.
func _break_and_drop(cell: Vector2i, allow_bedrock: bool) -> bool:
	var block: BlockData = terrain.call("get_drop_block", cell)
	if not terrain.call("break_cell", cell, allow_bedrock):
		return false
	if block != null:
		fire_triggers(2, cell, block, _item_for_block(block))
	for res: Resource in [hotbar.get_item(), block]:
		if _behavior(res) != null:
			_behavior(res).on_broken(self, cell)
	if not is_creative_mode:
		if block != null:
			_drop_loot(block, terrain.map_to_local(cell))
		var tool: ItemData = hotbar.get_item()
		hotbar.wear_selected()
		if tool != null and hotbar.get_item() == null:
			spawn_item_fx(tool, terrain.to_local(get_parent().global_position)) # it broke
	return true


func _unhandled_input(event: InputEvent) -> void:
	if hotbar != null and not ui.is_open() and event is InputEventKey and event.pressed and not event.echo and event.keycode == drop_key:
		_drop_selected()
	if toggle_mode_key != KEY_NONE and event is InputEventKey:
		var key_event: InputEventKey = event as InputEventKey
		if key_event.pressed and not key_event.echo and key_event.keycode == toggle_mode_key:
			is_creative_mode = not is_creative_mode


func _process(delta: float) -> void:
	if terrain == null or hotbar == null:
		return
	get_parent().set("can_fly", is_creative_mode)
	_check_stepped()
	get_parent().set("invulnerable", is_creative_mode)
	health_bar.visible = not is_creative_mode
	_update_hand(delta)

	var busy: bool = ui.is_open()
	get_parent().set("input_enabled", not busy)
	if busy:
		_wait_release = true
	elif not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_wait_release = false
	if _wait_release:
		_reset_mining()
		return
	if _update_bow(delta) or _update_throw(delta):
		_reset_mining()
		return

	if _place_cooldown_timer > 0.0:
		_place_cooldown_timer = maxf(0.0, _place_cooldown_timer - delta)
	if _break_cooldown_timer > 0.0:
		_break_cooldown_timer = maxf(0.0, _break_cooldown_timer - delta)

	var mouse_world: Vector2 = get_global_mouse_position()
	hovered_cell = terrain.local_to_map(terrain.to_local(mouse_world))

	var cell_center: Vector2 = terrain.to_global(terrain.map_to_local(hovered_cell))
	var in_bounds: bool = terrain.call("is_within_world_bounds", hovered_cell) as bool
	var within_reach: bool = (is_creative_mode and creative_ignore_reach_distance) or (global_position.distance_to(cell_center) <= reach_distance * float(terrain.get("block_size")) / 8.0)
	can_interact = in_bounds and within_reach

	if not can_interact:
		_reset_mining()
		_update_cursor_visual(cell_center, false)
		return

	# Left-click to mine/break block (Second Layer first, then First Layer)
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if _break_cooldown_timer <= 0.0:
			_process_breaking(hovered_cell, delta)
		else:
			_reset_mining()
	else:
		_reset_mining()
		_break_cooldown_timer = 0.0

	# Right-click to place block (First Layer first if empty, then Second Layer on next placement)
	var right_down = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)
	if right_down and not _right_was_down and _try_use(hovered_cell):
		_place_cooldown_timer = INF # until the button is released
	_right_was_down = right_down

	if right_down:
		var just_clicked: bool = Input.is_action_just_pressed("mouse_right") if InputMap.has_action("mouse_right") else false
		if just_clicked or _place_cooldown_timer <= 0.0:
			if _try_place_sequential(hovered_cell, cell_center):
				_place_cooldown_timer = place_repeat_delay
	else:
		_place_cooldown_timer = 0.0

	var current_progress: float = 0.0
	if _mining_duration > 0.0:
		current_progress = clampf(_mining_elapsed / _mining_duration, 0.0, 1.0)
	_update_cursor_visual(cell_center, true, current_progress)


func _update_cursor_visual(cell_center: Vector2, valid: bool, progress: float = 0.0) -> void:
	if cursor == null:
		return
	if cursor.has_method("update_cursor"):
		cursor.call("update_cursor", cell_center, valid)
	if cursor.has_method("set_mining_progress"):
		cursor.call("set_mining_progress", progress)
	_update_breaking_sprite(cell_center, progress, valid and _mining_elapsed > 0.0)


func _update_breaking_sprite(cell_center: Vector2, progress: float, active: bool) -> void:
	if breaking_sprite == null:
		return
	if not active or breaking_sprite.sprite_frames == null:
		breaking_sprite.visible = false
		return
	if not breaking_sprite.sprite_frames.has_animation(breaking_animation):
		breaking_sprite.visible = false
		return

	var frame_count: int = breaking_sprite.sprite_frames.get_frame_count(breaking_animation)
	if frame_count <= 0:
		breaking_sprite.visible = false
		return

	var time = Time.get_ticks_msec() / 1000.0
	var block: BlockData = terrain.call("get_drop_block", terrain.local_to_map(terrain.to_local(cell_center)))
	var frames: SpriteFrames = block.crack_frames if block != null and block.crack_frames != null else _default_crack
	if frames.has_animation(breaking_animation):
		breaking_sprite.sprite_frames = frames
		frame_count = frames.get_frame_count(breaking_animation)
	breaking_sprite.modulate = crack_tint * (block.crack_tint if block != null else Color.WHITE)
	breaking_sprite.scale = breaking_sprite_scale * (1.0 + crack_pulse * sin(time * 30.0))
	breaking_sprite.global_position = cell_center + crack_offset + Vector2(sin(time * 67.0), cos(time * 53.0)) * crack_shake
	breaking_sprite.animation = breaking_animation
	breaking_sprite.stop()
	var frame_index: int = mini(frame_count - 1, int(floor(clampf(progress, 0.0, 1.0) * float(frame_count))))
	if progress >= 1.0:
		frame_index = frame_count - 1
	breaking_sprite.frame = frame_index
	breaking_sprite.visible = true


func _process_breaking(cell: Vector2i, delta: float) -> void:
	if cell != _hit_cell:
		_hit_cell = cell
		var struck: BlockData = terrain.call("get_drop_block", cell)
		if struck != null:
			fire_triggers(4, cell, struck, _item_for_block(struck))
	var allow_bedrock: bool = is_creative_mode and creative_allow_break_bedrock
	var can_break: bool = terrain.call("can_break_cell", cell, allow_bedrock) as bool
	if not can_break:
		_reset_mining()
		return

	if is_creative_mode:
		var did_break_creative: bool = _break_and_drop(cell, allow_bedrock)
		if did_break_creative:
			_break_cooldown_timer = break_repeat_delay
		_reset_mining()
		return

	var target_layer: int = terrain.call("get_target_break_layer", cell) as int
	if cell != _mining_cell or target_layer != _mining_layer:
		_mining_cell = cell
		_mining_layer = target_layer
		_mining_elapsed = 0.0
		_mining_duration = terrain.call("get_block_durability_at", cell) as float

	var speed: float = maxf(0.05, mining_speed_multiplier)
	var item: ItemData = hotbar.get_item()
	if item != null and item.tool_type != ItemData.Tool.NONE and item.tool_type == terrain.call("get_preferred_tool", cell):
		speed *= item.mining_speed
	_mining_elapsed += delta * speed
	_hit_timer -= delta
	var mined: BlockData = terrain.call("get_drop_block", cell)
	if mined != null and hit_particle_interval > 0.0 and _hit_timer <= 0.0:
		_hit_timer = hit_particle_interval
		var chips = ParticleSettings.new()
		chips.amount = 3
		chips.lifetime = 0.3
		spawn_fx(chips, terrain.map_to_local(cell), _chip_texture(mined))
		_play_sound(mined.hit_sound, terrain.map_to_local(cell))
	var progress: float = clampf(_mining_elapsed / maxf(0.05, _mining_duration), 0.0, 1.0)
	mining_progress_changed.emit(_mining_cell, progress, true)
	var effect_center: Vector2 = terrain.to_global(terrain.map_to_local(cell))
	_update_breaking_sprite(effect_center, progress, true)
	if _mining_elapsed >= _mining_duration:
		var did_break: bool = _break_and_drop(cell, allow_bedrock)
		if did_break:
			_break_cooldown_timer = break_repeat_delay
		_reset_mining()


func _reset_mining() -> void:
	if _mining_elapsed > 0.0 or _mining_layer != 0:
		var prev_cell: Vector2i = _mining_cell
		_mining_cell = Vector2i(-99999, -99999)
		_mining_layer = 0
		_mining_elapsed = 0.0
		_mining_duration = 0.0
		mining_progress_changed.emit(prev_cell, 0.0, false)
	if breaking_sprite != null:
		breaking_sprite.visible = false


## Interactable blocks and custom items react to a right-click before placing.
func _try_use(cell: Vector2i) -> bool:
	var block: BlockData = terrain.call("get_drop_block", cell)
	if block != null and block.interactable and not Input.is_key_pressed(KEY_SHIFT):
		var player_pos = terrain.to_local(get_parent().global_position + Vector2(0, 8))
		if player_pos.distance_to(terrain.map_to_local(cell)) <= block.interact_range * 8.0 * terrain.unit:
			if rig != null:
				rig.play_animation(block.interact_animation)
			var logic = _behavior(block)
			if logic != null and logic.on_interact(self, cell):
				return true
			if block.crafting_grid >= 2:
				ui.open_crafting(block.crafting_grid, block.station)
				return true
			if block.interact_menu != null:
				ui.open_menu(block.interact_menu)
				return true
	var held: ItemData = hotbar.get_item()
	if block != null:
		fire_triggers(1, cell, block, _item_for_block(block))
		block = terrain.call("get_drop_block", cell) # a trigger may have changed it
	if block != null and not Input.is_key_pressed(KEY_SHIFT) and terrain.call("has_second_layer_cell", cell):
		var target = _item_for_block(block)
		var near: bool = terrain.to_local(global_position).distance_to(terrain.map_to_local(cell)) <= 40.0 * terrain.unit
		if near and target.is_explosive and target.ignitable:
			_ignite_cell(cell, target, target.fuse_seconds)
			return true
	if held != null and held.is_explosive and held.block == null:
		var thrown = _light_fuse(held, terrain.to_local(global_position), false, held.fuse_seconds)
		thrown.velocity = (terrain.get_local_mouse_position() - thrown.position).limit_length(60.0 * terrain.unit) * 3.0
		if not is_creative_mode:
			hotbar.consume_selected()
		return true
	var item_logic = _behavior(hotbar.get_item())
	return item_logic != null and item_logic.on_use(self, cell)


func _try_place_sequential(cell: Vector2i, cell_center: Vector2) -> bool:
	var item: ItemData = hotbar.get_item()
	if item == null or item.block == null:
		return false

	# Blocks replace grass and other plants
	if terrain.call("has_second_layer_cell", cell) and not item.block.is_plant:
		var existing: BlockData = terrain.call("get_drop_block", cell)
		if existing != null and existing.is_plant:
			terrain.call("destroy_front_cell", cell)
	var layer: int = terrain.call("get_next_placement_layer", cell)
	if item.place_layer == ItemData.PlaceLayer.FIRST_ONLY:
		layer = 0 if terrain.call("has_cell", cell) else 1
	elif item.place_layer == ItemData.PlaceLayer.SECOND_ONLY:
		layer = 0 if terrain.call("has_second_layer_cell", cell) else 2
	if layer == 0:
		return false

	if item.block.needs_soil:
		var below: BlockData = terrain.call("get_drop_block", cell + Vector2i.DOWN)
		if not terrain.call("has_second_layer_cell", cell + Vector2i.DOWN) or below == null or not below.is_soil:
			return false

	if item.requires_wall and not terrain.call("has_first_layer_cell", cell):
		return false

	var allow_air: bool = creative_allow_place_in_air if is_creative_mode else allow_place_in_air
	if not allow_air and not terrain.call("has_adjacent_support", cell):
		return false
	var check_overlap: bool = creative_prevent_player_overlap if is_creative_mode else prevent_player_overlap
	if layer == 2 and item.block.solid and check_overlap and is_overlapping_player(cell_center):
		return false

	var method = "place_first_layer_cell" if layer == 1 else "place_cell"
	if not terrain.call(method, cell, item.block):
		return false
	_place_time = item.use_duration if item.custom_swing else place_duration
	if rig != null:
		rig.play_animation(item.place_animation)
	fire_triggers(3, cell, item.block, item)
	if item.is_explosive and not item.ignitable and layer == 2:
		_ignite_cell.call_deferred(cell, item, item.fuse_seconds)
	for res: Resource in [item, item.block]:
		if _behavior(res) != null:
			_behavior(res).on_placed(self, cell)
	if not is_creative_mode:
		hotbar.consume_selected()
	return true


func is_overlapping_player(cell_center: Vector2) -> bool:
	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()

	var box: RectangleShape2D = RectangleShape2D.new()
	var t_size: int = terrain.get("tile_size") as int
	var size: float = float(t_size) * terrain.global_scale.x - 1.0 # world size of a cell
	box.size = Vector2(size, size)

	query.shape = box
	query.transform = Transform2D(0.0, cell_center)
	query.collision_mask = player_collision_mask
	query.collide_with_bodies = true
	query.collide_with_areas = false

	# Only the player counts; neighbouring terrain must not block placing
	for hit in space_state.intersect_shape(query, 16):
		if hit.collider == get_parent():
			return true
	return false
