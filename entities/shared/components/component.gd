@abstract
class_name Component extends Node

@warning_ignore("unused_signal")
signal state_changed()

func _init() -> void:
	add_to_group("component")
