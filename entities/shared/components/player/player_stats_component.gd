class_name PlayerStatsComponent extends Component

@export var base_movement_speed: float = 0.83

func initialize(upgrade_system: UpgradeSystem) -> void:
	if upgrade_system.upgrades_changed.is_connected(_upgrades_changed):
		return
	upgrade_system.upgrades_changed.connect(_upgrades_changed)

func _upgrades_changed(upgrades: Dictionary[UpgradeItem, int]) -> void:
	pass

func get_movement_speed() -> float:
	return base_movement_speed