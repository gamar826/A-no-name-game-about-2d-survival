@tool
class_name RigTrack
extends Resource
## How one body part moves. Positive degrees swing forward and up.

@export_enum("Head", "Body", "Front Arm", "Back Arm", "Front Leg", "Back Leg") var part: int = 2
@export var from_degrees: float = 0.0
@export var to_degrees: float = 0.0
@export var from_offset: Vector2 = Vector2.ZERO
@export var to_offset: Vector2 = Vector2.ZERO
@export_enum("Linear", "Sine", "Quint", "Quart", "Quad", "Expo", "Elastic", "Cubic", "Circ", "Bounce", "Back", "Spring") var transition: int = 1
@export_enum("In", "Out", "In Out", "Out In") var easing: int = 2
## Go there and back within one cycle
@export var ping_pong: bool = true
## Start point in the cycle (0.5 = opposite)
@export_range(0.0, 1.0, 0.05) var phase: float = 0.0
## Add on top of walking etc. instead of replacing it
@export var additive: bool = false
## Degrees are measured from the direction of the mouse
@export var aim_at_mouse: bool = false
