class_name ItemAmountChangedMessage  extends BroadcastMessage

var item: Item
var delta: int

func _init(changed_item: Item, change: int) -> void: 
	item = changed_item
	delta = change
