class_name UpgradeItem extends Item

@export var requirements: Array[UpgradeRequirements] = []
@export_group("Shop Information")
## Defines how much more money each level will cost, this is  calculated by taking the base cost 
## times the modifier, this is then multiplied with the base amount
@export var price_modifier_per_level: float = 0
@export var has_max_amount: bool = false
@export var maximal_buyable_amount: int = 1

@export_group("Update Actions")
@export var upgrade_behavior: Array[UpgradeAction]

var _initialized: bool = false
var _systems: Systems
var _price_modifier: float = 0
var _game_data_system: GameDataSystem:
	get():
		if _game_data_system == null and not _systems == null:
			_game_data_system = _systems.get_system_by_type(GameDataSystem)
		return _game_data_system

func _init() -> void:
	can_buy = false
	can_sell = false
	quality = Item.QUALITY.NONE
	show_quality_in_name = false

func init(systems: Systems) -> void:
	if _initialized:
		return
	_initialized = true
	assert(systems != null, "Missing systems init")
	_systems = systems

func set_price_modifier(modifier: float) -> void:
	_price_modifier = modifier

func calculate_price_modifier(amount: int) -> float:
	return amount * price_modifier_per_level

func get_price() -> float:
	return super() + super() * _price_modifier
