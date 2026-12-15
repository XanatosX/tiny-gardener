class_name Tag extends Resource

## Possibility for hidden tags to implement specific mechanic
@export var show_in_handbook: bool = true
@export var id: StringName
@export var order_priority: int = 0
@export var display_name: TextTranslation
@export var description: TextTranslation
@export var background_color: Color = Color.WHITE
@export var font_color: Color = Color.BLACK

func get_display_name() -> String:
	if display_name == null:
		return ""
	return display_name.get_text()

func get_description() -> String:
	if description == null:
		return ""
	return description.get_text()