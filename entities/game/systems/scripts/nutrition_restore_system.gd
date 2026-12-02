class_name NutritionRestoreSystem extends TickDependentSystem

@export var auto_nutrition_category: UpgradeCategory
@export var nutrition_category: UpgradeCategory
@export var water_category: UpgradeCategory

@export var nutrition_restore_rate: float = 0.01
@export var auto_nutrition_restore_rate: float = 0.0
@export var water_evaporate_rate: float = 0.01

var _tracked_components: Dictionary [int, PotComponent] = {}

var _nutrition_effects: Array[UpgradeEffect] = []
var _auto_nutrition_effects: Array[UpgradeEffect] = []
var _water_effects: Array[UpgradeEffect] = []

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

func _on_tick() -> void:
	var real_nutrition: float =  _apply_effects(nutrition_restore_rate, _nutrition_effects) 
	var real_auto_nutrition: float = _apply_effects(auto_nutrition_restore_rate, _auto_nutrition_effects)
	var real_water_evaporate_rate: float = _apply_effects(water_evaporate_rate, _water_effects)

	for pot_component: PotComponent in _tracked_components.values():
		if not pot_component.is_active():
			continue
		pot_component.water_component.add_water(-real_water_evaporate_rate)
		pot_component.nutrition_component.add_nutrition(real_auto_nutrition)
		if pot_component.has_plant():
			continue
		pot_component.nutrition_component.add_nutrition(real_nutrition)

func _apply_effects(value: float, effects: Array[UpgradeEffect]) -> float:
	for effect: UpgradeEffect in effects:
		if effect is StatsEffect:
			value = effect.apply(value)
	return value

func upgrades_changed(upgrades: Dictionary[UpgradeItem, int]) -> void:
	_nutrition_effects.clear()
	_water_effects.clear()
	_auto_nutrition_effects.clear()
	for upgrade: UpgradeItem in upgrades:
		for behavior: UpgradeAction in upgrade.upgrade_behavior:

			if behavior.category == nutrition_category:
				for i: int in upgrades.get(upgrade):
					_nutrition_effects.append(behavior.effect)

			if behavior.category == auto_nutrition_category:
				for i: int in upgrades.get(upgrade):
					_auto_nutrition_effects.append(behavior.effect)

			if behavior.category == water_category:
				for i: int in upgrades.get(upgrade):
					_water_effects.append(behavior.effect)
				
