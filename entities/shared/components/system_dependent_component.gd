@abstract
class_name SystemdDependentComponent extends Node

var systems: Systems:
	get():
		if systems == null:
			systems = $"/root/MainGame/%Systems"
		return systems

func _init() -> void:
	add_to_group("component")