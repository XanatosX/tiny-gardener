class_name RandomBoxedMovementComponent extends Component

signal new_position(position: Vector3)

@export var home_anchor: Node3D
@export var speed: float = 0.5
@export var radius: float = 3
@export var anchor_on_ready: bool = false

var _anchor_position: Vector3
var _has_anchor: bool = false

var noise_x: FastNoiseLite = FastNoiseLite.new()
var noise_y: FastNoiseLite = FastNoiseLite.new()
var noise_z: FastNoiseLite = FastNoiseLite.new()
var time: float = 0
var home_position: Vector3:
	get():
		return home_anchor.global_position

func _init() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED

func _ready() -> void:
	assert(home_anchor != null, "Missing home anchor")
	noise_x.seed = randi()
	noise_y.seed = randi()
	noise_z.seed = randi()
	process_mode = Node.PROCESS_MODE_INHERIT
	if anchor_on_ready:
		anchor_now()

func anchor_now() -> void:
	_anchor_position = home_position
	_has_anchor = true

func _process(delta: float) -> void:
	if not _has_anchor:
		return
	time += delta * speed	
	var position: Vector3 = _anchor_position + Vector3(
		noise_x.get_noise_1d(time),
		noise_y.get_noise_1d(time),
		noise_z.get_noise_1d(time)
	) * radius

	new_position.emit(position)
	