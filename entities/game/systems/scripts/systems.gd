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
		register_system(_get_system_name(node), node)

func _unregister_system(node: Node) -> void:
	var system_name: String = _get_system_name(node)
	if _systems.has(system_name):
		_systems.erase(system_name)
	if node.tree_exited.is_connected(_unregister_system):
		node.tree_exited.disconnect(_unregister_system)

func _get_system_name(system: System) -> String:
	var register_name: String = system.name
	var script: Script = system.get_script()
	if script != null:
		register_name = script.get_global_name()
	return register_name

func register_system(system_name: String, system: System) -> bool:
	if _systems.has(system_name):
		return false
	if system == null:
		return false
	system.initialize(self)
	inject_into_system(system)
	print_debug("%s registered" % system_name)
	
	system.tree_exiting.connect(_unregister_system.bind(system))
	_systems.set(system_name, system)
	system_registered.emit(system_name, get_system(system_name))
	return true

func inject_into_system(system: System) -> void:
	if system == null:
		return
	print_debug("Start inject for %s" % system.name)
	for property: Dictionary in system.get_property_list():
		if not property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
			continue
		var field_name: String = property.name as String
		if field_name == null or not field_name.begins_with("_inject_"):
			continue
		var class_name_to_find: String = property.class_name
		if not _systems.has(property.class_name):
			LogService.debug(self, "Wait for %s to register and ready up" % class_name_to_find)
			await wait_for_system_ready_up(class_name_to_find)
			LogService.debug(self, "continue inject")
		
		system.set(property.name, get_system(class_name_to_find))
		LogService.debug(self, "Injected %s into %s field on %s" % [class_name_to_find, property.name, system.name])
	
	system.injection_completed()

func wait_for_system_register_by_type(type: Script) -> void:
	await await_system_register(type.get_script().get_global_name())

func wait_for_system_register(system_name: String) -> void:
	await await_system_register(system_name)

func await_system_register(system_name: String) -> void:
	while not _systems.has(system_name):
		var registered_name: Array = await system_registered
		if registered_name[0] == system_name:
			return

func wait_for_system_ready_up_by_type(type: Script) -> void:
	await wait_for_system_register_by_type(type)
	var system: System = get_system_by_type(type)
	await await_system_ready_up(system)

func wait_for_system_ready_up(system_name: String) -> void:
	if not _systems.has(system_name):
		await wait_for_system_register(system_name)
	var system: System = get_system(system_name)
	await await_system_ready_up(system)
	
func await_system_ready_up(system: System) -> void:
	if system == null:
		return
	if not system.system_ready():
		await system.system_initialized

func get_system(system_name: String) -> System:
	return _systems.get(system_name)

func get_system_by_type(type: Script) -> System:
	if type == null:
		return null
	if _systems.has(type.get_global_name()):
		return _systems[type.get_global_name()]
	for system: System in _systems.values():
		if system.get_script() == type:
			return system
	return null

func get_system_names() -> Array[String]:
	return _systems.keys()

func get_all_systems() -> Array[System]:
	return _systems.values()