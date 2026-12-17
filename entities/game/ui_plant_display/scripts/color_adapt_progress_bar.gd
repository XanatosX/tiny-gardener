@tool
class_name ColorAdaptProgressBar extends ProgressBar

var _color: Color

func set_color(color: Color) -> void:
	if color == null:
		return
	_color = color
	var style_box: StyleBoxFlat = get_theme_stylebox("fill")
	if style_box == null:
		style_box = StyleBoxFlat.new()
	style_box = style_box.duplicate()
	add_theme_stylebox_override("fill", style_box)

	style_box.bg_color = color