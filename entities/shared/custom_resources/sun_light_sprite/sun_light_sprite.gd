class_name SunLightSprite extends CameraFacingSprite

@export var adaption_speed: float = 5.0
@export var min_energy: float = 0.3
## lower numbers will keep more white in it
@export_range(0, 1, 0.0005) var color_mix: float = 0.7
@export var global_light_component: SunLightComponent
@export var local_light_component: LocalLightComponent

@export var ignore_sunlight: bool = false

func _ready() -> void:
	assert(global_light_component != null, "Missing sun light global_light_component")
	assert(local_light_component != null, "Missing local light component")

func _process(delta: float) -> void:
	super(delta)
	
	var global_light: Color = Color.WHITE
	var global_energy: float = min_energy
	if !ignore_sunlight:
		global_light = lerp(Color.WHITE, global_light_component.target_light_color, color_mix)
		global_energy = clampf(global_light_component.target_light_energy, min_energy, 1.0)

	var local_light: Color = lerp(Color.WHITE, local_light_component.get_light_color(), color_mix)
	var local_energy: float = clampf(local_light_component.get_light_energy(), 0.0, 1.0)

	var weighted_global_energy: float = global_energy
	var weighted_local_energy: float = local_energy
	if !local_light_component.inside() and global_energy > min_energy:
		weighted_global_energy *= 2
	if local_light_component.inside() and local_energy > min_energy:
		weighted_local_energy *= 2
	var total_energy: float = maxf(weighted_global_energy + weighted_local_energy, 0.0001)

	var local_weight : float= weighted_local_energy / total_energy

	var final_color: Color = global_light.lerp(local_light, local_weight)
	var final_energy: float = maxf(local_energy, global_energy)


	var target_color: Color = final_color
	target_color *= clampf(final_energy, min_energy, 1.0)
	target_color.a = 1.0

	var percentage: float = adaption_speed * delta
	modulate = lerp(modulate, target_color, percentage)
