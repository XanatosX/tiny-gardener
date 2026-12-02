class_name PotWarningDisplay extends Node3D

signal water_state_changed(severity: WarningSymbol.Severity)
signal nutrition_state_changed(severity: WarningSymbol.Severity)
signal health_state_changed(severity: WarningSymbol.Severity)

@export var pot_visuals: PotVisuals
@export var water_component: WaterComponent
@export var nutrition_component: NutritionComponent
@export var health_component: HealthComponent

@export var warning_percentage: float = 0.25
@export var critical_percentage: float = 0.15

var _camera: Camera3D:
	get():
		if _camera == null:
			_camera = get_viewport().get_camera_3d()
		return _camera

func _ready() -> void:
	assert(pot_visuals != null, "Missing pot visuals")
	assert(water_component != null, "Missing water component")
	assert(nutrition_component != null, "Missing nutrition component")
	assert(health_component != null, "Missing health component")
	active_state_changed(pot_visuals.is_active())
	pot_visuals.active_state_changed.connect(active_state_changed)
	visible = true

func _process(_delta: float) -> void:
	assert(_camera != null, "Missing camera?")
	look_at(_camera.global_position)
	_calculate_water()
	_calculate_nutrition()
	_calculate_health()

func _get_severity_for(current_value: float, max_value: float) -> WarningSymbol.Severity:
	return _get_severity_for_percentage(current_value / max_value)

func _get_severity_for_percentage(percentage: float) -> WarningSymbol.Severity:
	if percentage <= critical_percentage:
		return WarningSymbol.Severity.CRITICAL
	if percentage <= warning_percentage:
		return WarningSymbol.Severity.WARNING

	return WarningSymbol.Severity.NONE
		

func _calculate_water() -> void:
	water_state_changed.emit(_get_severity_for(water_component.water_level, water_component.max_water_level))

func _calculate_nutrition() -> void:
	nutrition_state_changed.emit(_get_severity_for(nutrition_component.nutrition, nutrition_component.max_nutrition))

func _calculate_health() -> void:
	health_state_changed.emit(_get_severity_for_percentage(health_component.get_health_percentage()))

func active_state_changed(new_state: bool) -> void:
	if new_state:
		process_mode = Node.PROCESS_MODE_INHERIT
	else:
		process_mode = Node.PROCESS_MODE_DISABLED
