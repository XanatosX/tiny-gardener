class_name PlayerSaveStateComponent extends SaveableComponent

@export var player: CharacterBody3D

func _ready() -> void:
	assert(player != null, "Missing player body")
	super()

func get_unique_identifier() -> StringName:
	return &"player"

func get_save_state() -> Dictionary[StringName, Variant]:
	return {&"position": player.global_position}

func apply_save_state(state: Dictionary) -> void:
	if state.has(&"position"):
		player.global_position = state[&"position"]

func _restore_self_state(world_data: WorldData) -> void:
	if world_data.component_states.has(get_unique_identifier()):
		super(world_data)
		return
	if world_data.player_position != Vector3.ZERO:
		player.global_position = world_data.player_position

func _get_saved_properties() -> Array[StringName]:
	return []