class_name BlockData
extends Resource

@export var block_name: String = "New Block"
@export var source_id: int = 0
@export var atlas_coords: Vector2i = Vector2i.ZERO

@export_group("Durability & Breaking")
## Base time in seconds to break this block in Survival Mode (at 1.0x mining speed)
@export_range(0.05, 60.0, 0.05) var durability: float = 0.5

## Tool that mines this block faster
@export_enum("None", "Pickaxe", "Axe", "Shovel", "Sword") var preferred_tool: int = 0

@export_group("World Rules")
## Off = no collision and light passes (torch, sapling)
@export var solid: bool = true
@export var is_soil: bool = false
@export var has_gravity: bool = false
@export var needs_soil: bool = false
## Seconds for a sapling to grow. 0 = does not grow
@export var grow_time: float = 0.0

@export_group("Wind")
@export var is_leaves: bool = false
## How far the tile sways, in pixels
@export_range(0.0, 3.0, 0.05) var sway_strength: float = 0.6
@export_range(0.0, 8.0, 0.1) var sway_speed: float = 1.8

@export_group("Plant")
## Grass and flowers: sways in wind (Sway Strength/Speed above) and bends around the player
@export var is_plant: bool = false
@export_range(0.0, 8.0, 0.5) var bend_strength: float = 4.0
@export_range(2.0, 32.0, 1.0) var bend_radius: float = 10.0

@export_group("Ignition")
## A lit explosive block drops like sand
@export var fall_when_ignited: bool = false

@export_group("Triggers")
@export var triggers: Array[Resource] = []
## Played when the player right-clicks this interactable block
@export var interact_animation: StringName = &"interact"

@export_group("Break Look")
## Crack animation for this block only (uses the same animation name)
@export var crack_frames: SpriteFrames
@export var crack_tint: Color = Color.WHITE
@export var hit_sound: AudioStream
@export var break_sound: AudioStream

@export_group("Particles")
@export var break_fx: ParticleSettings
@export var explosion_fx: ParticleSettings
## Your own particle scene for this block (optional)
@export var break_particles: PackedScene

@export_group("Drops")
## Minimum pickaxe tier needed to get a drop (0 = none). Wood/Gold 1, Copper 2, Iron 3, Diamond 4
@export_range(0, 4) var required_tier: int = 0
@export var drop_self: bool = true
## Replaces the block itself as the drop
@export var drop_item: ItemData
## Use this instead if Godot says "Recursion detected"
@export_file("*.tres") var drop_item_file: String = ""
@export var drop_count: int = 1
@export var extra_drops: Array[LootEntry] = []

@export_group("Interaction")
## Right-click while nearby to use it (hold Shift to place against it instead)
@export var interactable: bool = false
@export_range(1.0, 10.0, 0.5) var interact_range: float = 4.0
## 0 = not a crafting station, 2 = 2x2, 3 = 3x3
@export_range(0, 3) var crafting_grid: int = 0
## Recipes with this station name can be made here
@export var station: StringName = &""
@export var interact_menu: PackedScene

@export_group("")
## Optional script that extends ItemBehavior
@export var behavior: Script

@export_group("Procedural Generation")
## Minimum depth (in 8x8 tiles) below the surface where this block can spawn
@export var min_depth: int = 10
## Maximum depth (in 8x8 tiles) below the surface where this block can spawn
@export var max_depth: int = 999
## Noise threshold (-1.0 to 1.0). Higher = rarer/smaller veins
@export_range(-1.0, 1.0) var spawn_threshold: float = 0.6
## Unique X-offset so this block's veins don't overlap with other blocks
@export var noise_offset: float = 0.0

@export_group("Lighting")
## Enable this for torches, lamps, glowing ores, etc.
@export var emits_light: bool = false
@export_range(1, 15, 1) var light_strength: int = 15
## Maximum Manhattan distance in tiles.
@export_range(1, 32, 1) var light_radius: int = 8
