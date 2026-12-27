class_name PlantPlantActionHandler extends ActionHandler

@export var plant_component: PlantComponent

var game_data_system: GameDataSystem:
	get():
		if _game_data_system == null:
			_game_data_system = systems.get_system_by_type(GameDataSystem)
		return _game_data_system
var _game_data_system: GameDataSystem

func is_available() -> bool:
	if plant_component == null:
		return false
	if game_data_system == null:
		return false
	if game_data_system.get_available_seeds().is_empty():
		return false
	return not plant_component.plant_is_alive()

func can_execute(item: Item) -> bool:
	if item == null or game_data_system == null:
		return false
	if plant_component.plant_is_alive():
		return false
	if not item is PlantData:
		return false
	return game_data_system.has_item(item)

func execute(item: Item) -> bool:
	if not can_execute(item):
		return false
	var plant: PlantData = item as PlantData
	if plant == null:
		return false
	plant_component.plant = item
	game_data_system.use_item(item)
	return true