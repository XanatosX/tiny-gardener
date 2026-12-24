class_name UpgradeItemContainer extends VBoxContainer

signal item_clicked(item: Item)
signal instant_buy(item: Item)

@export var template: Node

var _entries: Array[ShopEntryTemplate] = []

var _active: bool = false

var _game_data_system: GameDataSystem

func _ready() -> void:
	assert(template != null, "Missing item template")
	assert(template is InstancePlaceholder, "No instance placeholder")

func initialize(game_data_system: GameDataSystem, money: float) -> void:
	if _game_data_system != null:
		return
	_game_data_system = game_data_system
	assert(_game_data_system != null, "Missing game data system")
	_game_data_system.money_changed.connect(_on_money_changed)
	_on_money_changed(money)

func clear_entries() -> void:
	for entry: ShopEntryTemplate in _entries:
		entry.visible = false
		entry.process_mode = Node.PROCESS_MODE_DISABLED

func add_items(items: Array[Item]) -> void:
	clear_entries()
	var active_set: bool = false
	for item: Item in items:
		if item is UpgradeItem:
			var template_instance: ShopEntryTemplate = _get_template()
			template_instance.setup(item, false, item.maximal_buyable_amount)
			template_instance.validate_if_available(_game_data_system.get_money())
			if _active and not active_set:
				active_set = true
				template_instance.select()

func _get_template() -> ShopEntryTemplate:
	var entry: ShopEntryTemplate = null
	for upgrade: ShopEntryTemplate in _entries:
		if not upgrade.visible:
			entry = upgrade
			upgrade.visible = true
			upgrade.process_mode = Node.PROCESS_MODE_INHERIT
			return upgrade
	var placeholder: InstancePlaceholder = template as InstancePlaceholder
	entry = placeholder.create_instance()
	_entries.append(entry)
	entry.was_clicked.connect(func(item: Item) -> void: item_clicked.emit(item))
	entry.bought_directly.connect(func(item: Item) -> void: instant_buy.emit(item))
	return entry

func _on_money_changed(available_money: float) -> void:
	for entry: ShopEntryTemplate in _entries:
		if entry == null or entry.is_queued_for_deletion():
			continue
		entry.validate_if_available(available_money)

func active(state: bool) -> void:
	_active = state
