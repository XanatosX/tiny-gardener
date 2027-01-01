class_name UpgradeBoughtUnlockCondition extends UnlockCondition

@export var item: Item

func is_known(systems: Systems) -> bool:
	var game_data_system: GameDataSystem = systems.get_system_by_type(GameDataSystem)
	if game_data_system == null:
		LogService.error(self, "Missing game data system, can't validate unlock!")
		return false
	return game_data_system.item_is_known(item)