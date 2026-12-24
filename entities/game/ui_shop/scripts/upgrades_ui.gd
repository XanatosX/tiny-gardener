class_name UpgradeUi extends MarginContainer

signal change_side_visibility(state: bool)
signal clear_items()
signal add_items(items: Array[Item])
signal item_was_clicked(item: Item, selling: bool)
signal buy_item(identifier: StringName, amount: int)
signal active(state: bool)

@onready var _game_systems: Systems = $"/root/MainGame/%Systems"
@onready var item_container: UpgradeItemContainer = $"%UpgradeItemContainer"

var _my_id: int = 0
var valid_items: Array[int]

func _ready() -> void:
	await _game_systems.wait_for_system_ready_up("UpgradeSystem")
	var upgrade_system: UpgradeSystem = _game_systems.get_system("UpgradeSystem")
	upgrade_system.shop_items_changed.connect(shop_items_changed)

	await _game_systems.wait_for_system_ready_up("PotManagerSystem")
	await _game_systems.wait_for_system_ready_up("GameDataSystem")


	_send_upgrade_list()
	var index: int = get_parent().get_children().find(self)
	_my_id = index
	active.connect(_active_changed)
	assert(item_container != null, "Item container cannot be null")
	var game_data_system: GameDataSystem = _game_systems.get_system("GameDataSystem")
	item_container.initialize(game_data_system, game_data_system.get_money())
	

func _active_changed(state: bool) -> void:
	change_side_visibility.emit(not state)

func shop_items_changed(items: Array[UpgradeItem]) -> void:
	if items.is_empty():
		return
	valid_items.clear()
	for item: UpgradeItem in items:
		valid_items.append(item.get_instance_id())
	rebuild()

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

func item_bought(item: Item) -> void:
	if item == null:
		return
	buy_item.emit(item.get_identifier(), 1)