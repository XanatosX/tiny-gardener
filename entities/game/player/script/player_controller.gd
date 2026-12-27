class_name PlayerController extends CharacterBody3D

signal target_reached()
signal movement_state_changed(new_state: bool)

@export var movement_component: MovementComponent
@export var auto_walk_component: AutoWalkComponent
@export var player_stats_component: PlayerStatsComponent


var moving: bool = false

var _pivot: Node3D
var _systems: Systems:
	get():
		if _systems == null:
			_systems = $"%Systems"
			assert(_systems != null, "No system found")
		return _systems

var _can_move: bool = true

func _ready() -> void:
	assert(movement_component != null, "Missing movement component")
	assert(auto_walk_component != null, "Missing auto walk component component")
	auto_walk_component.target_reached.connect(func() -> void: target_reached.emit())
	_pivot = $"%CameraPivot"
	if _pivot == null:
		_pivot = self
	await _systems.wait_for_system_register_by_type(UpgradeSystem)
	var upgrade_system: UpgradeSystem = _systems.get_system_by_type(UpgradeSystem)
	assert(upgrade_system != null, "Missing upgrade system")

	player_stats_component.initialize(upgrade_system)
	

func _physics_process(delta: float) -> void:
	if auto_walk_component.has_target() and can_move_automatically():
		auto_walk_component.tick(delta)
		return
	movement_component.tick()

func toggle_movement(allowed_to_move: bool) -> void:
	_can_move = allowed_to_move
	movement_component.set_input_lock(not allowed_to_move)
	movement_state_changed.emit(allowed_to_move)	

func disable_movement() -> void:
	toggle_movement(false)

func enable_movement() -> void:
	toggle_movement(true)

func can_move_automatically() -> bool:
	return not _can_move

func move_to_node(node: Node3D) -> void:
	move_to_global_position(node.global_position)

func move_to_global_position(target_position: Vector3) -> void:
	if not can_move_automatically():
		return
	auto_walk_component.set_target(target_position)