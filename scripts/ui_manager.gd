extends CanvasLayer
## Inventory screen and custom menu.

var builder: Node2D
var hotbar: CanvasLayer
var columns: int = 9
var inventory_anchor: int = 4
var inventory_offset = Vector2.ZERO
var panel_texture: Texture2D
var inventory_key: Key = KEY_E
var menu_key: Key = KEY_ESCAPE
var menu_scene: PackedScene
var inventory_attachment: PackedScene
var layout_scene: PackedScene
var _custom: Node

var _view = Control.new()
var _menu: Node
var _attachment: Node
var _held: ItemData
var _count: int = 0
var _used: int = 0

func _ready() -> void:
	layer = 10
	add_to_group("ui_manager")
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_view.visible = false
	_view.draw.connect(_draw_inventory)
	_view.gui_input.connect(_on_input)
	add_child(_view)

func is_open() -> bool:
	return _view.visible or _menu != null

func _process(_delta: float) -> void:
	if _view.visible:
		_view.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode == inventory_key and _menu == null:
		if _view.visible:
			close()
		else:
			open_inventory()
	elif event.keycode == menu_key:
		if is_open():
			close()
		elif menu_scene != null:
			_menu = menu_scene.instantiate()
			add_child(_menu)

func open_inventory() -> void:
	close()
	_view.visible = true
	hotbar.view.visible = false
	if layout_scene != null:
		_custom = layout_scene.instantiate()
		_view.add_child(_custom)
		if _custom is CanvasItem:
			_custom.show_behind_parent = true # items draw on top of your art
		_ignore_mouse(_custom)
	if inventory_attachment != null:
		_attachment = inventory_attachment.instantiate()
		_view.add_child(_attachment)

func close() -> void:
	if _menu != null:
		_menu.queue_free()
		_menu = null
	if _attachment != null:
		_attachment.queue_free()
		_attachment = null
	if _custom != null:
		_view.remove_child(_custom)
		_custom.queue_free()
		_custom = null
	if not _view.visible:
		return
	_view.visible = false
	hotbar.view.visible = true
	_return_stack(_held, _count, _used)
	_held = null
	_count = 0
	var first_craft: int = hotbar.SLOTS + hotbar.storage_size
	for i in range(first_craft, hotbar.items.size()):
		_return_stack(hotbar.items[i], hotbar.counts[i], hotbar.wear[i])
		hotbar.set_slot(i, null, 0)
	hotbar.craft_size = hotbar.hand_craft_size
	hotbar.station = &""

## Opens any menu scene, from code or from a button.
func open_menu(scene: PackedScene) -> void:
	close()
	_menu = scene.instantiate()
	add_child(_menu)

func _ignore_mouse(node: Node) -> void:
	if node is Control and not node is BaseButton:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignore_mouse(child)

## Inventory with a crafting station's grid.
func open_crafting(grid_size: int, station: StringName) -> void:
	open_inventory()
	hotbar.craft_size = grid_size
	hotbar.station = station

func run_action(action: int) -> void:
	match action:
		0: close()
		1: open_inventory()
		2:
			builder.is_creative_mode = not builder.is_creative_mode
		3: builder.terrain.save_world()
		4: get_tree().quit()

func _return_stack(item: ItemData, count: int, used: int) -> void:
	for n in count:
		if not hotbar.add_item(item, used):
			builder.drop_stack(item, count - n, used)
			return

## Slot index -> screen rect. Index -1 is the crafting output.
func _layout() -> Dictionary:
	var rects = {}
	var first_craft: int = hotbar.SLOTS + hotbar.storage_size
	if _custom != null:
		var starts = [0, hotbar.SLOTS, first_craft, -1]
		var sizes = [hotbar.SLOTS, hotbar.storage_size, hotbar.craft_size * hotbar.craft_size, 1]
		for node in get_tree().get_nodes_in_group("inventory_slot"):
			if _custom.is_ancestor_of(node) and node.index >= 0 and node.index < sizes[node.kind]:
				rects[starts[node.kind] + node.index] = node.get_global_rect()
		return {"rects": rects, "panel": Rect2()}
	var px: float = hotbar.slot_px * hotbar.ui_scale
	var step: float = px + hotbar.spacing * hotbar.ui_scale
	var n: int = hotbar.craft_size
	var rows = ceili(hotbar.storage_size / float(columns))
	var size = Vector2(maxi(columns, 9) * step, (n + rows + 1.5) * step)
	var origin: Vector2 = hotbar.place(size, inventory_anchor, inventory_offset)
	var slot = Vector2(px, px)
	for i in n * n:
		rects[first_craft + i] = Rect2(origin + (Vector2(i % n + 2, floori(i / float(n))) + hotbar.style.craft_offset) * step, slot)
	rects[-1] = Rect2(origin + (Vector2(n + 3, (n - 1) * 0.5) + hotbar.style.output_offset) * step, slot)
	for i in hotbar.storage_size:
		rects[hotbar.SLOTS + i] = Rect2(origin + (Vector2(i % columns, n + 0.25 + floori(i / float(columns))) + hotbar.style.storage_offset) * step, slot)
	for i in hotbar.SLOTS:
		rects[i] = Rect2(origin + (Vector2(i, n + rows + 0.5) + hotbar.style.hotbar_offset) * step, slot)
	var panel = Rect2(origin, size).grow(hotbar.style.panel_padding)
	var wanted: Vector2 = panel.size.max(hotbar.style.panel_min_size)
	panel = Rect2(panel.get_center() - wanted * 0.5, wanted)
	return {"rects": rects, "panel": panel}

