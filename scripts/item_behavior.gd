class_name ItemBehavior
extends RefCounted
## Extend this and attach your script to an ItemData or BlockData "Behavior" slot.
## `builder` gives you builder.terrain, builder.hotbar and builder.get_parent() (the player).

func on_selected(_builder: Node2D) -> void: pass
func on_deselected(_builder: Node2D) -> void: pass
func on_held(_builder: Node2D, _delta: float) -> void: pass
## Right-click while holding. Return true to stop normal placing.
func on_use(_builder: Node2D, _cell: Vector2i) -> bool: return false
## Right-click on a placed block. Return true to stop normal placing.
func on_interact(_builder: Node2D, _cell: Vector2i) -> bool: return false
func on_placed(_builder: Node2D, _cell: Vector2i) -> void: pass
func on_broken(_builder: Node2D, _cell: Vector2i) -> void: pass
## event: 0 Stepped, 1 Clicked, 2 Destroyed, 3 Placed, 4 Hit
func on_trigger(_builder: Node2D, _cell: Vector2i, _event: int) -> void: pass
