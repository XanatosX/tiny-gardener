class_name UiHandbookSearch extends MarginContainer

signal search_request(request: HandbookSearchRequest)

@export var input_line: SearchInputLineEdit

func _ready() -> void:
	assert(input_line != null, "Missing input search edit")
	input_line.request_search.connect(_search_request_link)


func _search_request_link(request: HandbookSearchRequest) -> void:
	search_request.emit(request)