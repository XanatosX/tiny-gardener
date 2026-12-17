class_name InspectSystem extends System

signal request_item_inspect(item: CollectableItem)
signal request_plant_inspect(data: UiPlantStats)
signal request_close_plant_inspect()

func inspect_collectable(item: CollectableItem) -> void:
	request_item_inspect.emit(item)

func inspect_plant(data: UiPlantStats) -> void:
	request_plant_inspect.emit(data)

func close_plant_inspect() -> void:
	request_close_plant_inspect.emit()