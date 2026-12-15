class_name MovementSpawnAnchorComponent extends Component

signal entity_attached()
signal completed()

const ANCHOR_GROUP: String = "anchor"

@export var is_target: bool = false
@export var anchor_root: Node3D
@export var anchor_configuration: Anchor
@export var optional_active_state: StateToggleComponent

var controlled_entity: Node3D:
	set(value):
		if controlled_entity != null and not controlled_entity.is_queued_for_deletion():
			return
		controlled_entity = value
		entity_attached.emit()

func can_take_new_entity() -> bool:
	var optional_ready: bool = true
	if optional_active_state != null:
		optional_ready = optional_active_state.enabled
	var node_existing: bool = controlled_entity != null and not controlled_entity.is_queued_for_deletion()
	return optional_ready and not node_existing

func _ready() -> void:
	assert(anchor_root != null, "Anchor root is required!")
	if is_target:
		add_to_group(ANCHOR_GROUP)

func complete() -> void:
	completed.emit()
