class_name PotComponent extends SaveableComponent

signal id_set()

@export var plant_component: PlantComponent
@export var health_component: HealthComponent
@export var water_component: WaterComponent
@export var nutrition_component: NutritionComponent


var _active: bool = false

var _id: int = -1
var active_plant: PlantData

func _ready() -> void:
	assert(plant_component != null, "Missing plant component")
	assert(health_component != null, "Missing health component")
	assert(water_component != null, "Missing water component")
	assert(nutrition_component != null, "Missing nutrition component")
	
	if not id_is_set():
		await id_set

	claim_save_ownership(plant_component)
	claim_save_ownership(health_component)
	claim_save_ownership(water_component)
	claim_save_ownership(nutrition_component)
	super()

func set_id(id: int) -> void:
	if id_is_set():
		push_warning("Tried to overwrite id after one was already set!")
		return
	_id  = id
	id_set.emit()

func id_is_set() -> bool:
	return _id != -1

func get_id() -> int:
	return _id

func has_plant() -> bool:
	return plant_component.plant != null

func is_active() -> bool:
	return _active

func change_active_state(new_state: bool) -> void:
	_active = new_state

func _get_growth_points() -> float:
	return water_component.get_water_modifier() * nutrition_component.get_nutrition_modifier()

func growth_plant() -> void:
	if not has_plant() or not is_active():
		return
	var growth: float = _get_growth_points()
	if growth <= 0:
		_plant_dying()
		return
	
	var water_requirement: float = plant_component.plant.growing_water_requirement
	var nutrition_requirement: float = plant_component.plant.growing_nutrition_requirement
	if plant_component.is_fully_grown():
		water_requirement = plant_component.plant.sustainable_water_requirement
		nutrition_requirement = plant_component.plant.sustainable_nutrition_requirement
	water_component.add_water(-water_requirement)
	nutrition_component.add_nutrition(-nutrition_requirement)

	plant_component.grow_plant(growth)

func _plant_dying() -> void:
	if not has_plant() or not plant_component.plant.plant_can_die:
		return
	health_component.add_health(-1)

func get_save_state() -> Dictionary[StringName, Variant]:
	var state: Dictionary[StringName, Variant] = {}
	if not _active:
		return state
	state = super()
	state[&"plant_component"] = plant_component.get_save_state()
	state[&"health_component"] = health_component.get_save_state()
	state[&"water_component"] = water_component.get_save_state()
	state[&"nutrition_component"] = nutrition_component.get_save_state()

	return state

func get_display_stats() -> UiPlantStats:
	return UiPlantStats.new(plant_component, water_component, nutrition_component, health_component)

func apply_save_state(state: Dictionary) -> void:
	super(state)
	if state.has(&"plant_component"):
		plant_component.apply_save_state(state[&"plant_component"])
	if state.has(&"health_component"):
		health_component.apply_save_state(state[&"health_component"])
	if plant_component.plant == null:
		health_component.reset()
	if state.has(&"water_component"):
		water_component.apply_save_state(state[&"water_component"])
	if state.has(&"nutrition_component"):
		nutrition_component.apply_save_state(state[&"nutrition_component"])
	state_changed.emit()

func get_unique_identifier() -> StringName:
	return "pot_component_%s" % [str(get_id())]

func _get_saved_properties() -> Array[StringName]:
	return ["_active"]