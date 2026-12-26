class_name SituationItemTypeValidation extends SituationValidation

@export var item_type: Script
## Set this to true if you want to check if player does have the item,
## If set to false it will check if the item is missing instead
@export var has_item: bool = true

func is_valid(systems: Systems) -> bool:
	if item_type == null:
		return not has_item
	var game_data_system: GameDataSystem = systems.get_system_by_type(GameDataSystem)
	if game_data_system == null:
		return false
	for item: Item in game_data_system.get_items():
		if _is_of_type(item, item_type):
			return has_item
	return not has_item

func _is_of_type(item: Item, required_script: Script) -> bool:
	if item == null:
		return false
	var script: Script = item.get_script()
	while script != null:
		if script == required_script:
			return true
		script = script.get_base_script()
	return false