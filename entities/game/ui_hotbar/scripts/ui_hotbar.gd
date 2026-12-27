class_name UIHotbar extends Control

signal trigger_action(action: Action, item: Item)

@export var debug_plant: PlantData = null
@export var actions_node: Node = null
@export var simple_action_template: Node = null
@export var dynamic_action_template: Node = null

var _actions: Array[UIActionTemplate] = []
var _action_index: int = 0

var _can_interact: bool = true
var _dirty: bool = false

func _ready() -> void:
	EventBus.broadcast.connect(_handle_broadcast_message)
	assert(actions_node != null, "Missing actions node")
	assert(simple_action_template != null, "Missing simple action template")
	assert(simple_action_template is InstancePlaceholder, "Is not a instance placeholder")
	assert(dynamic_action_template != null, "Missing dynamic action template")
	assert(dynamic_action_template is InstancePlaceholder, "Is not a instance placeholder")
	for node: Node in actions_node.get_children():
		if node is UIActionTemplate:
			_actions.append(node)

	if _actions.size() == 0:
		visible = false
		return
	_actions[_action_index].change_active(true)
	available_actions_changed([])

func _handle_broadcast_message(message: BroadcastMessage) -> void:
	if message is DialogStartedMessage:
		disable_interaction()
	elif  message is DialogEndedMessage:
		enable_interaction()

func available_actions_changed(actions: Array[Action]) -> void:
	_cleanup_actions()
	var any_active: bool = false
	for action_template: UIActionTemplate in _actions:
		if action_template == null or action_template.is_queued_for_deletion():
			_dirty = true
			continue
		var active: bool = false
		if action_template.has_sub_action_support():
			action_template.disable_sub_action_mode()
		if actions.has(action_template.get_action()):
			active = true
			any_active = true
		
		action_template.is_available = active
		action_template.visible = active

	visible = any_active
	_action_index = wrapi(_action_index, 0, _actions.size())
	for action: UIActionTemplate in _actions:
		_actions[_action_index].change_active(false)
	_action_index = _get_first_available_action()
	if _actions.size() == 0:
		visible = false
		return
	visible = true
	_actions[_action_index].change_active(true)

func _cleanup_actions() -> void:
	if not _dirty:
		return
	var actions_size: int = _actions.size()
	for index: int in actions_size:
		var real_index: int = actions_size - index - 1
		var action: UIActionTemplate = _actions[real_index]
		if action == null or action.is_queued_for_deletion():
			_actions.remove_at(real_index)
	_dirty = false

func _validate_actions_identically(actions: Array[Action]) -> bool:
	var _relevant_hotbar_actions: Array[Action] = []
	_cleanup_actions()
	for hotbar_action: UIActionTemplate in _actions:
		if hotbar_action == null:
			_dirty = true
			push_warning("There is a dead action in the hotbar pool, this should not be the case")
			continue
		if hotbar_action.is_available:
			_relevant_hotbar_actions.append(hotbar_action.get_action())
			if actions.is_empty():
				return false
		
		if _relevant_hotbar_actions.size() > actions.size():
			return false
	
	
	for action: Action in actions:
		if _relevant_hotbar_actions.find_custom(func(hotbar_action: Action) -> bool: return hotbar_action.is_identically(action)) == -1:
			return false
	return true

func actions_changed(actions: Array[Action]) -> void:
	get_child(0).visible = actions.size() > 0
	if _validate_actions_identically(actions):
		return
	var missing_actions: Array[Action] = []
	for action: Action in actions:
		if not _check_if_template_action_exists(action):
			missing_actions.append(action)

	_add_missing_ui_buttons(missing_actions)
	_update_ui_buttons(actions)
	_order_ui_buttons()
	available_actions_changed(actions)

func _check_if_template_action_exists(action: Action) -> bool:
	return _actions.any(func(c_action: UIActionTemplate) -> bool: return c_action.is_action(action))

func _add_missing_ui_buttons(missing: Array[Action]) -> void:
	for action: Action in missing:
		var instance_template: InstancePlaceholder = simple_action_template as InstancePlaceholder
		if action.action_generator != null:
			instance_template = dynamic_action_template as InstancePlaceholder
		
		if instance_template == null:
			return
		var ui_template: UIActionTemplate = instance_template.create_instance()
		ui_template.setup(action)
		_actions.append(ui_template)


func _update_ui_buttons(actions: Array[Action]) -> void:
	for action: Action in actions:
		if not action.updatable:
			continue
		var template: UIActionTemplate = _find_matching_action(action)
		if template == null:
			continue
		template.setup(action)

