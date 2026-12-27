class_name FillWaterCanActionHandler extends ActionHandler

@export var fill_amount: float = 1000.0

var game_data_system: GameDataSystem:
	get():
		if _game_data_system == null:
			_game_data_system = systems.get_system_by_type(GameDataSystem)
		return _game_data_system
var _game_data_system: GameDataSystem = null


func is_available() -> bool:
	if game_data_system == null:
		return false
	var can: WaterCan = _get_water_can()
	return can != null and not can.is_full()

func can_execute(_item: Item) -> bool:
	return is_available()

func execute(item: Item) -> bool:
	if not can_execute(item):
		return false
	var water_can: WaterCan = _get_water_can()
	if water_can == null or water_can.is_full():
		return false
	var water_level: float = water_can.get_water()
	water_can.fill_water(fill_amount)
	
	return water_can.get_water() > water_level

func _get_water_can() -> WaterCan:
	for item: Item in game_data_system.get_items():
		if item is WaterCan:
			return item
	return null