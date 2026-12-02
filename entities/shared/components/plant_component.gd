class_name PlantComponent extends ChangeableComponent

signal fully_grown()
signal plant_changed(plant_data: PlantData)
signal growth_state_changed(state: int)

@export var plant: PlantData = null:
		set(value):
			if value != null:
				_plant = value.duplicate_deep()
			else:
				_plant = null
			_current_stage = 0
			_growth_point = 0.0
			health_component.reset()
			if value != null:
				health_component.max_health = value.initial_plant_health
				health_component.health = value.initial_plant_health
			plant_changed.emit(_plant)
		get():
			return _plant

@export var health_component: HealthComponent
var _plant: PlantData = null

var _current_stage: int = 0
var _growth_point: float = 0.0
var _max_grow_stage: int:
	get():
		if _plant == null:
			return 0
		return _plant.grow_stages - 1

func _ready() -> void:
	assert(health_component != null, "Missing health component")
	health_component.health = 0

func has_plant() -> bool:
	return _plant != null

func plant_is_alive() -> bool:
	return health_component.is_alive()

func is_fully_grown() -> bool:
	return _current_stage >= _max_grow_stage

func grow_plant(growth: float) -> void:
	if is_fully_grown():
		return
	_growth_point += growth
	if _growth_point >= _plant.get_growth_point_for_stage(_current_stage):
		_growth_point -= _plant.get_growth_point_for_stage(_current_stage)
		_current_stage += 1
		_current_stage = clampi(_current_stage, 0, _max_grow_stage)
		growth_state_changed.emit(_current_stage)
		state_changed.emit()
		if is_fully_grown():
			fully_grown.emit()