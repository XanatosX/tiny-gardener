class_name AnchoredComponent extends Component

signal no_anchor_found()
signal anchor_done()
signal change_parent(node: Node, keep_transform: bool)

@export var spawn_anchor_component: MovementSpawnAnchorComponent

func _ready() -> void:
	assert(spawn_anchor_component != null, "Missing spawn anchor")
	spawn_anchor_component.anchor_root.visible = false
	var valid_targets: Array[MovementSpawnAnchorComponent]
	for child: Node in get_tree().get_nodes_in_group(spawn_anchor_component.ANCHOR_GROUP):
		if child is MovementSpawnAnchorComponent and child.can_take_new_entity():
			if child.is_target:
				valid_targets.append(child)							
	if valid_targets.is_empty():
		push_error("No anchor was found!")
		no_anchor_found.emit()
		return
	var target: MovementSpawnAnchorComponent = valid_targets.pick_random()
	target.completed.connect(_anchor_complete)
	change_parent.emit(target.anchor_root, false)
	await get_tree().physics_frame
	spawn_anchor_component.anchor_root.transform = Transform3D.IDENTITY
	target.controlled_entity = spawn_anchor_component.anchor_root
	spawn_anchor_component.anchor_root.visible = true
	
func _anchor_complete() -> void:
	anchor_done.emit()
