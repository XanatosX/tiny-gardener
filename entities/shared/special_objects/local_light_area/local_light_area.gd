class_name LocalLightArea extends Area3D

@export var local_light: LocalLightComponent
@export var state: StateToggleComponent

func _ready() -> void:
	assert(local_light != null, "Missing local light")
	assert(state != null, "Missing state component")
	_state_toggled()
	body_entered.connect(_object_entered)
	area_entered.connect(_object_entered)

	body_exited.connect(_object_left)
	area_exited.connect(_object_left)
	set_collision_mask_value(30, true)
	set_collision_mask_value(1, false)
	state.state_changed.connect(_state_toggled)

func _state_toggled() -> void:
	if state.enabled:
		monitoring = true
		for body: Node in get_overlapping_bodies():
			_object_entered(body)
		for area: Node in get_overlapping_areas():
			_object_entered(area)
	else:
		for body: Node in get_overlapping_bodies():
			_object_left(body)
		for area: Node in get_overlapping_areas():
			_object_left(area)
	
	monitoring = state.enabled

func _object_entered(area: Node) -> void:
	var component: LocalLightComponent = _get_component_from_node(area)
	_add_component(component)

func _object_left(body: Node3D) -> void:
	var component: LocalLightComponent = _get_component_from_node(body)
	_remove_component(component)

func _get_component_from_node(node: Node) -> LocalLightComponent:
	if node is LocalLightComponent:
		return node
	for child: Node in node.get_children():
		var result: Node = _get_component_from_node(child)
		if result:
			return result
	return null

func _add_component(light_component: LocalLightComponent) -> void:
	if light_component == null:
		return
	light_component.add_affected(local_light)

func _remove_component(light_component: LocalLightComponent) -> void:
	if light_component == null:
		return
	
	light_component.erase_affected(local_light)
