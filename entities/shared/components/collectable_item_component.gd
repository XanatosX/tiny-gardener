class_name CollectableItemComponent extends Component
signal item_changed()
# The item to collect
@export var item_to_collect: Item:
	set(value):
		print("setting")
		print(value)
		item_to_collect = value
		item_changed.emit()
# Should the user get informed that the item was collected?
@export var collection_visible: bool = false
# Should the handbook entry be opened on collect?
@export var open_handbook_entry: bool = true

var _item_to_collect: Item

func _ready() -> void:
	print(_item_to_collect)
	print(item_to_collect)