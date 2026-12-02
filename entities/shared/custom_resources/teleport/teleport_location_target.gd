class_name TeleportLocationTarget extends RefCounted

var key: String
var position: Vector3
var rotation: Vector3

func _init(location: TeleportLocation, target: Vector3, target_rotation: Vector3) -> void:
	key = location.key
	position = target
	rotation = target_rotation