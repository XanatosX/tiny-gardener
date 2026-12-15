class_name RandomLifetime extends TickComponent

signal life_over()

@export var min_lifetime_ticks: int = 5
@export var max_lifetime_ticks: int = 10

var _current_tick: int = 0
var _ticks_to_life: int = 0
var alive: bool = true

func _ready() -> void:
	assert(min_lifetime_ticks < max_lifetime_ticks, "Min needs to be lower than max lifetime ticks")
	_ticks_to_life = randi_range(min_lifetime_ticks, max_lifetime_ticks)

func tick() -> void:
	if _current_tick > _ticks_to_life:
		life_over.emit()
		alive = false
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	_current_tick += 1