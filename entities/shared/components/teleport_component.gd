@abstract
class_name TeleportComponent extends Component

signal location_updated()

@export var location: TeleportLocation:
	set(value):
		_location = value
		location_updated.emit()
	get():
		return _location

var _location: TeleportLocation

func _init() -> void:
	add_to_group("component")