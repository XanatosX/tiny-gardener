class_name SituationPotsContainPlantsValidation extends SituationValidation

## If set to false, it will check for missing plants instead
@export var check_for_plant_existing: bool = true
@export var ignored_plants: Array[StringName] = [&"dead_plant"]

func is_valid(systems: Systems) -> bool:
	var pot_spawner: PotManagerSystem = systems.get_system_by_type(PotManagerSystem)
	if pot_spawner == null:
		return false
	for component: PotComponent in pot_spawner.get_pot_components():
		if not component.has_plant():
			continue
		if component.plant_component != null and component.plant_component.plant != null and not ignored_plants.has(component.plant_component.plant.get_identifier()):
			return check_for_plant_existing
	return not check_for_plant_existing