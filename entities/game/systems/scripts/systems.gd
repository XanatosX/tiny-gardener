class_name Systems extends Node

signal system_registered(name: String, system: System)

var _systems: Dictionary[String, System]


func _enter_tree() -> void:
	get_tree().node_added.connect(_node_added)

func _ready() -> void:
	for node: Node in get_tree().get_nodes_in_group("system"):
		_node_added(node)

func _node_added(node: Node) -> void:
	if node.is_in_group("system") and node is System:
		register_system(node.name, node)

func _unregister_system(node: Node) -> void:
	if _systems.has(node.name):
		_systems.erase(node.name)
	if node.tree_exited.is_connected(_unregister_system):
		node.tree_exited.disconnect(_unregister_system)

func register_system(system_name: String, system: System) -> bool:
	if _systems.has(system_name):
		return false
	if system == null:
		return false
	print_debug("%s registered" % system_name)
	
	system.tree_exiting.connect(_unregister_system.bind(system))
	_systems.set(system_name, system)
	system_registered.emit(system_name, get_system(system_name))
	return true

func get_system(system_name: String) -> System:
	return _systems.get(system_name)

func get_system_names() -> Array[String]:
	return _systems.keys()