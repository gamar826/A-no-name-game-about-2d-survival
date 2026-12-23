@tool
extends EditorScript
## File > Run. Saves the default animations as .tres files you can edit.

func _run() -> void:
	var folder = "res://resources/animations/"
	DirAccess.make_dir_recursive_absolute(folder)
	for animation: Resource in load("res://scripts/character_rig.gd").default_animations():
		ResourceSaver.save(animation, folder + str(animation.get("name")) + ".tres")
	EditorInterface.get_resource_filesystem().scan()
	print("Saved to ", folder)
