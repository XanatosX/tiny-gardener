class_name AlwaysVisible extends VisibleCondition

@export var auto_add_item: bool = true

func hook_up(systems: Systems, controlled_node: Conditional3DObject) -> void:
	if controlled_node.item_data == null:
		return
	var game_data_system: GameDataSystem = systems.get_system("GameDataSystem")
	if game_data_system == null:
		return
	if game_data_system.has_item(controlled_node.item_data):
		return
	game_data_system.add_item_without_notification(controlled_node.item_data, 1)
	return

func is_visible() -> bool:
	return true

func destroy(_controlled_node: Conditional3DObject) -> void:
	pass