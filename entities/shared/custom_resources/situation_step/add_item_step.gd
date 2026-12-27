class_name AddItemStep extends SituationStep


## If this is set to true, the game will add the delta required to reach the "money to add" value
@export var delta_money_add: bool = false
@export var money_to_add: float = 0.0
@export var items_to_add: Dictionary[Item, int] = {}

func execute(_on_finished: Callable,
			systems: Systems,
			_main_game: Node3D,
			_situation_objects: Array[SituationObject]) -> void:
	var game_data_system: GameDataSystem = systems.get_system_by_type(GameDataSystem)
	assert(game_data_system != null, "Missing game data system")
	var money: float = money_to_add
	if delta_money_add:
		money = money - game_data_system.get_money()
		if money < 0:
			money = 0
	game_data_system.change_money(money)
	game_data_system.add_multiple_items(items_to_add)

func is_awaitable() -> bool:
	return false