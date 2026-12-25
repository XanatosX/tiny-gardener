@abstract class_name System extends Node

signal system_initialized()

var _systems: Systems
var _system_is_ready: bool = false

var _marker_name: StringName = &""

func _init() -> void:
	add_to_group("system")
	tree_exiting.connect(_unloading)

func initialize(systems: Systems) -> void:
	_systems = systems
	if not is_node_ready():
		await ready

	assert(_systems != null, "Missing systems node!")
	
	for node: Node in get_tree().get_nodes_in_group("component"):
		_node_entered_tree(node)

	assert(get_systems() != null, "Missing stored systems")

func system_ready() -> bool:
	return _system_is_ready

func signal_initialize_finish() -> void:
	if _system_is_ready:
		return
	_system_is_ready = true
	system_initialized.emit()

func injection_completed() -> void:
	pass

func _enter_tree() -> void:
	get_tree().node_added.connect(_node_entered_tree)

func _ready() -> void:
	print("Backward compatibility")

func get_systems() -> Systems:
	return _systems

func _unloading() -> void:
	pass

func _node_entered_tree(node: Node) -> void:
	if not node.is_in_group("component"):
		return
	if _is_component_seen(node):
		return
	_new_component(node)
	_mark_component_as_seen(node)
	if not node.tree_exiting.is_connected(_component_leaving):
		node.tree_exiting.connect(_component_leaving.bind(node))

func _get_marker() -> StringName:
	if _marker_name == &"":
		_marker_name = &"_seen_by_system_%s" % get_script().get_global_name()
	return _marker_name

func _mark_component_as_seen(node: Node) -> void:
	node.set_meta(_get_marker(), true)

func _is_component_seen(node: Node) -> bool:
	return node.has_meta(_get_marker())

func _new_component(_node: Node) -> void:
	pass

func collect_save(_world_data: WorldData) -> void:
	pass

func _component_leaving(node: Node) -> void:
	if node.tree_exiting.is_connected(_component_leaving):
			node.tree_exiting.disconnect(_component_leaving.bind(node))
