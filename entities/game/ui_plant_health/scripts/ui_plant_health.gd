class_name UIPlantHealth extends Control

signal update_max_nutrition(new_value: float)
signal update_nutrition(new_value: float)

signal update_max_water(new_value: float)
signal update_water(new_value: float)

signal update_plant_name(plant_name: String)

@export var no_plant_name: TextTranslation = null

var _tracked_pot: PotComponent = null

func _init() -> void:
	visible = false

func show_pot_data(pot_component: PotComponent) -> void:
	assert(pot_component != null, "Pot should never be null!")

	if pot_component != _tracked_pot:
		_disconnect_pot()
	_tracked_pot = pot_component
	if not _tracked_pot.plant_component.plant_changed.is_connected(_data_updated):
		_tracked_pot.plant_component.plant_changed.connect(_data_updated)
	
	_communicate_plant_name(pot_component)
	var nutrition_component: NutritionComponent = _tracked_pot.nutrition_component
	var water_component: WaterComponent = _tracked_pot.water_component
	update_max_nutrition.emit(nutrition_component.max_nutrition)
	update_max_water.emit(water_component.max_water_level)
	update_water.emit(water_component.water_level)
	update_nutrition.emit(nutrition_component.nutrition)
	show()

func hide_ui() -> void:
	_disconnect_pot()
	_tracked_pot = null
	hide()

func _disconnect_pot() -> void:
	if _tracked_pot == null:
		return
	
	_tracked_pot.plant_component.plant_changed.disconnect(_data_updated)

func _data_updated(plant_data: PlantData) -> void:
	if plant_data == null:
		return
	update_plant_name.emit(plant_data.display_name.get_text())

func _communicate_plant_name(pot_component: PotComponent) -> void:
	if not pot_component.plant_component.plant_is_alive():
		update_plant_name.emit(no_plant_name.get_text())
		return
	_data_updated(pot_component.plant_component.plant)

func _process(_delta: float) -> void:
	if _tracked_pot == null or _tracked_pot.plant_component == null:
		return
	update_water.emit(_tracked_pot.water_component.water_level)
	update_nutrition.emit(_tracked_pot.nutrition_component.nutrition)
