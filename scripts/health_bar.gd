extends CanvasLayer

var player: Node
var full: Texture2D
var half: Texture2D
var empty: Texture2D
var size_px: float = 24.0
var anchor: int = 6
var offset_px = Vector2(8, -64)
var _view = Control.new()
var _shown = -1

func _ready() -> void:
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.draw.connect(_draw_hearts)
	_view.resized.connect(_view.queue_redraw)
	add_child(_view)

func _process(_delta: float) -> void:
	if player.health != _shown:
		_shown = player.health
		_view.queue_redraw()

## 2 health = 1 heart, 10 hearts per row
func _draw_hearts() -> void:
	var hearts = ceili(player.max_health / 2.0)
	var total = Vector2(mini(hearts, 10), ceili(hearts / 10.0)) * size_px
	var factor = Vector2(anchor % 3, floori(anchor / 3.0)) * 0.5
	var start = (_view.size - total) * factor + offset_px
	for i in hearts:
		var rect = Rect2(start + Vector2(i % 10, floori(i / 10.0)) * size_px, Vector2.ONE * size_px)
		var value: int = player.health - i * 2
		var texture = full if value >= 2 else (half if value == 1 else empty)
		if texture != null:
			_view.draw_texture_rect(texture, rect, false)
		elif value > 0: # plain fallback when no sprite is assigned
			_view.draw_rect(Rect2(rect.position, Vector2(size_px * mini(value, 2) * 0.45, size_px * 0.9)), Color.RED)
