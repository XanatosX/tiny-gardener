class_name ObjectInteraction extends Node

signal update_available_actions()

@export var controlled_entity: Node3D
@export var interaction_area: Area3D

@export_group("Component based action update")
## Those are components getting watched by this interaction. Those will force trigger a 
## state change and reevaluate the actions available
@export var watched_components: Array[Component] = []
## If this is set to true, each change in the watched components are reflected.
## if kept on false only once per frame a update is performed regardless how many.
## Where requested in that single frame.
@export var live_update: bool = false

@onready var systems: Systems = $"/root/MainGame/%Systems"

var _interaction_system: InteractionSystem:
	get():
		if _interaction_system == null:
			_interaction_system = systems.get_system_by_type(InteractionSystem)
		return _interaction_system

var _actions: Array[AvailableAction] = []

var _state_update_requested: bool = false

func _ready() -> void:
	assert(controlled_entity != null, "Missing controlled entity")
	assert(interaction_area != null, "Missing interaction area")
	assert(systems != null, "Missing systems node")

	if controlled_entity is DynamicActionObject:
		controlled_entity.object_action_update.connect(_trigger_action_update)

	for component: Component in watched_components:
		component.state_changed.connect(_schedule_state_update)

	interaction_area.body_entered.connect(_on_body_enter)
	interaction_area.body_exited.connect(_on_body_leave)
	_load_actions()

func _schedule_state_update() -> void:
	if live_update:
		_trigger_action_update()
		return
	if _state_update_requested:
		return
	_state_update_requested = true
	call_deferred("_perform_state_update")

func _perform_state_update() -> void:
	_state_update_requested = false
	_trigger_action_update()
#
func _load_actions() -> void:
	for child: Node in get_children():
		if child is ActionHandler:
			child.tree_exiting.connect(action_freeing.bind(child))
			_actions.append(AvailableAction.new(child.action, child))

func _trigger_action_update() -> void:
	update_available_actions.emit()

func _on_body_enter(body: Node3D) -> void:
	if body is not PlayerController:
		return
	_interaction_system.add_active_area(self)

func _on_body_leave(body: Node3D) -> void:
	if body is not PlayerController:
		return
	_interaction_system.remove_active_area(self)

func get_valid_actions() -> Array[Action]:
	var valid_actions: Array[Action] = []
	for action: AvailableAction in _actions:
		if not action.is_available():
			continue
		valid_actions.append(action.action)
	return valid_actions

func action_freeing(node: Node) -> void:
	if node is ActionHandler:
		_clear_action(node.action, node)
	if node.tree_exiting.is_connected(action_freeing):
		node.tree_exiting.disconnect(action_freeing)

func _clear_action(action: Action, handler: ActionHandler) -> void:
	if action == null:
		return
	var action_to_erase: AvailableAction = null
	for store_action: AvailableAction in _actions:
		if store_action.action.is_identically(action) and store_action.handler == handler:
			action_to_erase = store_action
	
	if action_to_erase != null:
		_actions.erase(action_to_erase)

func has_action(action: Action) -> bool:
	return get_valid_actions().find_custom(func (stored: Action) -> bool: return stored.is_identically(action)) != -1

func execute_action(action: Action, item: Item) -> bool:
	var valid_action: ActionHandler = null
	for available_action: AvailableAction in _actions:
		if not available_action.action.is_identically(action):
			continue
		valid_action = available_action.handler

	if valid_action == null:
		return false
	if not valid_action.can_execute(item):
		return false
	return valid_action.execute(item)
