class_name AlwaysVisible extends VisibleCondition

@export var auto_add_item: bool = true

var _game_data_system: GameDataSystem
var _item: Item

func hook_up(systems: Systems, controlled_node: Conditional3DObject) -> void:
	if controlled_node.item_data == null:
		return
	await systems.wait_for_system_register("SaveGameSystem")
	var save_system: SaveGameSystem = systems.get_system("SaveGameSystem")
	save_system.loaded.connect(_add_item_silent)
	_game_data_system = systems.get_system("GameDataSystem")
	_item = controlled_node.item_data
	_add_item_silent()

func _add_item_silent() -> void:
	if _game_data_system == null:
		return
	if _game_data_system.has_item(_item):
		return
	_game_data_system.add_item_without_notification(_item, 1)
	return

func is_visible() -> bool:
	return true

func destroy(_controlled_node: Conditional3DObject) -> void:
	pass