@abstract class_name SituationStep extends Resource

@abstract func execute(on_finished: Callable,
					   systems: Systems,
					   main_game: Node3D,
					   situation_objects: Array[SituationObject]) -> void

@abstract func is_awaitable() -> bool