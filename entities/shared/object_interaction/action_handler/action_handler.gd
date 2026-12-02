@abstract
class_name ActionHandler extends Node

@export var action: Action = null

var systems: Systems:
	get():
		if systems == null:
			systems = $"/root/MainGame/%Systems"
		return systems

func _ready() -> void:
	assert(action != null, "Missing action definition")

@abstract
func is_available() -> bool

@abstract
func can_execute(item: Item) -> bool

@abstract
func execute(item: Item) -> bool
