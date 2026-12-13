class_name SmoothPathFollower extends PathFollow3D

@export var interpolation_duration: float = 0.5
@export var tick_component: TickProgressionComponent

var _alpha: float = 1.0

func _ready() -> void:
	assert(tick_component != null, "Missing tick component")
	tick_component.percentage_changed.connect(_on_percentage_changed)

func _on_percentage_changed(_percentage: float) -> void:
	_alpha = 0.0

func _process(delta: float) -> void:
	if not tick_component.enabled:
		return

	_alpha = minf(_alpha + delta / interpolation_duration, 1.0 )
	progress_ratio = lerpf(tick_component.previous_percentage, tick_component.target_percentage, _alpha)
