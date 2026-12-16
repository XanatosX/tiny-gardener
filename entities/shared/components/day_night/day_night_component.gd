class_name DayNightComponent extends Component

var day_tick: float = 0.0
var day_percentage: float = 0.0
var day_number: int = 0
var current_time: DayNightCycleSystem.DayTime:
	set(value):
		current_time = value
		state_changed.emit()