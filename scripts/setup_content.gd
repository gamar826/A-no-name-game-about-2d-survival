@tool
extends EditorScript
## Open world.tscn, then File > Run. Assigns every core block and ore, then save the scene.

const DIR := "res://resources/blocks/"

func _run() -> void:
	var root = get_scene()
	var nodes: Array = [root] + root.find_children("*", "TileMapLayer", true, false)
	for node in nodes:
		if not "grass_block" in node:
			continue
		for pair in [["grass_block", "grass"], ["dirt_block", "dirt"], ["stone_block", "stone"],
				["log_block", "oak_log"], ["leaves_block", "leaves"], ["bedrock_block", "bedrock"],
				["sand_block", "sand"], ["snow_block", "snow"],
				["short_grass_block", "short_grass"], ["tall_grass_block", "tall_grass"]]:
			node.set(pair[0], load(DIR + pair[1] + "_block.tres"))
		var ores: Array = node.get("underground_blocks").duplicate()
		ores.clear()
		for ore in ["diamond", "gold", "iron", "copper", "coal"]: # rarest first
			ores.append(load(DIR + ore + "_ore_block.tres"))
		node.set("underground_blocks", ores)
		print("Blocks assigned to ", node.name, ". Save the scene.")
		return
	printerr("No tilemap with world_gen.gd found. Open world.tscn first.")
