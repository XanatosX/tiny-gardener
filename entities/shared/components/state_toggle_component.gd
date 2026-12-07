@tool
class_name StateToggleComponent extends Component

signal on_state_changed(new_state: bool)

@export var enabled: bool = false:
	set(value):
		enabled = value
		state_changed.emit()
		on_state_changed.emit(enabled)