@abstract class_name DynamicActionObject extends Node3D

## The object was updates, so the valid action might have changed
signal object_action_update()

func _state_changed() -> void:
	object_action_update.emit()

func trigger_state_change() -> void:
	_state_changed()