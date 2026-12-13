class_name SpawnComponent extends Component

@export var trigger: DataDriveTriggerComponent
@export var spawn_position: Node3D
## let this empty to use the spawn position as root
@export var spawn_root_node: Node
@export var spawn_template: PackedScene
@export var ensure_single_spawn: bool = true

var _last_spawned: Node = null

func _ready() -> void:
	assert(trigger != null, "Missing trigger")
	assert(spawn_position != null, "Missing spawn position")
	assert(spawn_template != null, "Missing spawn template")
	trigger.triggered.connect(spawn_entity)
	if spawn_root_node == null:
		spawn_root_node = spawn_position

func spawn_entity() -> void:
	if _last_spawned != null and not _last_spawned.is_queued_for_deletion():
		_last_spawned.queue_free()
		_last_spawned = null

	var template: Node3D = spawn_template.instantiate()
	if template == null:
		push_warning("Could not spawn required entity!")
		return
	spawn_root_node.add_child(template)
	template.global_position = spawn_position.global_position
	template.rotation = spawn_position.global_rotation
	if ensure_single_spawn:
		_last_spawned = template