extends CanvasLayer

enum TransitionType
{
	ANIMATED, ## Full transition, from one screen to another
	COVERED ## Transit from a already covered screen to another scene
}

const FALLBACK_SCENE: PackedScene = preload("res://entities/ui/transition_screen/scenes/default_transition.tscn")
const NUMBER_OF_WAITS: int = 2
const DEFAULT_TRANSITION_TIME: float = 0.2

var _current_scene: Transition

func _ready() -> void:
	assert(FALLBACK_SCENE != null, "Missing fallback scene!")
	layer = 1000
	visible = false

func _transition_running() -> bool:
	return _current_scene != null

func change_scene(path: String, type: TransitionType = TransitionType.ANIMATED, transition_time: float = DEFAULT_TRANSITION_TIME, scene: PackedScene = FALLBACK_SCENE) -> void:
	## Ensure non negative values
	transition_time = absf(transition_time)
	await get_tree().process_frame

	if not _begin(path, scene):
		return
	await _in_transition(transition_time, type)

	get_tree().change_scene_to_file(path)

	await _finish(transition_time)

func change_scene_async(path: String, type: TransitionType = TransitionType.ANIMATED, transition_time: float = DEFAULT_TRANSITION_TIME, scene: PackedScene = FALLBACK_SCENE) -> void:
	## Ensure non negative values
	transition_time = absf(transition_time)
	await get_tree().process_frame

	if not _begin(path, scene):
		return
	var load_start: int = Time.get_ticks_usec()
	var load_error: int = ResourceLoader.load_threaded_request(path)
	if load_error != OK:
		LogService.warning(self, "Could not thread load path %s" % path)
		await _abort(transition_time)
		return
	await _in_transition(transition_time, type)

	var packed: PackedScene = await _load_scene(path)
	var load_time_ms: float= (Time.get_ticks_usec() - load_start) / 1000.0
	LogService.debug(self, "Transition time was %.1f" % transition_time)
	LogService.debug(self, "Thread loaded %s: %.3f ms" % [path, load_time_ms])

	if packed == null:
		await _abort(transition_time)
		return
	get_tree().change_scene_to_packed(packed)
	await _finish(transition_time)


func _begin(path: String, scene: PackedScene = FALLBACK_SCENE) -> bool:
	if _transition_running():
		return false
	if not ResourceLoader.exists(path):
		LogService.warning(self, "Transition file with path %s does not exist" % path)
		return false
	if scene == null:
		LogService.warning(self, "No transition scene provided")
		return false
	_current_scene = _get_transition_scene(scene)
	if _current_scene == null:
		LogService.warning(self, "Scene could not be instantiated as a transition")
		return false
	
	visible = true

	add_child(_current_scene)

	return true

func _finish(transition_time: float) -> void:
	for i: int in NUMBER_OF_WAITS:
		await get_tree().process_frame
	await _out_transition(transition_time)
	_cleanup()

func _abort(transition_time: float) -> void:
	await _out_transition(transition_time)
	_cleanup()

func _in_transition(transition_time: float, type: TransitionType) -> void:
	if type != TransitionType.ANIMATED:
		_current_scene.set_progress(1.0)
		return
	
	var in_tween: Tween = create_tween()
	in_tween.tween_method(_transition_progress, 0.0, 1.0, transition_time)
	await in_tween.finished

func _out_transition(transition_time: float) -> void:
	var out_tween: Tween = create_tween()
	out_tween.tween_method(_transition_progress, 1.0, 0.0, transition_time)
	await out_tween.finished

func _transition_progress(progress: float) -> void:
	if _current_scene == null or _current_scene.is_queued_for_deletion():
		return
	_current_scene.set_progress(progress)

func _get_transition_scene(scene: PackedScene) -> Transition:
	if scene == null:
		return null
	var template: Node = scene.instantiate()
	if template is Transition:
		return template

	return null

func _load_scene(path: String) -> PackedScene:
	var progress: Array = []
	while true:
		var status: int = ResourceLoader.load_threaded_get_status(path, progress)
		match status:
			ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				await get_tree().process_frame
			ResourceLoader.THREAD_LOAD_LOADED:
				return ResourceLoader.load_threaded_get(path)
			_:
				LogService.warning(self, "Failed to load scene %s (status: %s)" % [path, status])
				return null
	return null

func _cleanup() -> void:
	visible = false
	_current_scene.queue_free()
	_current_scene = null