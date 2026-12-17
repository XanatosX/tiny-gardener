class_name UiPlantStats extends RefCounted

var plant: PlantComponent
var water: WaterComponent
var nutrition: NutritionComponent
var health: HealthComponent

var data: PlantData:
	get():
		return plant.plant

func _init(plant_component: PlantComponent,
		   water_component: WaterComponent,
		   nutrition_component: NutritionComponent,
		   health_component: HealthComponent) -> void:
	plant = plant_component
	water = water_component
	nutrition = nutrition_component
	health = health_component