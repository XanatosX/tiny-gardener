class_name TickProgressionComponent extends TickComponent

signal percentage_changed(percentage: float)
signal completed()

@export var start_enabled: bool = false
@export var ticks_to_complete: int = 10

var enabled: bool
var previous_percentage: float
var target_percentage: float
var _started: bool = false
var _current_tick: int = 0

func _ready() -> void:
	enabled = start_enabled

func tick() -> void:
	if not enabled:
		_started = false
		return
	if not _started:
		_current_tick = 0
		_started = true
		return
	
	_current_tick += 1
	previous_percentage = target_percentage
	target_percentage = float(_current_tick) / float(ticks_to_complete)
	percentage_changed.emit(target_percentage)
	if _current_tick >= ticks_to_complete:
		_started = false
		enabled = false
		completed.emit()
		target_percentage = 1.0

func enable() -> void:
	if enabled:
		return
	enabled = true