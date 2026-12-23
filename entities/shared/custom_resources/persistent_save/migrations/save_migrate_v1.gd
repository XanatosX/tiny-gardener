class_name SaveMigrationV1 extends SaveMigration

const _LEGACY_PLANT_PATHS: Dictionary[String, StringName] = {
    "res://entities/game/plant_pot/resources/dead_plant.tres": &"dead_plant",
}

func migrate(save: Resource) -> PersistentSaveGame:
	var migration_base: SaveGame = save as SaveGame
	if migration_base == null:
		return null
	
	var return_data: PersistentSaveGame = PersistentSaveGame.new()

	_emit_log(LogSeverity.INFO, "Start V1 to V2 migration")
	_emit_log(LogSeverity.INFO, "old save data %d known items, %d items, %d situations" % [migration_base.game_data.known_items.size(), migration_base.game_data.items.size(), migration_base.sequences.get_all_seen_situations().size()])
	_emit_log(LogSeverity.INFO, "Begin meta data")
	var meta_data: SaveMetaData = return_data.meta_data
	meta_data.creation_unix_time = migration_base.creation_unix_time
	meta_data.last_save_date_unix_time = migration_base.last_save_date_unix_time
	_emit_log(LogSeverity.INFO, "Meta data done")

	_emit_log(LogSeverity.INFO, "Begin world data")
	var world: WorldData = return_data.world
	world.day_time_tick = migration_base.day_time_tick
	world.current_day = migration_base.current_day
	world.money = migration_base.game_data.money

	world.component_states = migration_base.game_data.component_states
	for key: StringName in world.component_states.keys():
		var entry: Dictionary = world.component_states[key]
		if entry.is_empty() or not entry.has("plant_component"):
			_emit_log(LogSeverity.INFO, "No plant data for %s, skipping" % key)
			continue
		var plant_data: Dictionary = entry["plant_component"]
		if plant_data.is_empty() or not plant_data.has("_plant_path"):
			continue
		var path: String = plant_data["_plant_path"]

		if _LEGACY_PLANT_PATHS.has(path):
			plant_data.erase("_plant_path")
			plant_data.set(&"_plant_identifier", _LEGACY_PLANT_PATHS[path])
			_emit_log(LogSeverity.INFO, "Remapped legacy plant path %s to id %s " % [path, _LEGACY_PLANT_PATHS[path]])
			continue

		var item: Resource = load(path)
		if item == null:
			_emit_log(LogSeverity.ERROR, "Could not load plant data for %s" % path)
			continue
		if item is PlantData:
			plant_data.erase("_plant_path")
			plant_data.set(&"_plant_identifier", item.get_identifier())
			_emit_log(LogSeverity.INFO, "Replaced plant path %s with id %s" % [path, item.get_identifier()])
	for item: Item in migration_base.game_data.known_items:
		_emit_log(LogSeverity.INFO, "Transfer known item \"%s\"" % [item.get_identifier()])
		world.known_items.append(item.get_identifier())

	var migrated_items: int = 0
	for item: Item in migration_base.game_data.items.keys():
		var data: Dictionary[Item.QUALITY, int] = {}
		if world.items.has(item.get_identifier()):
			data = world.items[item.get_identifier()]

		var amount: int = migration_base.game_data.items[item]
		_emit_log(LogSeverity.INFO, "Add item \"%s\" and quality %s %d time/s to inventory" % [item.get_identifier(), str(item.QUALITY.keys()[item.quality]), amount ])
		data.set(item.quality, amount)
		migrated_items += 1

		world.items.set(item.get_identifier(), data)

	for situation: Situation in migration_base.sequences.get_all_seen_situations():
		_emit_log(LogSeverity.INFO, "Add situation \"%s\" to seen situations " % [situation.get_identifier()])
		world.seen_situations.append(situation.get_identifier())
	world.player_position = migration_base.player_position
	
	_emit_log(LogSeverity.INFO, "World data done")
	_emit_log(LogSeverity.INFO, "Total migration statistic: %d known items, %d inventory items, %d situations" % [world.known_items.size(), migrated_items, world.seen_situations.size()])
	_emit_log(LogSeverity.INFO, "V1 to V2 migration done")

	return return_data