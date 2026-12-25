class_name PlayerStatsComponent extends Component

@export var base_movement_speed: float = 0.83
@export var speed_upgrade_category: UpgradeCategory

var _speed_upgrades: Array[UpgradeEffect]

func initialize(upgrade_system: UpgradeSystem) -> void:
	if upgrade_system.upgrades_changed.is_connected(_upgrades_changed):
		return
	upgrade_system.upgrades_changed.connect(_upgrades_changed)

func _upgrades_changed(upgrades: Dictionary[UpgradeItem, int]) -> void:
	_speed_upgrades.clear()
	for upgrade: UpgradeItem in upgrades:
		var count: int = upgrades[upgrade]
		for behavior: UpgradeAction in upgrade.upgrade_behavior:
			if behavior.category == speed_upgrade_category:
				for i: int in count:
					_speed_upgrades.append(behavior.effect)

func get_movement_speed() -> float:
	var base_speed: float = base_movement_speed
	for upgrade: UpgradeEffect in _speed_upgrades:
		if upgrade is StatsEffect:
			base_speed = upgrade.apply(base_speed)
	return base_speed