class_name GrowthSystem extends TickDependentSystem

var _tracked_pots: Dictionary[int, Pot] = {}
var _tracked_components: Dictionary [int, PotComponent] = {}

func _on_tick() -> void:
	old_logic()
	for pot: PotComponent in _tracked_components.values():
		pot.growth_plant()

func old_logic() -> void:
	for pot: Pot in _tracked_pots.values():
		if not pot.has_plant() or not pot.is_active():
			continue
		var growth_points: float = pot.get_water_modifier() * pot.get_nutrition_modifier()
		pot.growth_plant(growth_points)

func _new_component(node: Node) -> void:
	if node is PotComponent:
		if _tracked_components.has(node.get_id()):
			return
		register(node)

func register_pot(index: int, pot: Pot) -> void:
	if _tracked_pots.has(index):
		return
	_tracked_pots.set(index, pot)

func replace_pot(index:int, pot: Pot) -> void:
	if _tracked_pots.has(index):
		_tracked_pots.set(index, pot)

func register(pot: PotComponent) -> void:
	if _tracked_components.has(pot.get_id()):
		push_warning("Tried to reregister pot")
		return
	_tracked_components.set(pot.get_id(), pot)

func replace(index: int, pot: PotComponent) -> void:
	if _tracked_components.has(pot.get_id()):
		_tracked_pots.set(index, pot)

func unregister(pot: PotComponent) -> void:
	_tracked_components.erase(pot.get_id())