@tool
class_name CollectableItemTool extends DynamicItemNodeTool 

@export_tool_button("Update from resource") var update_action: Callable = _add_representation
@export var make_initial_item_data_check: bool = true
@export var item_data: CollectableItem = null:
	set(value):
		item_data = value
		if item_data != null and item_data.representation != null:
			item_representation = item_data.representation

func _ready() -> void:
	if Engine.is_editor_hint():
		return

	if systems == null:
		push_error("Missing system")
		return
	var game_data_system: GameDataSystem = systems.get_system("GameDataSystem")
	if game_data_system == null:
		push_error("Missing game data system!")
		return
	if make_initial_item_data_check and game_data_system.has_item(item_data):
		visible = false
		queue_free()

func show_item(item: CollectableItem) -> void:
	item_data = item
	_add_representation()

func _add_representation() -> void:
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
