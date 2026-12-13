class_name UpgradeSystem extends System

signal upgrades_changed(upgrades: Dictionary[UpgradeItem, int])
signal shop_items_changed(items: Array[UpgradeItem])

var _inject_game_data_system: GameDataSystem
var _inject_save_game_system: SaveGameSystem

func _ready() -> void:
	super()
	await get_systems().wait_for_system_ready_up("GameDataSystem")
	await get_systems().wait_for_system_ready_up("SaveGameSystem")
	upgrades_changed.connect(_calculate_valid_shop_items)

	_calculate_valid_shop_items({})
	_inform_about_update()

func _get_all_upgrade_items() -> Array[UpgradeItem]:
	var upgrades: Array[UpgradeItem] = []
	for item: Item in ItemService.get_all_items():
		if item is UpgradeItem:
			upgrades.append(item)
	return upgrades

func _calculate_valid_shop_items(_upgrades: Dictionary[UpgradeItem, int]) -> void:
	var items: Array[UpgradeItem] = get_valid_updates_for_shop()
	for item: UpgradeItem in items:
		var price_modifier: float = item.calculate_price_modifier(_inject_game_data_system.get_item_count(item))
		item.set_price_modifier(price_modifier)

	shop_items_changed.emit(items)

func get_valid_updates_for_shop() -> Array[UpgradeItem]:
	var valid_items: Array[UpgradeItem]
	for upgrade: UpgradeItem in _get_all_upgrade_items():
		var requirements_valid: bool = true
		for requirement: UpgradeRequirements in upgrade.requirements:
			if _inject_game_data_system.get_item_count(requirement.upgrade) < requirement.amount:
				requirements_valid = false
				break
		if upgrade.has_max_amount:
			if _inject_game_data_system.get_item_count(upgrade) > 0:
				print(upgrade)
			if _inject_game_data_system.get_item_count(upgrade) >= upgrade.maximal_buyable_amount:
				requirements_valid = false
		if requirements_valid:
			valid_items.append(upgrade)

	return valid_items

func injection_completed() -> void:
	assert(_inject_game_data_system != null, "Missing game data system")
	_inject_game_data_system.items_updated.connect(_inform_about_update)
	_inject_save_game_system.loaded.connect(_inform_about_update)
	signal_initialize_finish()

func _inform_about_update() -> void:
	var upgrades: Dictionary[UpgradeItem, int] = {}
	for item: Item in _inject_game_data_system.get_items():
		if item is UpgradeItem:
			upgrades.set(item, _inject_game_data_system.get_item_count(item))
	if upgrades.is_empty():
		return
	upgrades_changed.emit(upgrades)