func _find_matching_action(action: Action) -> UIActionTemplate:
	for template: UIActionTemplate in _actions:
		if not template.is_valid():
			template.queue_free()
			_dirty = true
			continue
		if template.is_action(action):
			return template
	return null

func _order_ui_buttons() -> void:
	_cleanup_actions()
	var action_nodes: Array[UIActionTemplate]
	for child: Node in actions_node.get_children():
		if child == null or child.is_queued_for_deletion():
			continue
		if child is UIActionTemplate and child.get_action() != null:
			action_nodes.append(child)

	action_nodes.sort_custom(_sort_ui_action_templates)
	_actions.sort_custom(_sort_ui_action_templates)
	var index: int = 0
	for action: UIActionTemplate in action_nodes:
		actions_node.move_child(action, index)
		index += 1

func _sort_ui_action_templates(a: UIActionTemplate, b: UIActionTemplate) -> bool:
	var a_order: int = a.get_action().order_number
	var b_order: int = b.get_action().order_number
	if a_order == b_order:
		## Fallback to ensure consistent order
		return a.get_action().action_name.key < b.get_action().action_name.key
	return a.get_action().order_number < b.get_action().order_number

func _process(_delta: float) -> void:
	if _actions.size() == 0 or not _can_interact:
		return
	var index_changed: bool = false
	_action_index = clampi(_action_index, 0, _actions.size() - 1)
	var current_action: UIActionTemplate = _actions[_action_index]



	if Input.is_action_just_pressed("interact"):
		_enter_sub_action_or_trigger(current_action)
	
	for slot: int in 10:
		if Input.is_action_just_pressed("select_hotbar_slot_%d" % (slot + 1)):
			index_changed = _select_slot(slot)
			break

	if Input.is_action_just_pressed("next_action_slot"):
		if current_action.is_available and current_action.is_in_sub_action_mode():
			current_action.next_sub_action()
			if current_action.is_in_sub_action_mode():
				return
		_action_index = get_next_action_index()
		index_changed = true
	if Input.is_action_just_pressed("previous_action_slot"):
		if current_action.is_available and current_action.is_in_sub_action_mode():
			current_action.previous_sub_action()
			if current_action.is_in_sub_action_mode():
				return
		_action_index = get_previous_action_index()
		index_changed = true

	if not index_changed:
		return
	current_action.change_active(false)
	if current_action.has_sub_action_support():
		current_action.disable_sub_action_mode()
	_action_index = wrapi(_action_index, 0, _actions.size())

	_actions[_action_index].change_active(true)

func _select_slot(index: int) -> bool:
	var available: int = -1
	if index >= _actions.size():
		return false
	for i: int in _actions.size():
		var action: UIActionTemplate = _actions[i]
		if not action.is_available:
			continue
		available += 1
		if available == index and i != _action_index:
			_action_index = i
			return true
	return false

func toggle_can_interact(new_state: bool) -> void:
	_can_interact = new_state

func disable_interaction() -> void:
	toggle_can_interact(false)

func enable_interaction() -> void:
	toggle_can_interact(true)

func _get_first_available_action() -> int:
	var index: int = 0
	for action: UIActionTemplate in _actions:
		if action == null:
			_dirty = true
			continue
		if action.is_available:
			return index
		index += 1
	return 0

func get_next_action_index() -> int:
	var temp_index: int = _action_index
	for i: int in _actions.size():
		temp_index = _action_index + i + 1
		if temp_index >= _actions.size():
			temp_index = absi(_actions.size() - temp_index)
		if _actions[temp_index].is_available:
			return temp_index
	return  _get_first_available_action()

func get_previous_action_index() -> int:
	var temp_index: int = _action_index
	for i: int in _actions.size():
		temp_index = _action_index - (i + 1)
		if temp_index < 0:
			temp_index = _actions.size() - absi(temp_index)
		if _actions[temp_index].is_available:
			return temp_index
	return _get_first_available_action()

func _enter_sub_action_or_trigger(action: UIActionTemplate) -> void:
	if not action.is_available:
		return
	if action.has_sub_action_support() and not action.is_in_sub_action_mode():
		action.activate_sub_action_mode()
		if not action.has_sub_actions():
			action.disable_sub_action_mode()
		return
	
	## Handle item by sub action!
	trigger_action.emit(action.get_action(), action.get_action_item())# action.get_action_item())
	action.rebuild_sub_actions()
