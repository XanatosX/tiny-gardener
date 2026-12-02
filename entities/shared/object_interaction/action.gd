class_name Action extends Resource

enum Type
{
	NONE,
	Plant,
	Harvest,
	Water,
	Fertilize,
	Trigger,
	Collect,
	Inspect
}

@export var order_number: int = 0
@export var action_name: TextTranslation
@export var action_description: TextTranslation
@export var icon: Texture
@export var action_generator: SubActionGenerator = null
@export var allows_text_transform: bool = false

#var type: Type
var updatable: bool = false

var _display_name_transform_method: Callable = func(translation: TextTranslation) -> String: return translation.get_text()
var _display_description_transform_method: Callable = func(translation: TextTranslation) -> String: return translation.get_text()

func get_display_name() -> String:
	return _display_name_transform_method.call(action_name)
	
func get_description() -> String:
	return _display_description_transform_method.call(action_description)

func is_identically(action: Action)  -> bool:
	return action.action_name.key == action_name.key and \
		   action.action_description.key == action_description.key and \
		   action.order_number == order_number and \
		   action.icon == icon and \
		   action.allows_text_transform == allows_text_transform

## Callable will take a "TextTranslation" as argument and must return a String
func set_name_transform_method(method: Callable) -> void:
	if not _validate_transform_method(method):
		return
	_display_name_transform_method = method

## Callable will take a "TextTranslation" as argument and must return a String
func set_description_transform_method(method: Callable) -> void:
	if not _validate_transform_method(method):
		return
	_display_description_transform_method = method

func _validate_transform_method(method :Callable) -> bool:
	if not allows_text_transform or method.get_argument_count() < 1:
		return false
	return true

func get_sub_actions() -> Array[SubAction]:
	return[]
