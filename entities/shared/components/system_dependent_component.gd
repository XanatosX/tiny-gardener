@abstract
class_name SystemDependentComponent extends Node

var systems: Systems:
	get():
		if systems == null:
			systems = $"/root/MainGame/%Systems"
		return systems

func _init() -> void:
	add_to_group("component")