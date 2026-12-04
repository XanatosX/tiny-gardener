class_name SunLightWindowPresenter extends SpotLight3D

@export_group("Animation & Control")
@export var component: SunLightComponent
@export_range(1.0, 25, 0.005) var interpolation_speed: float = 5.0
@export_group("Behavior")
@export var configuration: WindowLightConfiguration

func _init() -> void:
	light_energy = 0
	

func _ready() -> void:
	assert(component != null, "Missing sun light component")
	assert(configuration != null, "Missing window configuration")
	if not configuration.rotation_axis.is_equal_approx(Vector3.ZERO):
		rotation = Vector3.ZERO
	if configuration.overwrite_light_cull:
		light_cull_mask = configuration.light_cull

func _process(delta: float) -> void:
	var percentage: float = interpolation_speed * delta
	light_color = light_color.lerp(component.target_light_color, percentage)
	var target_energy: float = component.target_light_energy * configuration.energy_modifier
	light_energy = lerp(light_energy, target_energy, percentage)

	var target_rotation: float = component.target_rotation_rad
	if configuration.inverted_side:
		target_rotation += PI
	rotation.x = lerp_angle(
		rotation.x,
		target_rotation,
		percentage
	)
