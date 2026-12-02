class_name PotVisuals extends DynamicActionObject

signal active_state_changed(new_state: bool)

@export var dead_plant_data: PlantData = preload("res://entities/game/plant_pot/resources/dead_plant.tres")

@onready var interaction_area: Area3D = $"%InteractionArea"
@onready var _pot_component: PotComponent = $"%PotComponent"

var _active: bool = false

func _ready() -> void:
	assert(_pot_component != null, "Missing pot component!")
	_pot_component.state_changed.connect(_pot_changed)
	if not _active:
		visible = false
	active_state_changed.emit(visible)

func initialize(id: int, active: bool = false) -> void:
	if not is_node_ready():
		await ready
	_pot_component.set_id(id)
	_pot_component.change_active_state(active)

func get_pot_data() -> PotComponent:
	return _pot_component

func _pot_changed() -> void:
	_active = _pot_component.is_active()
	visible = _pot_component.is_active()

func toggle_active_state(new_state: bool) -> void:
	if _pot_component == null and not is_node_ready():
		await ready
	if _pot_component != null and not _pot_component.is_node_ready():
		await _pot_component.ready
	_pot_component.change_active_state(new_state)

	_active = new_state
	visible = new_state
	process_mode = Node.PROCESS_MODE_INHERIT
	if not new_state:
		process_mode = Node.PROCESS_MODE_DISABLED
	
	active_state_changed.emit(visible)

func is_active() -> bool:
	return is_unlocked()

func is_unlocked() -> bool:
	return _active