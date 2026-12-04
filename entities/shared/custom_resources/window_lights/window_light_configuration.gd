class_name WindowLightConfiguration extends Resource

## Allow to boost or dim the sun light energy, this does help to make the light more realistic
@export var energy_modifier: float = 1.0
@export var inverted_side: bool = false
## Value between 1 and 0 are allowed
@export var rotation_axis: Vector3 = Vector3.ZERO
@export var overwrite_light_cull: bool = true
@export_flags_3d_render var light_cull: int = 524287