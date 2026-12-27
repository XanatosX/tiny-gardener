@tool
class_name CollectableItemTool extends DynamicItemNodeTool 

@export_tool_button("Update from resource") var update_action: Callable = _add_representation
@export var collectable_item_component: CollectableItemComponent
@export var make_initial_item_data_check: bool = true
@export var item_data: CollectableItem = null:
	set(value):
		item_data = value
		if item_data != null and item_data.representation != null:
			item_representation = item_data.representation

var _game_data_system: GameDataSystem

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if systems == null:
		push_error("Missing system")
		return

	await systems.wait_for_system_register_by_type(GameDataSystem)
	_game_data_system = systems.get_system_by_type(GameDataSystem)

	if collectable_item_component != null:
		collectable_item_component.item_to_collect = item_data
	if make_initial_item_data_check:
		_game_data_system.items_updated.connect(_check_if_item_present)
		_check_if_item_present()

func _items_updated() -> void:
	if is_queued_for_deletion():
		return
	_check_if_item_present()

func _check_if_item_present() -> void:
	if _game_data_system.has_item(item_data):
		visible = false
		queue_free()

func show_item(item: CollectableItem) -> void:
	item_data = item
	_add_representation()

func _add_representation() -> void:
	assert(collectable_item_component != null, "Missing collectable item component")
	collectable_item_component.item_to_collect = item_data
	offset = Vector3.ZERO
	if item_data == null:
		item_representation = null
	if item_data != null and item_data.representation != null:
		item_representation = item_data.representation
	super()
	if item_data != null and item_data.view_offset != null:
		offset = item_data.view_offset

func _additional_validation() -> bool:
	if item_data == null:
		push_warning("Missing item data")
		return false

	return true
