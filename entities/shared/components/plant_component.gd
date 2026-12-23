class_name PlantComponent extends SaveableComponent

signal fully_grown()
signal plant_changed(plant_data: PlantData)
signal growth_state_changed(state: int)

@export var plant: PlantData = null:
		set(value):
			if value != null:
				_plant_identifier = value.get_identifier()
				_plant = value.duplicate_deep()
			else:
				_plant_identifier = ""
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

@export var dead_plant_identifier: StringName = &"dead_plant"

var _plant: PlantData = null
var _plant_identifier: String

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
	health_component.died.connect(_set_dead_plant)

func _set_dead_plant() -> void:
	var dead_plant: Item = ItemService.get_item(dead_plant_identifier)
	if dead_plant == null or not dead_plant is PlantData:
		assert(false, "Dead plant not found")
		return
	plant = dead_plant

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

func get_unique_identifier() -> StringName:
	return &""

func get_save_state() -> Dictionary[StringName, Variant]:
	if _plant == null:
		return {}
	return super()

func get_total_growth_percentage() -> float:
	var max_growth_points: float = 0
	var base_completed: float = 0
	for stage: int in _max_grow_stage:
		if stage < _current_stage:
			base_completed += _plant.get_growth_point_for_stage(stage)
		max_growth_points += _plant.get_growth_point_for_stage(stage)
	
	if max_growth_points > 0.0:
		return (base_completed + _growth_point) / max_growth_points
	return 0.0

func apply_save_state(state: Dictionary) -> void:
	if state.is_empty():
		return
	super(state)


	if _plant_identifier != "":
		var data: PlantData = ItemService.get_item(_plant_identifier)
		if data == null:
			push_error("Tried to restore non existing item id %s" % _plant_identifier)
			return
		_plant = data.duplicate_deep()
		plant_changed.emit(_plant)
		growth_state_changed.emit(_current_stage)
		if (_current_stage >= _max_grow_stage):
			fully_grown.emit()

func _get_saved_properties() -> Array[StringName]:
	return [ "_plant_identifier", "_current_stage",  "_growth_point"]