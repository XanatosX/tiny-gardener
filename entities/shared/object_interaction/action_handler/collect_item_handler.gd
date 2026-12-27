class_name CollectItemHandler extends ActionHandler

signal collected()

@export var collect_component: CollectableItemComponent

var game_data_system: GameDataSystem:
	get():
		if _game_data_system == null:
			_game_data_system = systems.get_system_by_type(GameDataSystem)
		return _game_data_system
var _game_data_system: GameDataSystem = null

var handbook_system: HandbookSystem:
	get():
		if _handbook_system == null:
			_handbook_system = systems.get_system_by_type(HandbookSystem)
		return _handbook_system
var _handbook_system: HandbookSystem = null

var _blocked: bool = false

func _ready() -> void:
	assert(collect_component != null, "Missing collect component")
	if not collect_component.is_node_ready():
		await collect_component.ready
	if collect_component.item_to_collect == null:
		await collect_component.item_changed
	assert(collect_component.item_to_collect != null, "Missing collectable item on component!")

func is_available() -> bool:
	if _blocked:
		return false
	if game_data_system == null:
		return false
	if handbook_system == null:
		return false
	return collect_component.item_to_collect != null

func can_execute(_item: Item) -> bool:
	return is_available()

func execute(_item: Item) -> bool:
	if collect_component.item_to_collect == null:
		push_error("Collectable item data missing!")
		return false
	
	if collect_component.collection_visible:
		game_data_system.add_item(collect_component.item_to_collect, 1)
	else:
		game_data_system.add_item_without_notification(collect_component.item_to_collect, 1)
	if collect_component.open_handbook_entry:
		handbook_system.open_handbook_entry_by_key(collect_component.item_to_collect.get_item_handbook_key())

	collected.emit()
	_blocked = true
	queue_free()
	return true
