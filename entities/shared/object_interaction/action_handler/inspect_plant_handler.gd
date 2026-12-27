class_name InspectPlantHandler extends ActionHandler

@export var pot_component: PotComponent

var _inspect_system: InspectSystem
var _last_set: UiPlantStats

func _ready() -> void:
	assert(pot_component != null, "Missing pot component")
	await systems.wait_for_system_register_by_type(InspectSystem)
	_inspect_system = systems.get_system_by_type(InspectSystem)
	assert(_inspect_system != null, "Missing inspect system")

func is_available() -> bool:
	return pot_component.is_active() and pot_component.has_plant()

func can_execute(_item: Item) -> bool:
	return pot_component.is_active() and pot_component.has_plant()

func execute(_item: Item) -> bool:
	var data_set: UiPlantStats = pot_component.get_display_stats()
	if data_set == _last_set:
		return true
	_last_set = data_set
	_inspect_system.inspect_plant(data_set)
	return true