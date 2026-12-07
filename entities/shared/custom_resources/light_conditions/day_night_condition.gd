class_name DayNightCondition extends LightCondition

@export_flags("Morning", "Midday", "Evening", "Midnight") var active_day_times: int = 8

func evaluate(global_state: GlobalLightEvaluationState, _light_state: LightControllerComponent) -> bool:
	var result: bool = false

	match global_state.day_time:
		DayNightCycleSystem.DayTime.SUNRISE:
			result = (active_day_times & 1) != 0
		DayNightCycleSystem.DayTime.MIDDAY:
			result = (active_day_times & 2) != 0
		DayNightCycleSystem.DayTime.SUNSET:
			result = (active_day_times & 4) != 0
		DayNightCycleSystem.DayTime.MIDNIGHT:
			result = (active_day_times & 8) != 0
		_:
			result = false
	return result
