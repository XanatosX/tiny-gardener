class_name LocalLightComponent extends Component

@export var is_inside: bool = false
@export var light_energy: float = 0.0
@export var light_color: Color = Color.WHITE

var _affecting_components: Array[LocalLightComponent]

func get_light_energy() -> float:
	if _affecting_components.size() == 0:
		return 0
	var _level: float = 0.0
	for component: LocalLightComponent in _affecting_components:
		_level += component.light_energy
	return _level / _affecting_components.size()

func get_light_color() -> Color:
	if _affecting_components.is_empty():
		return Color.WHITE

	var weighted_color: Color= Color.BLACK
	var total_energy: float = 0.0

	for component: LocalLightComponent in _affecting_components:
		weighted_color += component.light_color * component.light_energy
		total_energy += component.light_energy

	if total_energy <= 0.0:
		return Color.WHITE

	return weighted_color / total_energy

func inside() -> bool:
	for component: LocalLightComponent in _affecting_components:
		if component.is_inside:
			return true
	return false


func add_affected(component: LocalLightComponent) -> void:
	if _affecting_components.has(component):
		return
	_affecting_components.append(component)

func erase_affected(component: LocalLightComponent) -> void:
	if _affecting_components.has(component):
		_affecting_components.erase(component)

func reset() -> void:
	light_color = Color.WHITE
	light_energy = 0