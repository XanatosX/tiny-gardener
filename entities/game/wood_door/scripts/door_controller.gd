class_name DoorController extends Node3D

signal enable_mesh_visuals(state: bool)

@export var disable_inside_animation_names: Array[StringName] = [
]
@export var enable_inside_animation_names: Array[StringName] = [
]
@export var animation_tree: AnimationTree

@export_enum("inside", "outside") var direction: int = 0
@export var state_component: StateToggleComponent

var enabled: bool:
	get():
		if state_component != null:
			return state_component.enabled
		return false
	set(value):
		set_enabled(value)

func set_enabled(value: bool) -> void:
	state_component.enabled = value

func _ready() -> void:
	assert(state_component != null, "Missing state component")
	assert(animation_tree != null, "missing animation tree")
	if not enable_inside_animation_names.is_empty():
		animation_tree.animation_finished.connect(_animation_finished)
	if not disable_inside_animation_names.is_empty():
		animation_tree.animation_started.connect(_animation_started)

func _animation_finished(anim_name: StringName) -> void:
	if enable_inside_animation_names.has(anim_name):
		enable_mesh_visuals.emit(true)

func _animation_started(anim_name: StringName) -> void:
	if disable_inside_animation_names.has(anim_name):
		enable_mesh_visuals.emit(false)