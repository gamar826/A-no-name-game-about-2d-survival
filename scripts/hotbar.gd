extends CanvasLayer
## Holds every slot (0-8 hotbar, then storage, then 4 crafting inputs) and draws the hotbar.

const SLOTS := 9
var craft_size: int = 2 # 2 = 2x2, 3 = 3x3
var recipes: Array = []
var station: StringName = &""
var hand_craft_size: int = 2

var terrain: TileMapLayer
var style: UIStyle = UIStyle.new()
var slot_texture: Texture2D
var selected_texture: Texture2D
var slot_keys: Array[Key] = []
var slot_px: float = 48.0
var spacing: float = 0.0
var ui_scale: float = 1.0
var anchor: int = 7 # 0..8, top-left to bottom-right
var offset_px = Vector2(0, -8)
var storage_size: int = 27
var items: Array = []
var counts = PackedInt32Array()
var wear = PackedInt32Array()
var selected: int = 0
var view = Control.new()

func _ready() -> void:
	var total = SLOTS + storage_size + 9
	items.resize(total)
	counts.resize(total)
	wear.resize(total)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.draw.connect(_draw_hotbar)
	view.resized.connect(view.queue_redraw)
	add_child(view)

## The recipe that matches the crafting grid, or null.
func current_recipe() -> RecipeData:
	var first = SLOTS + storage_size
	var grid = items.slice(first, first + craft_size * craft_size)
	for recipe: RecipeData in recipes:
		if recipe != null and (recipe.station == &"" or recipe.station == station) and recipe.matches(grid, craft_size):
			return recipe
	return null

func get_item() -> ItemData:
	return items[selected]

func set_slot(i: int, item: ItemData, count: int, used: int = 0) -> void:
	items[i] = item if count > 0 else null
	counts[i] = count if item != null else 0
	wear[i] = used if items[i] != null else 0
	view.queue_redraw()

## Returns false when there is no room.
func add_item(item: ItemData, used: int = 0) -> bool:
	var usable = SLOTS + storage_size
	for i in usable:
		if items[i] == item and counts[i] < item.max_stack and item.max_durability == 0:
			set_slot(i, item, counts[i] + 1)
			return true
	for i in usable:
		if items[i] == null:
			set_slot(i, item, 1, used)
			return true
	return false

func consume_selected() -> void:
	if items[selected] != null:
		set_slot(selected, items[selected], counts[selected] - 1, wear[selected])

func wear_selected() -> void:
	var item = get_item()
	if item == null or item.max_durability <= 0:
		return
	wear[selected] += 1
	if wear[selected] >= item.max_durability:
		consume_selected()
	view.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	var i = selected
	if event is InputEventKey and event.pressed and not event.echo:
		var key_index = slot_keys.find(event.keycode)
		if key_index >= 0 and key_index < SLOTS:
			i = key_index
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			i -= 1
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			i += 1
	if i != selected:
		selected = posmod(i, SLOTS)
		view.queue_redraw()

## Top-left corner for a panel of `size` using the anchor and offset.
func place(size: Vector2, at_anchor: int, offset: Vector2) -> Vector2:
	var factor = Vector2(at_anchor % 3, floori(at_anchor / 3.0)) * 0.5
	return (view.size - size) * factor + offset

func draw_stack(canvas: Control, rect: Rect2, item: ItemData, count: int, used: int) -> void:
	if item == null:
		return
	if item.get_icon() != null:
		canvas.draw_texture_rect(item.get_icon(), rect.grow(-rect.size.x * style.icon_padding), false)
	if count > 1:
		var font: Font = style.font if style.font != null else ThemeDB.fallback_font
		canvas.draw_string(font, rect.position + Vector2(4, rect.size.y - 5), str(count), HORIZONTAL_ALIGNMENT_RIGHT, rect.size.x - 9, int(style.font_size * ui_scale), style.font_color)
	if used > 0 and item.max_durability > 0:
		var left = 1.0 - float(used) / item.max_durability
		canvas.draw_rect(Rect2(rect.position + Vector2(6, rect.size.y - 8), Vector2((rect.size.x - 12) * left, 3)), Color.RED.lerp(Color.GREEN, left))

func draw_slot(canvas: Control, rect: Rect2, i: int, highlight: bool) -> void:
	var box: StyleBox = style.slot_style
	if i == -1 and style.output_slot_style != null:
		box = style.output_slot_style
	elif i >= SLOTS + storage_size and style.craft_slot_style != null:
		box = style.craft_slot_style
	if box != null:
		canvas.draw_style_box(box, rect)
	elif slot_texture != null:
		canvas.draw_texture_rect(slot_texture, rect, false)
	else:
		canvas.draw_rect(rect, Color(0, 0, 0, 0.6))
		canvas.draw_rect(rect.grow(-1), Color(0.45, 0.45, 0.45), false, 1.0)
	if highlight:
		if style.selected_style != null:
			canvas.draw_style_box(style.selected_style, rect)
		elif selected_texture != null:
			canvas.draw_texture_rect(selected_texture, rect, false)
		else:
			canvas.draw_rect(rect.grow(-1), Color.WHITE, false, 3.0)
	if i >= 0:
		draw_stack(canvas, rect, items[i], counts[i], wear[i])

func _draw_hotbar() -> void:
	var px = slot_px * ui_scale
	var step = px + spacing * ui_scale
	var start = place(Vector2(step * SLOTS - spacing * ui_scale, px), anchor, offset_px)
	for i in SLOTS:
		draw_slot(view, Rect2(start + Vector2(i * step, 0), Vector2(px, px)), i, i == selected)
