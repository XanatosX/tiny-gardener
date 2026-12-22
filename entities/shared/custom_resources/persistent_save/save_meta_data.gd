class_name SaveMetaData extends Resource

const VERSION: int = 2

@export var creation_unix_time: float
@export var last_save_date_unix_time: float
@export var save_game_version: int = 0

func _init() -> void:
	creation_unix_time = Time.get_unix_time_from_system()
	save_game_version = VERSION