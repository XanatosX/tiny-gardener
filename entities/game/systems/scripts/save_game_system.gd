class_name SaveGameSystem extends System

const DEPENDENCIES: Array[String]= [
	"PotManagerSystem",
	"DayNightCycleSystem",
	"GameDataSystem",
	"SituationManager",
]

signal saving_started()
signal game_saved()

@export var player: PlayerController

var _auto_save_timer: Timer = null

var _game_data_system: GameDataSystem:
	get():
		if _game_data_system == null:
			_game_data_system = _systems.get_system_by_type(GameDataSystem)
		return _game_data_system

var _pot_management_system: PotManagerSystem:
	get():
		if _pot_management_system == null:
			_pot_management_system = _systems.get_system_by_type(PotManagerSystem)
		return _pot_management_system

func _ready() -> void:
	super()
	assert(player != null, "Missing player")
	tree_exiting.connect(_unregister_commands)
	_register_commands()

	for required_system: String in DEPENDENCIES:
		print_debug("Waiting for %s" % required_system)
		## @Todo: Resolve those requirements with types
		await get_systems().wait_for_system_register(required_system)
		await get_systems().wait_for_system_ready_up(required_system)
		print_debug("Wait is over %s" % required_system)
	
	await get_tree().process_frame	

	var settings: GameSettings = SettingsService.get_settings()
	var auto_save_interval_seconds: float = settings.auto_save_interval_minutes * 60
	_auto_save_timer = Timer.new()
	_auto_save_timer.one_shot = false
	add_child(_auto_save_timer)
	_auto_save_timer.timeout.connect(save_game)
	if settings.auto_save_active:
		_auto_save_timer.start(auto_save_interval_seconds)
	signal_initialize_finish()

func _register_commands() -> void:
	Console.register_command(Command.create("save")
									.calling_method(save_game)
									.documentation()
									.with_description("Save the game")
									.with_long_description("This command will save the game")
									.finalize()
							)

func _unregister_commands() -> void:
	Console.remove_command("save")

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("quicksave"):
		save_game()

func save_game() -> void:
	saving_started.emit()
	var world_data: WorldData = SaveGameService.get_save()
	var component_state: Dictionary[StringName, Dictionary] = {}
	for node: Node in get_tree().get_nodes_in_group("component"):
		if node is SaveableComponent:
			if not node.is_saved_by_entity_walker():
				continue
			var identifier: StringName = node.get_unique_identifier()
			
			if component_state.has(identifier):
				push_error("Tried to save already existing data with identifier: %s" % identifier)
				continue
			var data: Dictionary[StringName, Variant] = node.get_save_state()
			if data.is_empty():
				continue
			component_state.set(identifier, data)
	world_data.component_states = component_state

	for node: Node in get_tree().get_nodes_in_group("system"):
		if node is System:
			node.collect_save(world_data)

	SaveGameService.persist_world(world_data)
	game_saved.emit()
