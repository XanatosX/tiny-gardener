class_name FertilizeActionHandler extends ActionHandler

@export var nutrition_component: NutritionComponent



var game_data_system: GameDataSystem:
	get():
		if _game_data_system == null:
			_game_data_system = systems.get_system_by_type(GameDataSystem)
		return _game_data_system
var _game_data_system: GameDataSystem = null

func _ready() -> void:
	assert(nutrition_component != null, "Missing nutrition component")

func is_available() -> bool:
	if nutrition_component.nutrition >= nutrition_component.max_nutrition:
		return false
	return game_data_system != null and game_data_system.get_available_fertilizer().size() > 0

func can_execute(item: Item) -> bool:
	if item == null or item is not Fertilizer:
		return false
	return game_data_system != null and game_data_system.get_available_fertilizer().size() > 0

func execute(item: Item) -> bool:
	if !can_execute(item):
		return false
	var fertilizer: Fertilizer = item as Fertilizer
	if item != null and game_data_system.use_item(item):
		nutrition_component.add_nutrition(fertilizer.amount)
		return true
		
	return false