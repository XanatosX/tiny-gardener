class_name ItemHandbookEntry extends HandbookEntry

var item_reference: WeakRef

func get_searchable_content_text() -> String:
	if item_reference.get_ref() == null:
		return ""
	
	var item: Item = item_reference.get_ref()
	if item == null:
		return ""
	return item.get_long_description()

func get_searchable_tags() -> Array[Tag]:
	if item_reference.get_ref() == null:
		return []
	var item: Item = item_reference.get_ref()
	if item == null:
		return []
	return item.get_tags()