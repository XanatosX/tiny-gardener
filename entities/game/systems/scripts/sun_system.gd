class_name SunSystem extends System

var _inject_day_night_system: DayNightCycleSystem
var _tracked_components: Array[SunLightComponent]

var _configuration: DayConfiguration:
	get():
		return _inject_day_night_system.configuration

func injection_completed() -> void:
	assert(_inject_day_night_system != null, "Missing day night cycle system")
	_inject_day_night_system.day_percentage.connect(_percentage_changed)


	signal_initialize_finish()

func _new_component(node: Node) -> void:
	if node is SunLightComponent and not _tracked_components.has(node):
		_tracked_components.append(node)

func _component_leaving(node: Node) -> void:
	if not node is SunLightComponent:
		return
	_tracked_components.erase(node)

func _percentage_changed(percentage: float) -> void:
	if not system_ready():
		await system_initialized

	for component: SunLightComponent in _tracked_components:
		var component_percentage: float = percentage + component.rotation_offset
		if component_percentage > 1.0:
			component_percentage = component_percentage - 1.0
		var rotation: float = component_percentage * 360.0
		var color: Color = _configuration.day_night_color.sample(component_percentage)
		var energy: float = _configuration.sun_energy.sample(component_percentage)

		component.target_light_color = color
		component.target_light_energy = energy
		component.target_rotation_degree = rotation