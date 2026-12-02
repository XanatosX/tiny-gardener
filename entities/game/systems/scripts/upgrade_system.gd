class_name UpgradeSystem extends System

signal upgrades_changed(upgrades: Dictionary[UpgradeItem, int])
signal shop_items_changed(items: Array[UpgradeItem])

var _inject_game_data_system: GameDataSystem

func _ready() -> void:
	super()
	await get_systems().wait_for_system_ready_up("GameDataSystem")
	await get_systems().wait_for_system_ready_up("SaveGameSystem")
	upgrades_changed.connect(_calculate_valid_shop_items)

	_inform_about_update()

func _calculate_valid_shop_items(upgrades: Dictionary[UpgradeItem, int]) -> void:
	var items: Array[UpgradeItem] = get_valid_updates_for_shop(upgrades.keys())
	for item: UpgradeItem in items:
		var price_modifier: float = item.calculate_price_modifier(_inject_game_data_system.get_item_count(item))
		item.set_price_modifier(price_modifier)

	shop_items_changed.emit(items)

func get_valid_updates_for_shop(items: Array[UpgradeItem]) -> Array[UpgradeItem]:
	var valid_items: Array[UpgradeItem]
	for item: UpgradeItem in items:
		var requirements_valid: bool = true
		if item.has_max_amount:
			if _inject_game_data_system.get_item_count(item) >= item.maximal_buyable_amount:
				requirements_valid = false
				continue
		for requirement: UpgradeRequirements in item.requirements:
			if _inject_game_data_system.get_item_count(requirement.upgrade) < requirement.amount:
				requirements_valid = false
				break

		if requirements_valid:
			valid_items.append(item)

	return valid_items

func injection_completed() -> void:
	assert(_inject_game_data_system != null, "Missing game data system")
	_inject_game_data_system.items_updated.connect(_inform_about_update)
	signal_initialize_finish()

func _inform_about_update() -> void:
	var upgrades: Dictionary[UpgradeItem, int] = {}
	for item: Item in _inject_game_data_system.get_items():
		if item is UpgradeItem:
			upgrades.set(item, _inject_game_data_system.get_item_count(item))
	if upgrades.is_empty():
		return
	upgrades_changed.emit(upgrades)