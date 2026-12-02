class_name TriggerActionHandler extends ActionHandler

signal triggered()

func is_available() -> bool:
	return true

func can_execute(_item: Item) -> bool:
	return true

func execute(_item: Item) -> bool:
	triggered.emit()
	return true