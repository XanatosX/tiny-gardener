class_name SpriteMoveCameraComponent extends Component

@export var sprite: Sprite3D
@export var watched_target: Node3D
@export var get_watched_target_root: bool = false
@export_range(0,0, 1.0) var dead_zone: float = 0.05

var _camera: Camera3D
var _last_position: Vector3

func _ready() -> void:
	assert(sprite != null, "Missing controlled sprite")
	assert(watched_target != null, "Watched target missing")
	if get_watched_target_root and watched_target.get_parent() != null:
		watched_target = watched_target.get_parent()
	_camera = get_viewport().get_camera_3d()
	assert(_camera != null, "Missing main camera")

func _process(_delta: float) -> void:
	var movement: Vector3 = watched_target.global_position - _last_position
	_last_position = watched_target.global_position

	if movement.length_squared() < 0.000001:
		return
	var view_movement: Vector3 = _camera.global_transform.basis.inverse() * movement
	if absf(view_movement.x) < dead_zone * movement.length():
		return
	sprite.flip_h = view_movement.x < 0.0