class_name HandbookSearchRequest extends RefCounted

enum RequestType
{
	FullText,
	Tag,
}

var _search_text: String
var _type: RequestType

func _init(search: String, type: RequestType = RequestType.FullText) -> void:
	_search_text = search
	_type = type

func get_text() -> String:
	return _search_text

func get_type() -> RequestType:
	return _type

