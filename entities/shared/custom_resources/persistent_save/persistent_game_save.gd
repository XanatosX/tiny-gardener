class_name PersistentSaveGame extends Resource

@export var meta_data: SaveMetaData
@export var world: WorldData

func _init() -> void:
	meta_data = SaveMetaData.new()
	world = WorldData.new()
