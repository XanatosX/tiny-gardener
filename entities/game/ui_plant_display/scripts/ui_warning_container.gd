class_name WarningContainer extends FlowContainer

@export var warning_threshold: WarningThreshold

@export var water_icon: UiWarningRect
@export var nutrition_icon: UiWarningRect
@export var health_icon: UiWarningRect

var _controlled_icons: Array[Control] = []

func _ready() -> void:
	assert(warning_threshold != null, "Missing warning threshold")
	assert(water_icon != null, "Missing water icon")
	assert(nutrition_icon != null, "Missing nutrition icon")
	assert(health_icon != null, "Missing health icon")
	_controlled_icons.append(water_icon)
	_controlled_icons.append(nutrition_icon)
	_controlled_icons.append(health_icon)
	_clear()

func water_percentage_changed(value: float) -> void:
	_change_icon(water_icon, value)

func nutrition_percentage_changed(value: float) -> void:
	_change_icon(nutrition_icon, value)

func health_percentage_changed(value: float) -> void:
	_change_icon(health_icon, value)

func _change_icon(icon: UiWarningRect, value: float) -> void:
	var severity: WarningThreshold.Severity = warning_threshold.get_severity(value)
	icon.update_severity(severity)

func _clear() -> void:
	for icon: Control in _controlled_icons:
		icon.visible = false

func _exit_tree() -> void:
	for icon: Control in _controlled_icons:
		icon.queue_free()
	_controlled_icons.clear()

