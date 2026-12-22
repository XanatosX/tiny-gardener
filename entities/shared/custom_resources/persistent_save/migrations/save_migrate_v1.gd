class_name SaveMigrationV1 extends SaveMigration

func migrate(save: Resource) -> PersistentSaveGame:
	var migration_base: SaveGame = save as SaveGame
	if migration_base == null:
		return null
	
	var return_data: PersistentSaveGame = PersistentSaveGame.new()

	var meta_data: SaveMetaData = return_data.meta_data
	meta_data.creation_unix_time = migration_base.creation_unix_time
	meta_data.last_save_date_unix_time = migration_base.last_save_date_unix_time

	var world: WorldData = return_data.world
	world.day_time_tick = migration_base.day_time_tick
	world.current_day = migration_base.current_day
	world.money = migration_base.game_data.money


	world.component_states = migration_base.game_data.component_states
	for item: Item in migration_base.game_data.known_items:
		world.known_items.append(item.get_identifier())

	for item: Item in migration_base.game_data.items.keys():
		var data: Dictionary[Item.QUALITY, int] = {}
		if world.items.has(item.get_identifier()):
			data = world.items[item.get_identifier()]

		var amount: int = migration_base.game_data.items[item]
		data.set(item.quality, amount)

		world.items.set(item.get_identifier(), data)

	for situation: Situation in migration_base.sequences.get_all_seen_situations():
		world.seen_situations.append(situation.get_identifier())
	world.player_position = migration_base.player_position

	return return_data