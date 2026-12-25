class_name EntryPoint extends Node

@export var game_scene: PackedScene

func _ready() -> void:
	assert(game_scene != null, "Missing Game scene")
	if not SaveGameService.load_into_store():
		SaveGameService.create_new_save()
	if SaveGameService.has_save():
		get_tree().change_scene_to_packed.call_deferred(game_scene)
		return
	push_error("No save was loaded or created!")