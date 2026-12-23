class_name ParallaxEntry
extends Resource
## One background layer. List them back to front.

@export var texture: Texture2D
## 0 = fixed to the screen, 1 = moves with the world
@export var scroll_scale: Vector2 = Vector2(0.2, 0.05)
## Pixels (in world units) above or below the horizon
@export var offset: Vector2 = Vector2.ZERO
@export var scale: float = 1.0
@export var tint: Color = Color.WHITE
@export var repeat_x: bool = true
@export var hide_in_caves: bool = true
