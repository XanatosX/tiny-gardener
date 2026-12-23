extends Node

const _template_game_data: GameData = preload("res://assets/resources/game_data/initial_save.tres")
const save_path: String = "user://save.res"
const save_path_debug: String = "user://save.tres"

var _current_save: PersistentSaveGame
var _game_settings: GameSettings

var _new_save: bool = false

func _ready() -> void:
	assert(_template_game_data != null, "Missing template game data")
	_game_settings = SettingsService.get_settings()
	_register_commands()

func _register_commands() -> void:
	Console.register_command(Command.create("delete_save")
									.calling_method(delete_save)
									.documentation()
									.with_description("Clear the save file")
									.finalize()
							)

func _exit_tree() -> void:	
	Console.remove_command("delete_save")

func _get_save_path() -> String:
	if OS.is_debug_build():
		return save_path_debug
	return save_path

func load_into_store() -> bool:
	if not FileAccess.file_exists(_get_save_path()):
		return false
	var data: Resource = load(_get_save_path())
	var was_migrated: bool = false
	if data is SaveGame:
		if not ensure_pre_migration(_get_save_path()):
			LogService.error(self, "Could not ensure pre migration, aborting")
			return false
		LogService.info(self, "Migrate save from V1 to V2")
		var migration: SaveMigration = SaveMigrationV1.new(_migration_log_hook)
		data = migration.migrate(data)
		LogService.enforce_flush()
		was_migrated = true

	if data is PersistentSaveGame:
		_current_save = data
	if was_migrated and has_save():
		LogService.info(self, "Save game after migration")
		persist_world(get_save())
		LogService.enforce_flush()

	return has_save()

func get_save() -> WorldData:
	return _current_save.world

func has_save() -> bool:
	return _current_save != null

func is_new_save() -> bool:
	return _new_save

func clear() -> void:
	if not has_save():
		return
	_current_save = null
	_new_save = false

func delete_save() -> void:
	if FileAccess.file_exists(_get_save_path()):
		DirAccess.remove_absolute(_get_save_path())
		clear()

func persist_world(world_data: WorldData) -> bool:
	var save_data: PersistentSaveGame = _current_save.duplicate_deep()
	save_data.meta_data.last_save_date_unix_time = Time.get_unix_time_from_system()
	save_data.world = world_data

	return ResourceSaver.save(save_data, _get_save_path()) == OK

func create_new_save() -> void:
	_current_save = PersistentSaveGame.new()
	_new_save = true

func ensure_pre_migration(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return true
	var now: Dictionary = Time.get_datetime_dict_from_system()
	var timestamp: String = "%04d%02d%02d_%02d%02d" % [now.year, now.month, now.day, now.hour, now.minute]

	var filename: String = path.get_file().get_basename()
	var extension: String = path.get_extension()
	var backup_name: String = "%s_%s_pre_migrate.%s" % [timestamp, filename, extension]
	

	var backup_path: String = path.get_base_dir().path_join(backup_name)

	if FileAccess.file_exists(backup_path):
		return true
	
	if DirAccess.copy_absolute(path, backup_path) != OK:
		LogService.error(self, "Failed to create pre-migration backup")
		return false
	LogService.info(self, "Save backup created at %s " % backup_path)
	return true

func _migration_log_hook(severity: int, message: String) -> void:
	severity = clampi(severity, 0, 3)
	var service_severity: LogService.Severity = LogService.Severity.values()[severity]
	if service_severity == LogService.Severity.DEBUG:
		LogService.debug(self, message)
	if service_severity == LogService.Severity.INFO:
		LogService.info(self, message)
	if service_severity == LogService.Severity.WARNING:
		LogService.warning(self, message)
	if service_severity == LogService.Severity.ERROR:
		LogService.error(self, message)