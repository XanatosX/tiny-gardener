class_name InspectCollectibleItemHandler extends ActionHandler

@export var conditional_object: Conditional3DObject

var inspect_system: InspectSystem:
	get():
		if _inspect_system == null:
			_inspect_system = systems.get_system_by_type(InspectSystem)
		return _inspect_system

var _inspect_system: InspectSystem

func _ready() -> void:
	assert(conditional_object != null, "Missing conditional 3d object")

func is_available() -> bool:
	if inspect_system == null:
		return false
	if conditional_object.item_data == null or conditional_object.item_data.representation == null:
		return false
	return conditional_object.visible

func can_execute(_item: Item) -> bool:
	return is_available()

func execute(item: Item) -> bool:
	if not can_execute(item):
		return false
	inspect_system.inspect_collectable(conditional_object.item_data)
	return true
