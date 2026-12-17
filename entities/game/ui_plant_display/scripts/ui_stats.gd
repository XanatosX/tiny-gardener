@tool
class_name UiStats extends HBoxContainer

signal name_changed(stat_name: String)
signal bar_color_changed(color: Color)
signal icon_updated(icon: Texture)
signal icon_present(state: bool)
signal progress_changed(value: float)
signal additional_text_changed(text: String)

@export_tool_button("Update") var update: Callable = _force_update

@export var stat_name: TextTranslation:
	set(value):
		stat_name = value
		if value != null:
			name_changed.emit(value.key)
			return
		name_changed.emit("TYPE")

@export var bar_color: Color:
	set(value):
		bar_color = value
		bar_color_changed.emit(bar_color)

@export var icon: Texture:
	set(value):
		icon = value
		icon_updated.emit(icon)
		_signal_icon_present() 

func _ready() -> void:
	if not Engine.is_editor_hint():
		_force_update()

func _force_update() -> void:
	#var display_name = stat_name.key
	#if not Engine.is_editor_hint():
		#display_name = stat_name.get_text()
	if stat_name != null:
		name_changed.emit(stat_name.key)
	bar_color_changed.emit(bar_color)
	icon_updated.emit(icon)
	_signal_icon_present() 

func _signal_icon_present() -> void:
	icon_present.emit(icon != null)

func set_progress(progress: float) -> void:
	progress = clampf(progress, 0, 1)
	progress_changed.emit(progress * 100)

func set_additional_text(text: String) -> void:
	additional_text_changed.emit(text)