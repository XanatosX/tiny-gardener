@tool
class_name StateToggleComponent extends Component

signal on_state_changed(new_state: bool)

@export var fire_initially: bool = false
@export var enabled: bool = false:
	set(value):
		enabled = value
		state_changed.emit()
		on_state_changed.emit(enabled)

func set_state(new_state: bool) -> void:
	enabled = new_state

func _ready() -> void:
	if not fire_initially:
		return
	on_state_changed.emit(enabled)