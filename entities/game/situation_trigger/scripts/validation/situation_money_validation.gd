class_name SituationMoneyValidation extends SituationValidation

@export var money_target: float = 0
@export_enum("above", "below") var check_direction: int = 1


func is_valid(systems: Systems) -> bool:
	var game_data_system: GameDataSystem = systems.get_system_by_type(GameDataSystem)
	if game_data_system == null:
		return false
	var money: float = game_data_system.get_money()
	if check_direction == 0:
		return money > money_target
	if check_direction == 1:
		return money < money_target
	return false