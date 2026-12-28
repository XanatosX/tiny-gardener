@tool
class_name Teleporter extends Node3D

@export_group("Tool setup")
@export var target_component: TeleportTargetComponent
@export var location_component: TeleportLocationComponent
@export var action_handler: TeleportActionHandler

@export_group("Teleporter Data")
@export_tool_button("Update teleporter") var update_action: Callable = _update_components
@export var action: Action
# The teleport location represented by that teleporter instance
@export var location: TeleportLocation
# The target of the teleporter
@export var target: TeleportLocation

func _enter_tree() -> void:
	if Engine.is_editor_hint():
		return
	if action != null:
		action = action.duplicate_deep()
	_update_components()

func _update_components() -> void:
	assert(target_component != null and location_component != null, "Either location or target required")
	assert(action_handler != null, "Missing action handler")

	if target_component != null:
		assert(target != null, "Missing target on %s, but target component is set" % name)
		target_component.location = target
	if location_component != null:
		assert(location != null, "Missing target on %s, but location component is set" % name)
		location_component.location = location
	if action != null:
		action_handler.action = action