func _draw_inventory() -> void:
	var layout = _layout()
	var look: UIStyle = hotbar.style
	if look.background_dim.a > 0.0:
		_view.draw_rect(Rect2(Vector2.ZERO, _view.size), look.background_dim)
	if _custom != null:
		pass # your scene provides the background and slot art
	elif look.panel_style != null:
		_view.draw_style_box(look.panel_style, layout.panel)
	elif panel_texture != null:
		_view.draw_texture_rect(panel_texture, layout.panel, false)
	else:
		_view.draw_rect(layout.panel, Color(0.12, 0.12, 0.12, 0.92))
	if look.title != "" and _custom == null:
		var font: Font = look.font if look.font != null else ThemeDB.fallback_font
		_view.draw_string(font, layout.panel.position + look.title_offset, look.title, HORIZONTAL_ALIGNMENT_LEFT, -1, look.title_size, look.title_color)
	for i: int in layout.rects:
		if _custom == null:
			hotbar.draw_slot(_view, layout.rects[i], i, i == hotbar.selected)
		elif i >= 0:
			hotbar.draw_stack(_view, layout.rects[i], hotbar.items[i], hotbar.counts[i], hotbar.wear[i])
	var recipe: RecipeData = hotbar.current_recipe()
	if recipe != null and layout.rects.has(-1):
		hotbar.draw_stack(_view, layout.rects[-1], recipe.result, recipe.result_count, 0)
	if _held != null:
		var px: float = hotbar.slot_px * hotbar.ui_scale
		hotbar.draw_stack(_view, Rect2(_view.get_local_mouse_position() - Vector2(px, px) * 0.5, Vector2(px, px)), _held, _count, _used)

## Left: pick up, place, merge or swap. Right: take half or place one.
func _on_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	var right: bool = event.button_index == MOUSE_BUTTON_RIGHT
	if not right and event.button_index != MOUSE_BUTTON_LEFT:
		return
	var layout = _layout()
	for i: int in layout.rects:
		if i >= 0 and layout.rects[i].has_point(event.position):
			_click_slot(i, right)
			if i >= hotbar.SLOTS + hotbar.storage_size:
				_report_crafting()
			return
	if layout.rects.has(-1) and layout.rects[-1].has_point(event.position):
		_craft()
		return
	if _custom == null and _held != null and not layout.panel.has_point(event.position):
		builder.drop_stack(_held, _count, _used)
		_held = null
		_count = 0

func _craft() -> void:
	var recipe: RecipeData = hotbar.current_recipe()
	if recipe == null or (_held != null and (_held != recipe.result or _held.max_durability > 0)):
		return
	if _count + recipe.result_count > maxi(recipe.result.max_stack, recipe.result_count):
		return
	_held = recipe.result
	_count += recipe.result_count
	_used = 0
	for i in range(hotbar.SLOTS + hotbar.storage_size, hotbar.items.size()):
		if hotbar.items[i] != null:
			hotbar.set_slot(i, hotbar.items[i], hotbar.counts[i] - 1, hotbar.wear[i])

## Prints what the game sees in the crafting grid, to track down recipe problems.
func _report_crafting() -> void:
	var first: int = hotbar.SLOTS + hotbar.storage_size
	var grid: Array = hotbar.items.slice(first, first + hotbar.craft_size * hotbar.craft_size)
	var match_found: RecipeData = hotbar.current_recipe()
	print("Grid: ", grid.map(func(i): return RecipeData.key_of(i)), " | recipes loaded: ", hotbar.recipes.size(),
			" | match: ", match_found.resource_path if match_found != null else "none")

func _click_slot(i: int, right: bool) -> void:
	var item: ItemData = hotbar.items[i]
	var count: int = hotbar.counts[i]
	var used: int = hotbar.wear[i]
	if _held == null:
		if item == null:
			return
		var take = ceili(count / 2.0) if right else count
		_held = item
		_count = take
		_used = used
		hotbar.set_slot(i, item, count - take, used)
	elif item == null or (item == _held and item.max_durability == 0):
		var moved = mini(1 if right else _count, _held.max_stack - count)
		hotbar.set_slot(i, _held, count + moved, _used)
		_count -= moved
		if _count <= 0:
			_held = null
	else:
		hotbar.set_slot(i, _held, _count, _used)
		_held = item
		_count = count
		_used = used
