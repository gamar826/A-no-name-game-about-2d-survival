class_name BlockTrigger
extends Resource
## Something that happens when a block is stepped on, clicked, destroyed...

@export_enum("Stepped", "Clicked", "Destroyed", "Placed", "Hit", "Thrown", "Landed") var event: int = 0
@export var cooldown: float = 0.3
@export_group("Effects")
## Character animation to play
@export var animation: StringName = &""
@export var sound: AudioStream
@export var spawn_scene: PackedScene
@export var open_menu: PackedScene
@export var damage: int = 0
@export var heal: int = 0
## Pushes the player, e.g. (0, -400) for a jump pad
@export var launch: Vector2 = Vector2.ZERO
@export var replace_with: BlockData
@export var remove_block: bool = false
