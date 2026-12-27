class_name HarvestPlantActionHandler extends ActionHandler

@export var plant_component: PlantComponent

var game_data_system: GameDataSystem:
	get():
		if _game_data_system == null:
			_game_data_system = systems.get_system_by_type(GameDataSystem)
		return _game_data_system
var _game_data_system: GameDataSystem = null

func _ready() -> void:
	assert(plant_component != null, "Missing plant component")

func is_available() -> bool:
	if game_data_system == null:
		return false
	if not plant_component.is_fully_grown():
		return false
	if plant_component.plant == null:
		return false
	return true

func can_execute(_item: Item) -> bool:
	return is_available()

func execute(_item: Item) -> bool:
	if not plant_component.is_fully_grown():
		return false
	var harvest: Dictionary[Item, int] = plant_component.plant.get_yield()
	game_data_system.add_multiple_items(harvest)
	plant_component.plant = null
	var inspect_system: InspectSystem = systems.get_system_by_type(InspectSystem)
	if inspect_system != null:
		inspect_system.close_plant_inspect()
	return true