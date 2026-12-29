class_name EntryPoint extends Node

@export_file("*.tscn", "*.scn") var game_scene_path: String = ""

func _ready() -> void:
	assert(game_scene_path != "", "Missing Game scene")
	if not SaveGameService.load_into_store():
		SaveGameService.create_new_save()
	if SaveGameService.has_save():
		TransitionManager.change_scene_async(game_scene_path, TransitionManager.TransitionType.COVERED, 1.5)
		return
	push_error("No save was loaded or created!")