class_name WaterComponent extends SaveableComponent

@export var max_water_level: float = 100
@export var water_level: float = 0:
	set(value):
		if value != _water_level:
			state_changed.emit()
		_water_level = clampf(value, 0, max_water_level)
		
	get():
		return _water_level

var _water_level: float = 0

func get_water_modifier() -> float:
	if _water_level > 0:
		return 1.0
	return 0.0

func add_water(amount: float) -> void:
	water_level += amount

func get_as_percentage() -> float:
	return water_level / max_water_level

func get_unique_identifier() -> StringName:
	return &""

func _get_saved_properties() -> Array[StringName]:
	return ["max_water_level", "water_level"]
