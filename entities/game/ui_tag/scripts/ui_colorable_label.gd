class_name UiColorableLabel extends Label

func update_font_color(color: Color) -> void:
	add_theme_color_override("font_color", color)
	
