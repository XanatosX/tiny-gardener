class_name RandomOnOffLightTransition extends LightTransition

## The min seconds to randomize the on or off time
@export_range(0, 5, 0.01) var min_on_off_state_randomizer: float = 0
## The max seconds to randomize the on or off time
@export_range(0.5, 5, 0.01) var max_on_off_state_randomizer: float = 0.5

var _number_generated: bool = false
var _random_number: float = 0

func start(light_controller: LightControllerComponent, state: TransitionState) -> void:
	if state == null:
		return
	await light_controller.get_tree().create_timer(_get_random_number()).timeout
	var intensity: float = 0.0
	if state.target_enabled:
		intensity = 1.0
	state.current_intensity = intensity
	state.finished.emit()

func _get_random_number() -> float:
	if _number_generated:
		return _random_number
	_random_number = randf_range(min_on_off_state_randomizer, max_on_off_state_randomizer)
	_number_generated = true
	return _get_random_number()