class_name PotComponent extends Component

signal id_set()

@export var plant_component: PlantComponent
@export var health_component: HealthComponent
@export var water_component: WaterComponent
@export var nutrition_component: NutritionComponent

var _growth_system: GrowthSystem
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

	health_component.died.connect(_set_dead_plant)

func set_id(id: int) -> void:
	if id_is_set():
		push_warning("Tried to overwrite id after one was already set!")
		return
	_id  = id
	id_set.emit()

func _set_dead_plant() -> void:
	print("Dead")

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
		nutrition_requirement = plant_component.plant.sustainable_water_requirement
	water_component.add_water(-water_requirement)
	nutrition_component.add_nutrition(-nutrition_requirement)

	plant_component.grow_plant(growth)

func _plant_dying() -> void:
	if not has_plant() or not plant_component.plant.plant_can_die:
		return
	health_component.add_health(-1)

func _exit_tree() -> void:
	if _growth_system == null:
		return
	_growth_system.unregister(self)