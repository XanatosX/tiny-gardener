class_name Transition extends ColorRect

var _progress: float = 0.0

signal progress_changed(progress: float)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func set_progress(value: float) -> void:
	_progress = clampf(value, 0.0, 1.0)
	progress_changed.emit(_progress)
