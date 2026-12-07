@tool
class_name LightComponent extends Component

signal energy_changed(energy: float)
signal fog_energy_changed(fog_energy: float)
signal color_changed(color: Color)
signal spot_range_changed(range: float)

@export var controlled_light: Light3D

@export_group("Light settings")
@export_range(0, 20, 0.005) var base_energy: float = 1.0:
	set(value):
		base_energy = value
		_update_light()

@export var light_color: Color = Color.WHEAT:
	set(value):
		light_color = value
		_update_light()

@export_range(0, 20, 0.05) var fog_energy: float = 1:
	set(value):
		fog_energy = value
		_update_light()

@export_group("Spot lights")
## Only relevant for spot lights
@export_range(0, 10, 0.05, "suffix:m") var spot_range: float = 3:
	set(value):
		spot_range = value
		_update_light()

var _energy_multiplier: float = 1.0

func _ready() -> void:
	_update_light()

func set_energy_multiplier(multiplier: float = 1.0) -> void:
	_energy_multiplier = multiplier
	_update_light()

func get_energy_multiplier() -> float:
	return _energy_multiplier

func _update_light() -> void:
	if controlled_light == null:
		return
	var _energy: float = base_energy * _energy_multiplier
	controlled_light.light_energy = _energy
	energy_changed.emit(_energy)
	controlled_light.light_volumetric_fog_energy = fog_energy
	fog_energy_changed.emit(fog_energy)
	controlled_light.light_color = light_color
	color_changed.emit(light_color)

	if controlled_light is SpotLight3D:
		controlled_light.spot_range = spot_range
		spot_range_changed.emit(spot_range)
	if controlled_light is AreaLight3D:
		controlled_light.area_range = spot_range
		spot_range_changed.emit(spot_range)
