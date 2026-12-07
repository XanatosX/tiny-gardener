class_name RandomEffect extends LightEffect

@export var effects: Array[LightEffect]
@export_range(0,1, 0.01, "percentage") var random_probability: float = 1

var _effect: LightEffect
var _effect_generated: bool = false


func apply(base: float, delta: float) -> float:
	if _get_random_effect() == null:
		return base
	return _get_random_effect().apply(base, delta)

func _get_random_effect() -> LightEffect:
	if _effect_generated:
		return _effect
	_effect_generated = true
	if randf() > random_probability:
		return null
	if _effect == null:
		_effect = effects.pick_random().duplicate_deep()
		effects.clear()
	return _effect
