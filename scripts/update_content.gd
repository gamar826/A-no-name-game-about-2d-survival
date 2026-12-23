@tool
extends EditorScript
## File > Run once. Writes break drops into each item .tres and makes sand fall.

func _run() -> void:
	var blocks = "res://resources/blocks/"
	var items = "res://resources/items/"
	var count = 0
	for file in DirAccess.get_files_at(items):
		if not file.ends_with(".tres"):
			continue
		var item: Resource = load(items + file)
		if item == null or item.get("block") == null:
			continue
		var block: Resource = item.get("block")
		var drops: Array[LootEntry] = []
		if block.get("drop_item") != null:
			drops.append(_entry(block.get("drop_item"), 1.0, block.get("drop_count")))
		elif block.get("drop_self"):
			drops.append(_entry(null, 1.0, 1))
		for extra in block.get("extra_drops"):
			drops.append(_entry(extra.get("item"), extra.get("chance"), extra.get("count")))
		item.set("custom_drops", drops)
		if file == "sand_item.tres":
			item.set("has_gravity", true)
			block.set("has_gravity", true)
			ResourceSaver.save(block, blocks + "sand_block.tres")
		if ResourceSaver.save(item, items + file) == OK:
			count += 1
	print("Items updated: ", count)

func _entry(item: Resource, chance: float, amount: int) -> LootEntry:
	var entry = LootEntry.new()
	entry.set("item", item)
	entry.set("chance", chance)
	entry.set("count", amount)
	return entry
