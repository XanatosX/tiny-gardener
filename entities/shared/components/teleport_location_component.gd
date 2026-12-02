class_name TeleportLocationComponent extends TeleportComponent

@export var teleport_target_location_node: Node3D

var _teleport_location_target: TeleportLocationTarget

func get_teleport_location_target()  -> TeleportLocationTarget:
	if _teleport_location_target == null:
		_teleport_location_target = TeleportLocationTarget.new(location, teleport_target_location_node.global_position, teleport_target_location_node.rotation)
	return _teleport_location_target

func is_location_set() -> bool:
	return location != null

#func _ready() -> void:
	#assert(_teleport_system != null, "Missing teleport systems node")
	#if _location == null:
	#	await _location_updated
	#_teleport_system.register_location(get_teleport_location_target())