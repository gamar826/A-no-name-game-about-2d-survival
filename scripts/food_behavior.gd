extends ItemBehavior
## Right-click to eat.

func on_use(builder: Node2D, _cell: Vector2i) -> bool:
	var player: Node = builder.get_parent()
	var item: ItemData = builder.hotbar.get_item()
	if player.health < player.max_health:
		player.heal(item.heal_amount)
		builder.hotbar.consume_selected()
	return true
