class_name PotManagerSystem extends System

signal pots_initialized()

@export var rows: int = 1
@export var columns: int = 1
@export var separation_in_meter: float = 1
@export var pot_template: PackedScene
@export var target_node: Node3D

@export var allowed_upgrade_categories: Array[UpgradeCategory]
@export_group("Debug")
@export var fully_unlocked: bool = false

var _pot_collection: Dictionary[int, PotVisuals] = {}
var _current_pot_index: int = 0

func _enter_tree() -> void:
	_spawn_pots()

func _ready() -> void:
	super()
	if not _systems.is_node_ready():
		await _systems.ready
	Console.register_command(Command.create("unlock_pot")
									.calling_method(_console_unlock_pot)
									.with_argument(CommandArgument.create("amount")
																  .of_type(CommandArgument.Type.INT)
																  .with_description("Number of pots to unlock")
																  .with_default_value("1")
																  .with_predefined_value(1)
																  .with_predefined_value(5)
																  .with_predefined_value(10)
																  .finalize() 
												  )
									.documentation()
									.with_description("Add n amount of pots to the grid")
									.with_long_description("Command will unlock n pots to be used as planting pots")
									.finalize()
							)
	pots_initialized.emit()
	signal_initialize_finish()

func _console_unlock_pot(amount: int) -> void:
	for i: int in amount:
		unlock_pot()

func _create_new_pot() -> PotVisuals:
	var pot: PotVisuals = pot_template.instantiate() as PotVisuals
	return pot
		
func _spawn_pots() -> void:	
	var offset: Vector3 = Vector3((rows * separation_in_meter) / 2, 0, (columns * separation_in_meter) / 2)
	var id: int = 0
	for x: int in rows:
		for y: int in columns:
			var pot_visuals: PotVisuals = _create_new_pot()
			pot_visuals.initialize(id)
			target_node.add_child(pot_visuals)
			pot_visuals.position = Vector3(x * separation_in_meter, 0, y * separation_in_meter) - offset
			pot_visuals.toggle_active_state(false)
			_pot_collection.set(id, pot_visuals)
			id += 1

func unlock_pot() -> void:
	if _current_pot_index > _pot_collection.size():
		return
	var index: int = clampi(_current_pot_index, 0, _pot_collection.size())
	if not _pot_collection[index].is_active():
		_pot_collection[index].toggle_active_state(true)
	
	_current_pot_index += 1

func upgrades_changed(upgrades: Dictionary[UpgradeItem, int]) -> void:
	var unlock_counter: int = 0
	for upgrade: UpgradeItem in upgrades:
		for behavior: UpgradeAction in upgrade.upgrade_behavior:
			if not allowed_upgrade_categories.has(behavior.category):
				continue
			for i: int in upgrades.get(upgrade):
				unlock_counter += 1
				if unlock_counter > _current_pot_index:
					unlock_pot()
		
func get_pot_components() -> Array[PotComponent]:
	var return_data: Array[PotComponent] = []
	for pot: PotVisuals in _pot_collection.values():
		if not pot.is_active():
			continue
		var component: PotComponent = pot.get_pot_data()
		if component == null:
			continue
		return_data.append(component)
	return return_data