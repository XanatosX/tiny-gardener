class_name TeleportActionHandler extends ActionHandler

@export var target_location: TeleportTargetComponent

var _teleport_system: TeleportSystem:
	get():
		if _teleport_system == null:
			_teleport_system = systems.get_system_by_type(TeleportSystem)
		return _teleport_system

func _ready() -> void:
	assert(target_location != null, "Missing target location node")

func is_available() -> bool:
	if _teleport_system == null:
		return false
	return _teleport_system.is_target_available(target_location.location.key)

func can_execute(_item: Item) -> bool:
	if _teleport_system == null:
		return false
	return _teleport_system.is_target_available(target_location.location.key)

func execute(_item: Item) -> bool:
	if not can_execute(_item):
		return false
	_teleport_system.teleport_player_to(target_location.location.key)
	return true