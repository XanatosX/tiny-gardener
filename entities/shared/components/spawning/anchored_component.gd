class_name AnchoredComponent extends Component

signal no_anchor_found()
signal anchor_done()
signal change_parent(node: Node, keep_transform: bool)
signal moved_and_anchored()

@export var spawn_anchor_component: MovementSpawnAnchorComponent
@export var spawn_attempts: int = 5

func _ready() -> void:
	assert(spawn_anchor_component != null, "Missing spawn anchor")
	spawn_anchor_component.anchor_root.visible = false
	var valid_targets: Array[MovementSpawnAnchorComponent]
	for child: Node in get_tree().get_nodes_in_group(spawn_anchor_component.ANCHOR_GROUP):
		if child is MovementSpawnAnchorComponent and child.can_take_new_entity():
			if child.is_target and child.anchor_configuration == spawn_anchor_component.anchor_configuration:
				if child.anchor_root.visible:
					valid_targets.append(child)							
	if valid_targets.is_empty():
		push_warning("No anchor was found!")
		no_anchor_found.emit()
		return
	for i: int in spawn_attempts:
		if valid_targets.is_empty():
			push_warning("No anchor was after %f attempts!" % spawn_attempts)
			no_anchor_found.emit()
			return

		var target: MovementSpawnAnchorComponent = valid_targets.pick_random()
		if not target.is_node_ready():
			await target.ready
		if not target.can_take_new_entity():
			valid_targets.erase(target)
			continue
		target.completed.connect(_anchor_complete)
		target.controlled_entity = spawn_anchor_component.anchor_root
		
		change_parent.emit(target.anchor_root, false)
		await get_tree().physics_frame
		spawn_anchor_component.anchor_root.transform = Transform3D.IDENTITY
		spawn_anchor_component.anchor_root.visible = true
		moved_and_anchored.emit()
		break
	
func _anchor_complete() -> void:
	anchor_done.emit()
