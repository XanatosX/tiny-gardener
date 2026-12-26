class_name SituationManager extends System

const SITUATION_ROOT: String = "res://assets/resources/situations/"

signal _game_load_ready()

var _main_game: Node3D:
	get():
		if _main_game == null:
			_main_game = $"/root/MainGame"
		return _main_game

var _game_sequences: Sequences:
	get():
		if _game_sequences == null:
			_game_sequences = Sequences.new()
		return _game_sequences

var _available_situations: Dictionary[StringName, Situation] = {}:
	get():
		if _available_situations.is_empty():
			_available_situations = _load_situations()
		return _available_situations

var _loaded: bool = false

func _ready() -> void:
	super()
	if not SaveGameService.has_save():
		push_error("Missing save to load")
		return
	var save: WorldData = SaveGameService.get_save()
	for situation: StringName in save.seen_situations:
		if not _available_situations.has(situation):
			LogService.warning(self, "Tried to load non existing situation \"%s\"" % situation)
			continue
		var loaded_situation: Situation = _available_situations[situation]
		if loaded_situation == null:
			push_warning("Tried to append non existing situation with id %s" % situation)
			continue
		_game_sequences.seen_situations.append(loaded_situation)
	_loaded = true
	signal_initialize_finish()

func _load_situations() -> Dictionary[StringName, Situation]:
	var situations: Dictionary[StringName, Situation] = {}
	for file: String in ResourceLoader.list_directory(SITUATION_ROOT):
		if not file.ends_with("tres"):
			continue
		var path: String = "%s/%s" % [SITUATION_ROOT, file]
		var data: Situation = load(path) as Situation
		assert(data != null, "Wrong data in situation folder")
		if data.get_identifier() == &"":
			assert(false, "Situation %s is missing an identifier" % data.resource_path)
			continue
		if situations.has(data.get_identifier()):
			assert(false, "Situation %s reuses the %s identifier, make it unique" % [data.resource_path, data.get_identifier()])
			continue

		
		situations.set(data.get_identifier(), data)
			
	return situations

func get_all_situations() -> Array[Situation]:
	return _available_situations.values()

func get_all_seen_situations() -> Array[Situation]:
	return _game_sequences.get_all_seen_situations()

func situation_seen(situation: Situation) -> bool:
	return _game_sequences.situation_seen(situation)

func play_situation(situation: Situation, situation_objects: Array[SituationObject] = []) -> void:
	assert(situation.situation_steps.size() > 0, "Situation without any steps provided")
	if not _loaded:
		await _game_load_ready
	if _game_sequences.situation_seen(situation):
		return
	for requirement: Situation in situation.requirements:
		if not _game_sequences.situation_seen(requirement):
			return
	if situation.can_be_completed:
		_game_sequences.add_known_situations(situation)
	for step: SituationStep in situation.situation_steps:
		## This is ignored as some situations will await something inside. Without the await this would not work
		if step.is_awaitable():
			@warning_ignore("redundant_await")
			await step.execute(_situation_finished, _systems, _main_game, situation_objects)
			continue
		step.execute(_situation_finished, _systems, _main_game, situation_objects)
		## Await a frame to let previous step reset
		await get_tree().physics_frame
	

func _situation_finished() -> void:
	pass

func collect_save(world_data: WorldData) -> void:
	world_data.seen_situations.clear()
	for situation: Situation in _game_sequences.get_all_seen_situations():
		if situation == null:
			continue
		world_data.seen_situations.append(situation.get_identifier())
