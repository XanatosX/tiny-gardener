class_name UiTagPanel extends PanelContainer

func update_color(color: Color) -> void:
	var style: StyleBoxFlat = get_theme_stylebox("panel") as StyleBoxFlat
	if style != null:
		style = style.duplicate()
		add_theme_stylebox_override("panel", style)
	if style == null:
		style = StyleBoxFlat.new()
		add_theme_stylebox_override("panel", style)

	style.bg_color = color	
