class_name SpawnComponent extends Component

@export var trigger: DataDriveTriggerComponent
@export var spawn_position: Node3D
## let this empty to use the spawn position as root
@export var spawn_root_node: Node
@export var spawn_template: PackedScene
@export var ensure_single_spawn: bool = true

@export_range(1, 1000) var spawn_amount: int = 1
@export_range(1, 100) var spawn_bulk_size: int = 10

## If this is set to true, a percentage value of the possible positions will be used
## This will overwrite the spawn amount
@export var anchor_based_spawn: bool = false
@export var anchor: Anchor
@export_range(0.0, 1.0, 0.0005) var min_percentage_to_use: float = 0.4
@export_range(0.0, 1.0, 0.0005) var max_percentage_to_use: float = 0.8
var _last_spawned: Node = null

func _ready() -> void:
	assert(trigger != null, "Missing trigger")
	assert(spawn_position != null, "Missing spawn position")
	assert(spawn_template != null, "Missing spawn template")
	if anchor_based_spawn:
		assert(anchor != null, "Missing anchor")
		assert(min_percentage_to_use < max_percentage_to_use, "Min must be smaller than max percentage")
	trigger.triggered.connect(spawn_entity)
	if spawn_root_node == null:
		spawn_root_node = spawn_position

func spawn_entity() -> void:
	if _last_spawned != null and not _last_spawned.is_queued_for_deletion():
		_last_spawned.queue_free()
		_last_spawned = null
	var amount: int = spawn_amount
	if anchor_based_spawn:
		var possible_amount: int = 0
		for child: Node in get_tree().get_nodes_in_group("anchor"):
			if child is MovementSpawnAnchorComponent and child.is_target and child.can_take_new_entity():
				possible_amount += 1
		amount = int(mini(possible_amount, spawn_amount) * randf_range(min_percentage_to_use, max_percentage_to_use))

	var amount_left: int = amount
	while amount_left > 0:
		for x: int in spawn_bulk_size:
					if amount_left <= 0:
						break

					_spawn_single()
					amount_left -= 1
		
		await get_tree().physics_frame

func _spawn_single() -> void:
		var template: Node3D = spawn_template.instantiate()
		if template == null:
			push_warning("Could not spawn required entity!")
			return
		spawn_root_node.add_child(template)
		template.global_position = spawn_position.global_position
		template.rotation = spawn_position.global_rotation
		if ensure_single_spawn:
			_last_spawned = template