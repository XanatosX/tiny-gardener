class_name GameDataSystem extends System

signal items_updated()

signal item_amount_changed(item: Item, amount: int)
signal item_added_to_inventory(item: Item, amount: int)
signal money_changed(amount: float)
signal money_delta_change(amount: float)

@export var max_storable_water: float = 250
@export var starter_money: float = 250


@export_group("Debug")
@export var debug_seeds: Array[Item]
@export var debug_seed_count: int = 5

var game_data: GameData = null

func _ready() -> void:
	super()
	game_data = GameData.new()
	game_data.money = starter_money
	if not SaveGameService.has_save():
		push_error("Missing game save")
		return
	_restore_game_data()

	tree_exited.connect(_unregister_commands)
	_register_commands()
	signal_initialize_finish()
	items_updated.emit()
	money_changed.emit(game_data.money)

func _restore_game_data() -> void:
	if SaveGameService.is_new_save():
		return
	var world: WorldData = SaveGameService.get_save()

	game_data.money = world.money
	for item_id: StringName in world.items:
		var item: Item = ItemService.get_item(item_id)
		if item == null:
			push_warning("Item with id %s is not existing anymore" % item_id)
			continue
		if item.quality == Item.QUALITY.NONE:
			var loaded_data: Dictionary = world.items[item_id]
			for quality: Item.QUALITY in loaded_data.keys():
				var stack_item: Item = item.duplicate_deep()
				stack_item.resource_path = item.resource_path
				stack_item.quality = quality
				var amount: int = loaded_data[quality]
				game_data.items.set(stack_item, amount)
		else:
			var loaded_data: Dictionary = world.items[item_id]
			var amount: int = loaded_data.get(item.quality, 0)
			if amount <= 0:
				LogService.warning(self, "No saved amount for %s quantity %s " % [item_id, item.quality])
				continue
			game_data.items.set(item.duplicate_deep(), amount)

	for item_id: StringName in world.known_items:
		var item: Item = ItemService.get_item(item_id)
		if item == null:
			push_warning("Item with id %s is not existing anymore" % item_id)
			continue
		game_data.known_items.append(item)

	game_data.component_states = world.component_states
	_restore_item_state(world)

func _restore_item_state(world: WorldData) -> void:
	for item: Item in game_data.items.keys():
		if item is SaveableItem:
			item.apply_save_state(world)

func _register_commands() -> void:
	Console.register_command(Command.create("give_money")
									.calling_method(_console_add_money)
									.with_argument(CommandArgument.create("amount")
																  .of_type(CommandArgument.Type.FLOAT)
																  .with_description("The amount of money to add")
																  .finalize()
									)
									.documentation()
									.with_description("Add money to bank account")
									.finalize())

func _unregister_commands() -> void:
	Console.remove_command("give_money")

func add_multiple_items(data: Dictionary[Item, int]) -> void:
	for item: Item in data:
		add_item(item, data.get(item))

func _console_add_money(amount: float) -> void:
	change_money(amount)

func add_item_without_notification(item: Item, amount: int) -> void:
	game_data.add_item(item, amount)
	item_added_to_inventory.emit(item, amount)
	items_updated.emit()

func add_item(type: Item, amount: int) -> void:
	add_item_without_notification(type, amount)
	item_amount_changed.emit(type, amount)

func use_item(type: Item, amount: int = 1) -> bool:
	if get_item_count(type) <= 0:
		return false
	if game_data.remove_item(type):
		item_amount_changed.emit(type, -amount)
		return true
	return false

func get_item_count(type: Item) -> int:
	assert(type != null, "Type should never be null")
	return game_data.get_item_amount(type)

func has_item(type: Item) -> bool:
	return get_item_count(type) > 0

func get_items() -> Array[Item]:
	return game_data.get_items()

func get_available_seeds() -> Array[PlantData]:
	return game_data.get_seeds()

func get_available_fertilizer() -> Array[Fertilizer]:
	return game_data.get_fertilizer()

func add_plant_drop(drop: Dictionary[PlantDrop, int]) -> void:
	for plant_drop: PlantDrop in drop:
		item_amount_changed.emit(plant_drop, drop.get(plant_drop))
		game_data.add_item(plant_drop, drop.get(plant_drop))
	money_delta_change.emit(game_data.sell_plant_drops())
	money_changed.emit(game_data.get_money())

func sell_item(item_to_sell: Item, amount: int) -> float:
	var income: float = game_data.sell_item(item_to_sell, amount)
	money_delta_change.emit(income)
	money_changed.emit(game_data.get_money())
	return income

func get_money() -> float:
	return game_data.get_money()

func get_water() -> float:
	return game_data.get_water()

func add_water(amount: float) -> void:
	game_data.fill_water(amount, max_storable_water)

func change_money(change_amount: float) -> bool:
	if change_amount == 0:
		return true
	var result: bool = game_data.change_money(change_amount)
	if result:
		money_changed.emit(game_data.get_money())
		money_delta_change.emit(change_amount)
	return result

func collect_save(world_data: WorldData) -> void:
	world_data.known_items.clear()
	for known: Item in game_data.known_items:
		world_data.known_items.append(known.get_identifier())
	world_data.items.clear()
	for item: Item in game_data.items:
		var data: Dictionary[Item.QUALITY, int] = {}
		if world_data.items.has(item.get_identifier()):
			data = world_data.items[item.get_identifier()]
		data.set(item.quality, game_data.items[item])
		world_data.items.set(item.get_identifier(), data)

	world_data.money = game_data.money
	world_data.item_states = _collect_item_state()

func _collect_item_state() -> Dictionary[StringName, Dictionary]:
	var return_state: Dictionary[StringName, Dictionary]
	for item: Item in game_data.items:
		if item is SaveableItem:
			return_state[item.get_identifier()] = item.get_save_state()
	return return_state

func item_is_known(item: Item) -> bool:
	return game_data.item_is_known(item)

