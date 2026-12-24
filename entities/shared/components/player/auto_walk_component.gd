class_name AutoWalkComponent extends Component

const STUCK_TIMEOUT: float = 2.0
const STUCK_PROGRESS_RATIO: float = 0.2

signal target_reached()

@export var player: CharacterBody3D
@export var movement_component: MovementComponent
@export var player_stats: PlayerStatsComponent

var _target_set: bool = false
var _target: Vector3 = Vector3.ZERO
var _last_distance: float = 0
var _stuck_seconds: float = 0

func _ready() -> void:
	assert(player != null, "Missing player reference")
	assert(movement_component != null, "Missing movement component")
	assert(player_stats != null, "Missing player stats component")


func set_target(target_position: Vector3) -> void:
	_target = target_position
	_target_set = true
	var to_target: Vector3 = _target - player.global_position
	to_target.y = 0
	_last_distance = to_target.length()
	_stuck_seconds = 0

func has_target() -> bool:
	return _target_set

func tick(delta: float) -> void:
	if not _target_set:
		return
	var to_target: Vector3 = _target - player.global_position
	to_target.y = 0
	var distance: float = to_target.length()
	var speed: float = player_stats.get_movement_speed()

	if distance <= speed * delta:
		player.global_position = Vector3(_target.x, player.global_position.y, _target.z)
		_clear_target()
		target_reached.emit()
		return
	
	movement_component.execute(to_target.normalized())
	_detect_stuck(speed, delta, distance)

func _clear_target() -> void:
	_target_set = false
	_target = Vector3.ZERO

func _detect_stuck(speed: float, delta: float, distance: float) -> void:
	var moved: float = _last_distance - distance
	_last_distance = distance
	if moved < speed * delta * STUCK_PROGRESS_RATIO:
		_stuck_seconds += delta
		if _stuck_seconds > STUCK_TIMEOUT:
			LogService.warning(self, "Player could not auto walk to set target")
			target_reached.emit()
			_clear_target()
		return
	
	_stuck_seconds = 0