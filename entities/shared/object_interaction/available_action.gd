class_name AvailableAction extends RefCounted

var action: Action
var handler: ActionHandler

func _init(action_value: Action, action_handler: ActionHandler) -> void:
	action = action_value
	handler = action_handler

func is_available() -> bool:
	return handler.is_available()

func can_execute(item: Item) -> bool:
	return false

func execute(item: Item) -> void:
	return