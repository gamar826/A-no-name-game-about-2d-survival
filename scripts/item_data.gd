class_name ItemData
extends Resource

enum PlaceLayer { BOTH, FIRST_ONLY, SECOND_ONLY }
enum Tool { NONE, PICKAXE, AXE, SHOVEL, SWORD }

@export var item_name: String = "Item"
## SpriteFrames made from item_atlas.png, one animation per item
@export var frames: SpriteFrames
@export var animation: StringName = &"default"
@export_range(1, 999) var max_stack: int = 64

## Optional script that extends ItemBehavior
@export var behavior: Script

@export_group("Placing")
## Leave empty if the item cannot be placed
@export var block: BlockData
@export var place_layer: PlaceLayer = PlaceLayer.BOTH

@export_group("Tool")
@export var tool_type: Tool = Tool.NONE
@export_range(0, 4) var tool_tier: int = 0
@export var heal_amount: int = 0
@export_range(0.1, 50.0, 0.1) var mining_speed: float = 1.0
@export var damage: float = 1.0
## Number of uses. 0 = never wears out
@export var max_durability: int = 0

@export_group("Swing (overrides player_builder)")
@export var custom_swing: bool = false
@export var swing_from_angle: float = 40.0
@export var swing_to_angle: float = 120.0
@export var swings_per_second: float = 4.0
@export var use_angle: float = 90.0
@export var use_duration: float = 0.18

@export_group("Break Drops")
## Used when this item's placed block is broken. Empty = BlockData settings
@export var custom_drops: Array[LootEntry] = []

@export_group("Physics")
## The placed block falls like sand
@export var has_gravity: bool = false

@export_group("Explosive")
@export var is_explosive: bool = false
## Blast radius in tiles
@export_range(1, 12) var explosion_size: int = 3
## On = right-click to light it. Off = lights as soon as it is placed
@export var ignitable: bool = true
@export var fuse_seconds: float = 3.0
## Placed at the centre after the blast (optional)
@export var block_after_explosion: BlockData

@export_group("Dropped Light")
@export_range(0.0, 1.0, 0.05) var dropped_light_strength: float = 0.0
@export_range(1.0, 24.0, 0.5) var dropped_light_radius: float = 5.0

@export_group("Character Animation")
@export var swing_animation: StringName = &"break"
## Played while right mouse is held, e.g. "eat" or "aim"
@export var use_animation: StringName = &""
@export var place_animation: StringName = &"place"
## Always played while this item is in hand
@export var hold_animation: StringName = &""
## Events for the block this item places
@export var triggers: Array[Resource] = []

@export_group("Effects")
## Shown when this item is destroyed (tool wears out, caught in a blast, despawns)
@export var destroy_fx: ParticleSettings
@export var explosion_fx: ParticleSettings

@export_group("Throwing")
@export var is_throwable: bool = false
@export_enum("Left Mouse", "Right Mouse") var throw_button: int = 0
@export var throw_speed: float = 180.0
## Tiles before it starts to drop out of the air. 0 = no limit
@export var throw_distance: float = 8.0
@export var throw_gravity: float = 300.0
## Degrees per second
@export var throw_spin: float = 720.0
@export var throw_cooldown: float = 0.4
@export_enum("Drop as item", "Destroy", "Explode", "Stick") var on_land: int = 0
@export var consume_on_throw: bool = true
@export var throw_animation: StringName = &"interact"

@export_group("Held Light")
@export_range(0.0, 1.0, 0.05) var held_light_strength: float = 0.0
@export_range(1.0, 24.0, 0.5) var held_light_radius: float = 8.0

func get_icon() -> Texture2D:
	if frames == null or not frames.has_animation(animation) or frames.get_frame_count(animation) == 0:
		return null
	return frames.get_frame_texture(animation, 0)
