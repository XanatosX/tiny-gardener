class_name HealthComponent extends SaveableComponent

signal died()
signal healed()
signal damaged()

var max_health: float = 0
var health: float:
	set(value):
		_health = clampf(value, 0, max_health)
		if value != _health:
			state_changed.emit()
	get():
		return _health

var _health: float

func reset() -> void:
	max_health = 0
	health = 0

func add_health(value: float) -> void:
	if value > 0:
		healed.emit()
	if value < 0:
		damaged.emit()
	health += value

	if not is_alive():
		died.emit()

func get_health_percentage() -> float:
	if max_health == 0:
		return 1.0
	return health / max_health

func is_alive() -> bool:
	return _health > 0

func get_unique_identifier() -> StringName:
	return &""

func _get_saved_properties() -> Array[StringName]:
	return ["max_health", "health"]