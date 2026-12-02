class_name GrowthSystem extends TickDependentSystem

var _tracked_components: Dictionary [int, PotComponent] = {}

func _on_tick() -> void:
	for pot: PotComponent in _tracked_components.values():
		pot.growth_plant()

func _new_component(node: Node) -> void:
	if node is PotComponent:
		if _tracked_components.has(node.get_id()):
			return
		register(node)

func register(pot: PotComponent) -> void:
	if _tracked_components.has(pot.get_id()):
		push_warning("Tried to reregister pot")
		return
	if pot.get_id() == -1:
		await pot.id_set
	_tracked_components.set(pot.get_id(), pot)

func unregister(pot: PotComponent) -> void:
	_tracked_components.erase(pot.get_id())