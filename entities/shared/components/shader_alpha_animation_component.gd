class_name ShaderAlphaAnimationComponent extends Component

@export var controlled_shader_host: Sprite3D

@export_range(0, 1, 0.0005) var alpha_value: float = 1.0

func _ready() -> void:
	assert(controlled_shader_host != null, "Missing controlled shader host")
	assert(controlled_shader_host.material_override != null, "Material is null")
	assert(controlled_shader_host.material_override is ShaderMaterial, "Material is not a shader")


func _process(_delta: float) -> void:
	var shader_material: ShaderMaterial = controlled_shader_host.material_override as ShaderMaterial
	shader_material.set_shader_parameter("alpha", alpha_value)