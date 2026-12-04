class_name SunLightComponent extends Component

@export var rotation_offset: float = 0.0
var rotation_degree: float = 0.0
var rotation_rad: float:
	get():
		return deg_to_rad(rotation_degree)
var light_color: Color
var light_energy: float = 1.0

var target_rotation_degree: float = 0.0
var target_rotation_rad: float:
	get():
		return deg_to_rad(target_rotation_degree)
var target_light_color: Color
var target_light_energy: float = 1.0