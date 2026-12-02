class_name SubAction extends RefCounted

var texture: Texture
var name: TextTranslation
var description: TextTranslation
var item: Item

func _init(action_texture: Texture,
			action_name: TextTranslation,
			action_description: TextTranslation,
			item_ref: Item) -> void:
	texture = action_texture
	name = action_name
	description = action_description
	item = item_ref
