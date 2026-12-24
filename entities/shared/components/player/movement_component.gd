class_name MovementComponent extends Component

@export var player: CharacterBody3D
@export var pivot: Node3D
@export var player_stats: PlayerStatsComponent
@export var gravity_acceleration: float = 0.83

var _input_locked: bool = false

func _ready() -> void:
	assert(player != null, "Missing player reference")
	assert(pivot != null, "Missing camera pivot")
	assert(player_stats != null, "Missing player stats reference")

func set_input_lock(locked: bool) -> void:
	_input_locked = locked
	if _input_locked:
		player.velocity = Vector3.ZERO

func tick() -> void:
	if _input_locked:
		return
	var z_axis: float = Input.get_axis("forward", "backward")
	var x_axis: float = Input.get_axis("left", "right")
	var direction: Vector3 = Vector3(x_axis, 0, z_axis).normalized()

	execute(pivot.global_transform.basis * direction)
	
func execute(direction: Vector3) -> void:
	var velocity: Vector3 = direction * player_stats.get_movement_speed()
	velocity.y = 0

	if not player.is_on_floor():
		velocity.y = -gravity_acceleration
		velocity.z = 0
		velocity.x = 0

	player.velocity = velocity
	player.move_and_slide()