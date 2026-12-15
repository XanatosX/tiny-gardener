class_name UiTag extends MarginContainer

signal tag_name_changed(name: String)
signal tag_description_changed(description: String)
signal tag_background_color_changed(color: Color)
signal tag_font_color_changed(color: Color)

@export var tag: Tag

func _ready() -> void:
	set_tag(tag)

func set_tag(new_tag: Tag) -> void:
	if new_tag == null:
		return
	tag = new_tag
	tag_name_changed.emit(new_tag.get_display_name())
	tag_description_changed.emit(new_tag.get_description())
	tag_font_color_changed.emit(new_tag.font_color)
	tag_background_color_changed.emit(new_tag.background_color)