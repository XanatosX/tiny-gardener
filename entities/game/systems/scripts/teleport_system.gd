class_name TeleportSystem extends System

@export var transition_ui: TeleportTransitionUi

var _teleport_targets: Dictionary[TeleportDoor.Target, TeleportDoor] = {}
var _teleport_locations: Dictionary[String, TeleportLocationTarget] = {}

var _player: PlayerController:
	get():
		if _player == null:
			_player = $"/root/MainGame/%Player"
		return _player

func _ready() -> void:
	super()
	call_deferred("_lazy_register_command")

func _lazy_register_command() -> void:
	var argument_builder: ArgumentBuilderOptional = CommandArgument.create("target")  \
																	.of_type(CommandArgument.Type.STRING)  \
																	.with_description("Teleport to the given door")

	if _teleport_locations.is_empty():
		await get_tree().physics_frame
	for location_target: TeleportLocationTarget in _teleport_locations.values():
		argument_builder.with_predefined_value(location_target.key)

	Console.register_command(Command.create("teleport") \
									.calling_method(teleport_player_to) \
									.with_argument(argument_builder.finalize()) \
									.documentation() \
									.with_description("Teleport the player to a given location") \
									.with_long_description("Will teleport the player to a given key location") \
									.finalize())

func _new_component(node: Node) -> void:
	if node is TeleportLocationComponent:
		if not node.is_node_ready():
			await node.ready
		if not node.is_location_set():
			await node.location_updated
		register_location(node.get_teleport_location_target())

func register_location(location: TeleportLocationTarget) -> bool:
	if location == null:
		push_error("An empty location was handed over, this seems to be incorrect!")
		return false
	if location.key.is_empty():
		push_error("No location key provided")
		return false
	if _teleport_locations.has(location.key):
		push_warning("Trying to register already existing location %s" % location.key)
		return false
	_teleport_locations.set(location.key, location)
	return true

func is_target_available(key: String) -> bool:
	return _teleport_locations.has(key)

func teleport_player_to(key: String) -> void:
	teleport_to(key, _player)

func teleport_to(key: String, object: Node3D) -> void:
	if not is_target_available(key):
		return

	if object == null:
		return
	if transition_ui == null:
		_set_object_position(object, _teleport_locations.get(key))
		return
	transition_ui.transit()
	await transition_ui.fully_black
	_set_object_position(object, _teleport_locations.get(key))

func register_door(door: TeleportDoor) -> bool:
	if _teleport_targets.has(door.location) or door.location == TeleportDoor.Target.NONE or door.target == TeleportDoor.Target.NONE:
		return false
	_teleport_targets.set(door.location, door)
	return true

func has_teleport_target(target: TeleportDoor.Target) -> bool:
	return _teleport_targets.keys().has(target)

func teleport_to_target(from: TeleportDoor, object: Node3D) -> void:
	pass

func _set_object_position(object: Node3D, target: TeleportLocationTarget) -> void:
	object.global_position = target.position
	object.rotation = target.rotation