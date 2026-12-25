class_name DayNightCycleSystem extends TickDependentSystem

enum DayTime
{
	NONE,
	SUNRISE,
	MIDDAY,
	SUNSET,
	MIDNIGHT,
}

signal sunset()
signal midday()
signal sunrise()
signal midnight()
signal day_time_changed(day_time: DayTime)
signal day_percentage(percentage: float)

@export var configuration: DayConfiguration

var _current_day_phase: DayTime = DayTime.NONE

var _current_day_tick: int = 0
var _loaded_day_tick: int = -1
var _sunrise_tick: int = 0
var _midday_tick: int = 0
var _sunset_tick: int = 0
var _midnight_tick: int = 0

var _current_day: int = 1

var _tracked_components: Array[DayNightComponent] = []

func _ready() -> void:
	assert(configuration != null, "Missing day configuration")
	signal_initialize_finish()
	_set_initial_time()
	
	if not SaveGameService.has_save():
		push_error("Missing save data to restore day night system")
		return
	
	if not SaveGameService.is_new_save():
		var save: WorldData = SaveGameService.get_save()
		_current_day = save.current_day
		_current_day_tick = save.day_time_tick

		_on_tick()
		_current_day_tick -= 1

func _new_component(node: Node) -> void:
	if node is DayNightComponent and not _tracked_components.has(node):
		_tracked_components.append(node)

func _component_leaving(node: Node) -> void:
	if not node is DayNightComponent:
		return
	_tracked_components.erase(node)

func _set_initial_time() -> void:
	_sunrise_tick = int(configuration.day_length * 0.25)
	_midday_tick = int(configuration.day_length * 0.5)
	_sunset_tick = int(configuration.day_length * 0.75)
	_midnight_tick = configuration.day_length

	if _loaded_day_tick != -1:
		_current_day_tick = _loaded_day_tick
		return

	match configuration.day_start_time:
		DayTime.SUNRISE: 
			_current_day_tick = _sunrise_tick
		DayTime.MIDDAY:
			_current_day_tick = _midday_tick
		DayTime.SUNSET:
			_current_day_tick = _sunset_tick
		DayTime.MIDNIGHT:
			_current_day_tick = _midnight_tick
		
func _on_tick() -> void:
	var percentage: float = float(_current_day_tick) / float(configuration.day_length)
	day_percentage.emit(percentage)
	_define_current_state()
	
	_current_day_tick += 1
	if _current_day_tick >= configuration.day_length:
		_current_day_tick = 0
		_current_day += 1

	for component: DayNightComponent in _tracked_components:
		component.day_tick = _current_day_tick
		component.day_percentage = float(_current_day_tick) / float(configuration.day_length)
		component.current_time = _current_day_phase
		component.day_number = _current_day

func _define_current_state() -> void:
	if _current_day_tick < _sunrise_tick or _current_day_tick > _midnight_tick:
		_change_day_time(DayTime.MIDNIGHT)
	elif _current_day_tick < _midday_tick:
		_change_day_time(DayTime.SUNRISE)
	elif _current_day_tick < _sunset_tick:
		_change_day_time(DayTime.MIDDAY)
	else:
		_change_day_time(DayTime.SUNSET)

func _change_day_time(day_time: DayTime) -> void:
	if day_time == _current_day_phase:
		return
	_current_day_phase = day_time
	match day_time:
		DayTime.SUNRISE: 
			sunrise.emit()
			day_time_changed.emit(DayTime.SUNRISE)
		DayTime.MIDDAY:
			midday.emit()
			day_time_changed.emit(DayTime.MIDDAY)
		DayTime.SUNSET:
			sunset.emit()
			day_time_changed.emit(DayTime.SUNSET)
		DayTime.MIDNIGHT:
			midnight.emit()
			day_time_changed.emit(DayTime.MIDNIGHT)

func get_current_day_time() -> DayTime:
	return _current_day_phase

func collect_save(world_data: WorldData) -> void:
	world_data.day_time_tick = _current_day_tick
	world_data.current_day = _current_day