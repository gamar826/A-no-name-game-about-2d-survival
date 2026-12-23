@tool
class_name ParticleSettings
extends Resource

## Your own particle scene. When set, the values below are ignored
@export var scene: PackedScene
@export var texture: Texture2D
@export var colors: Gradient
@export_range(1, 300) var amount: int = 12
@export_range(0.05, 5.0, 0.05) var lifetime: float = 0.6
@export var speed_min: float = 15.0
@export var speed_max: float = 45.0
@export var gravity: Vector2 = Vector2(0, 160)
## Size multiplier of each particle
@export var size_min: float = 1.0
@export var size_max: float = 2.0
@export_range(0.0, 180.0) var spread: float = 180.0
## Radius of the spawn area in pixels
@export var area: float = 3.0
