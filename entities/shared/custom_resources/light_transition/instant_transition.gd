class_name InstantTransition extends LightTransition

func start(light_controller: LightControllerComponent, state: TransitionState) -> void:
	var intensity: float = 0.0
	if state.target_enabled:
		intensity = 1.0
	state.current_intensity = intensity
	state.finished.emit()