class_name TransitionAlphaComponent extends TransitionComponent

func _apply(progress: float) -> void:
	transition.modulate.a = progress