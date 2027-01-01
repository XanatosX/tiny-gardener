class_name AutoSendLineEdit extends LineEdit

@export_range(0.1, 5.0, 0.1) var wait_time_before_send: float = 0.2;

var _timer: Timer

func _ready() -> void:
	_timer = Timer.new()
	_timer.one_shot = true
	_timer.autostart = false
	_timer.timeout.connect(_submit_text)
	add_child(_timer)

	text_changed.connect(_input_made)

func _input_made(_new_text: String) -> void:
	if not _timer.is_stopped():
		_timer.stop()
	_timer.start(wait_time_before_send)

func _submit_text() -> void:
	text_submitted.emit(text)
