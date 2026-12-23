extends BaseButton
## Attach to any Button in your menu scene and pick what it does.

@export_enum("Close Menu", "Open Inventory", "Toggle Game Mode", "Save World", "Quit Game", "Open Scene") var action: int = 0
## Only used by "Open Scene"
@export_file("*.tscn") var target_scene: String = ""

func _pressed() -> void:
	if action == 5:
		if target_scene != "":
			get_tree().call_group("ui_manager", "open_menu", load(target_scene))
	else:
		get_tree().call_group("ui_manager", "run_action", action)
