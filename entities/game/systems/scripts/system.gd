@abstract class_name System extends Node

var _systems: Systems

func _init() -> void:
	add_to_group("system")
	tree_exiting.connect(_unloading)

func _enter_tree() -> void:
	get_tree().node_added.connect(_node_entered_tree)

func _ready() -> void:
	var systems_node: Node = $"%Systems"
	assert(systems_node != null, "Missing systems node!")
	
	for node: Node in get_tree().get_nodes_in_group("component"):
		_node_entered_tree(node)

	
	if systems_node is Systems:
		_systems = systems_node

	assert(get_systems() != null, "Missing stored systems")

func get_systems() -> Systems:
	return _systems

func _unloading() -> void:
	pass

func _node_entered_tree(node: Node) -> void:
	if node.is_in_group("component"):
		_new_component(node)
		if not node.tree_exiting.is_connected(_component_leaving):
			node.tree_exiting.connect(_component_leaving.bind(node))

func _new_component(_node: Node) -> void:
	pass

func _component_leaving(node: Node) -> void:
	if node.tree_exiting.is_connected(_component_leaving):
			node.tree_exiting.disconnect(_component_leaving.bind(node))