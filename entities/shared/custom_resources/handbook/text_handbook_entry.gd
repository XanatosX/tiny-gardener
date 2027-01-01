class_name TextHandbookEntry extends HandbookEntry

@export var handbook_parts: Array[HandbookTextType]

func get_searchable_content_text() -> String:
	var content: String = ""
	for part: HandbookTextType in handbook_parts:
		content += part.get_text()

	return content

func get_searchable_tags() -> Array[Tag]:
	return []