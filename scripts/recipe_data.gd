class_name RecipeData
extends Resource

## Ingredients row by row. Leave a cell empty for a gap.
@export var ingredients: Array[ItemData] = []
## Width of the pattern above
@export_range(1, 3) var width: int = 2
## If on, positions do not matter
@export var shapeless: bool = false
## Empty = craftable anywhere. Otherwise must match BlockData "Station"
@export var station: StringName = &""
@export var result: ItemData
@export_range(1, 999) var result_count: int = 1

## Items match by what they are, not by which .tres copy they came from.
static func key_of(item: ItemData) -> String:
	if item == null:
		return ""
	if item.block != null:
		return "block %d %s" % [item.block.source_id, item.block.atlas_coords]
	return "item " + item.item_name

func matches(grid: Array, grid_width: int) -> bool:
	if result == null:
		return false
	if shapeless:
		var left: Array = ingredients.filter(func(i): return i != null).map(key_of)
		for item in grid:
			if item == null:
				continue
			if not left.has(key_of(item)):
				return false
			left.erase(key_of(item))
		return left.is_empty()
	return _trim(grid.map(key_of), grid_width) == _trim(ingredients.map(key_of), width)

## Position-independent form of a pattern: {offset from first row/column: item}
func _trim(cells: Array, w: int) -> Dictionary:
	var used = {}
	var low = Vector2i(99, 99)
	for i in cells.size():
		if cells[i] != "":
			var p = Vector2i(i % w, floori(i / float(w)))
			used[p] = cells[i]
			low = low.min(p)
	var result_cells = {}
	for p: Vector2i in used:
		result_cells[p - low] = used[p]
	return result_cells
