@tool
class_name RigAnimation
extends Resource

@export var name: StringName = &"custom"
@export var duration: float = 0.5
## 2 = twice as fast
@export_range(0.05, 10.0, 0.05) var speed: float = 1.0
@export var loop: bool = true
@export var tracks: Array[RigTrack] = []
