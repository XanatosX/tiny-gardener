class_name SunLightPresenter extends DirectionalLight3D

@export var component: SunLightComponent
@export_range(1.0, 25, 0.005) var interpolation_speed: float = 5.0

func _init() -> void:
	rotation = Vector3.ZERO
	light_energy = 0

func _ready() -> void:
	assert(component != null, "Missing component for sun light")

func _process(delta: float) -> void:
	var percentage: float = interpolation_speed * delta
	light_color = light_color.lerp(component.target_light_color, percentage)
	light_energy = lerp(light_energy, component.target_light_energy, percentage)
	rotation.x = lerp_angle(rotation.x, component.target_rotation_rad, percentage)

	component.light_color = light_color
	component.light_energy = light_energy