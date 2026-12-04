class_name PlayerProximityComponent extends Component

signal player_state_changed(inside: bool)
signal player_entered()
signal player_left()

@export var watched_area: Area3D

var _last_valid_body: Node3D = null

func _ready() -> void:
	assert(watched_area != null, "Missing are to watch")
	watched_area.body_entered.connect(_body_entered)
	watched_area.body_exited.connect(_body_left)

func _body_entered(body: Node3D) -> void:
	if body is PlayerController:
		_last_valid_body = body
		player_state_changed.emit(true)
		player_entered.emit()
	pass

func _body_left(body: Node3D) -> void:
	if body == _last_valid_body:
		_last_valid_body = null
		player_state_changed.emit(false)
		player_left.emit()