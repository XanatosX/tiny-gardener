class_name WaterActionHandler extends ActionHandler

@export var water_component: WaterComponent
@export var water_amount: float = 10.0

var game_data_system: GameDataSystem:
	get():
		if _game_data_system == null:
			_game_data_system = systems.get_system("GameDataSystem")
		return _game_data_system
var _game_data_system: GameDataSystem


func is_available() -> bool:
	if game_data_system == null:
		return false
	if water_component.water_level >= water_component.max_water_level:
		return false
	var water_can: WaterCan = _get_water_can(systems)
	return water_can != null and water_can.has_water()

func can_execute(_item: Item) -> bool:
	if game_data_system == null:
		return false
	
	var water_can: WaterCan = _get_water_can(systems)
	return water_can != null and water_can.has_water()

func execute(item: Item) -> bool:
	if not can_execute(item):
		return false
	var water_can: WaterCan = _get_water_can(systems)

	var amount: float = water_can.use_water(water_amount)
	water_component.add_water(amount)
	return true

func _get_water_can(systems: Systems) -> WaterCan:
	for item: Item in game_data_system.get_items():
		if item is WaterCan:
			return item
	return null