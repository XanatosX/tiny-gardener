class_name UpgradeUi extends MarginContainer

signal clear_items()
signal add_items(items: Array[Item])
signal item_was_clicked(item: Item, selling: bool)
signal active(state: bool)

@onready var _game_systems: Systems = $"/root/MainGame/%Systems"

var _my_id: int = 0
var valid_items: Array[int]

func _ready() -> void:
	await _game_systems.wait_for_system_ready_up("UpgradeSystem")
	var upgrade_system: UpgradeSystem = _game_systems.get_system("UpgradeSystem")
	upgrade_system.shop_items_changed.connect(shop_items_changed)

	await _game_systems.wait_for_system_ready_up("SaveGameSystem")
	var save_game_system: SaveGameSystem = _game_systems.get_system("SaveGameSystem")
	await save_game_system.loaded

	await _game_systems.wait_for_system_ready_up("PotManagerSystem")
	await _game_systems.wait_for_system_ready_up("GameDataSystem")


	_send_upgrade_list()
	var index: int = get_parent().get_children().find(self)
	_my_id = index

func shop_items_changed(items: Array[UpgradeItem]) -> void:
	if items.is_empty():
		return
	valid_items.clear()
	for item: UpgradeItem in items:
		valid_items.append(item.get_instance_id())

func rebuild() -> void:
	_send_upgrade_list()

func _send_upgrade_list() -> void:
	clear_items.emit()
	var items: Array[Item] = []
	for item: Item in ItemService.get_all_items():
		if valid_items.has(item.get_instance_id()):
			items.append(item)
	add_items.emit(items)

func item_clicked(item: Item) -> void:
	item_was_clicked.emit(item, false)

func selection_changed(id: int) -> void:
	active.emit(id == _my_id)
