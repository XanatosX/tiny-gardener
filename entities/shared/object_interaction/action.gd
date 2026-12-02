class_name Action extends Resource

@export var order_number: int = 0
@export var action_name: TextTranslation
@export var action_description: TextTranslation
@export var icon: Texture
@export var action_generator: SubActionGenerator = null

#var type: Type
var updatable: bool = false

func get_display_name() -> String:
	return action_name.get_text()
	
func get_description() -> String:
	return action_description.get_text()

func is_identically(action: Action)  -> bool:
	return action.action_name.key == action_name.key and \
		   action.action_description.key == action_description.key and \
		   action.order_number == order_number and \
		   action.icon == icon