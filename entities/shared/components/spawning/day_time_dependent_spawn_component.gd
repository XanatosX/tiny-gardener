class_name DayTimeDependentSpawnComponents extends DataDriveTriggerComponent

@export var day_night_component: DayNightComponent
@export var spawn_time: DayNightCycleSystem.DayTime = DayNightCycleSystem.DayTime.SUNRISE
@export_range(0, 100, 1, "suffix:%") var spawn_chance: float = 25:
	set(value):
		spawn_chance = clampf(value, 0.0, 100.0)

var _last_state: DayNightCycleSystem.DayTime

func _ready() -> void:
	assert(day_night_component != null, "Missing day night component")
	day_night_component.state_changed.connect(_state_changed)

func _get_spawn_chance() -> float:
	return spawn_chance / 100.0

func _state_changed() -> void:
	if _last_state == day_night_component.current_time:
		return
	_last_state = day_night_component.current_time
	if day_night_component.current_time != spawn_time:
		return
	if randf() <= _get_spawn_chance():
		triggered.emit()