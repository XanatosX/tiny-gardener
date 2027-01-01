class_name SearchInputLineEdit extends AutoSendLineEdit

signal request_search(request: HandbookSearchRequest)

func _ready() -> void:
	super()
	text_submitted.connect(_text_was_submitted)

func _text_was_submitted(_new_text: String) -> void:
	_build_search_request()

func _build_search_request() -> void:
	var request: HandbookSearchRequest = HandbookSearchRequest.new(text)
	request_search.emit(request)