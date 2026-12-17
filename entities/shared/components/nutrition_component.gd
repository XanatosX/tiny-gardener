class_name NutritionComponent extends SaveableComponent

@export var max_nutrition: float = 100
@export var max_nutrition_bonus_if_full: float = 2.0
@export var nutrition: float = 0:
	set(value):
		_nutrition = clampf(value, 0, max_nutrition)
		if value != _nutrition:
			state_changed.emit()
	get():
		return _nutrition

var _nutrition: float = 0

func get_nutrition_modifier() -> float:
	var percentage_filled: float = nutrition / max_nutrition
	return max_nutrition_bonus_if_full * percentage_filled

func add_nutrition(value: float) -> void:
	nutrition += value

func get_as_percentage() -> float:
	return nutrition / max_nutrition

func get_unique_identifier() -> StringName:
	return &""

func _get_saved_properties() -> Array[StringName]:
	return ["max_nutrition", "nutrition", "max_nutrition_bonus_if_full"]