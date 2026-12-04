class_name LightSystem extends TickDependentSystem

var _inject_day_night_system: DayNightCycleSystem

var _tracked_components: Array[LightControllerComponent] = []

var _global_state: GlobalLightEvaluationState

func injection_completed() -> void:
	assert(_inject_day_night_system != null, "Missing day night system")
	_inject_day_night_system.day_time_changed.connect(_update_global_day_time)
	_global_state = GlobalLightEvaluationState.new()
	_update_global_day_time(_inject_day_night_system.get_current_day_time())
	super()

func _update_global_day_time(day_time: DayNightCycleSystem.DayTime) -> void:
	_global_state.day_time = day_time

func _new_component(node: Node) -> void:
	if node is LightControllerComponent:
		if _tracked_components.has(node):
			return
		if node.light_condition != null and not node.light_condition.evaluate(_global_state, node):
			node.light_component.set_energy_multiplier(0)
			node.state_component.enabled = false
		
		_tracked_components.append(node)
		if not node.tree_exiting.is_connected(_node_leaving):
			node.tree_exiting.connect(_node_leaving.bind(node))

func _node_leaving(node: Node) -> void:
	if node is not LightControllerComponent or not _tracked_components.has(node):
		return

	if node.tree_exiting.is_connected(_node_leaving):
		node.tree_exiting.disconnect(_node_leaving)
	_tracked_components.erase(node)

func _on_tick() -> void:
	for light: LightControllerComponent in _tracked_components:
		_validate_light_state(light)


func _validate_light_state(light: LightControllerComponent) -> void:
		if not light.state_component.enabled:
			light.light_component.set_energy_multiplier(0)
		if light.transition_state != null:
			return

		var evaluated_state: bool = light.state_component.enabled
		if light.light_condition != null:
			evaluated_state = light.light_condition.evaluate(_global_state, light)
		if evaluated_state == light.state_component.enabled:
			return

		var state: TransitionState = TransitionState.new()
		state.target_enabled = evaluated_state
		state.start_intensity = light.light_component.get_energy_multiplier()
		state.current_intensity = state.start_intensity
		state.finished.connect(_on_transition_finished.bind(light))

		light.transition_state = state
		light.light_transition.start(light, state)

func _on_transition_finished(light: LightControllerComponent) -> void:
	if light.transition_state == null:
		return
	
	light.state_component.enabled = light.transition_state.target_enabled
	light.light_component.set_energy_multiplier(light.transition_state.current_intensity)
	light.base_multiplier = light.transition_state.current_intensity
	if light.transition_state.finished.is_connected(_on_transition_finished):
		light.transition_state.finished.disconnect(_on_transition_finished)
	light.transition_state = null

func _process(delta: float) -> void:
	for light: LightControllerComponent in _tracked_components:
		_handle_transition_light(light)
		_update_light_effect(light, delta)
		
func _update_light_effect(light: LightControllerComponent, delta: float) -> void:
	if not light.state_component.enabled or light.light_effect == null:
		return
	
	var multiplier: float = light.base_multiplier
	light.light_component.set_energy_multiplier(multiplier * light.light_effect.apply(multiplier, delta))

func _handle_transition_light(light: LightControllerComponent) -> void:
	if light.transition_state == null:
		return
	var _energy_multiplier: float = light.transition_state.current_intensity
	light.light_component.set_energy_multiplier(_energy_multiplier)
	light.base_multiplier = _energy_multiplier
