class_name NameSearchProvider extends HandbookSearchProvider

func get_type() -> HandbookSearchRequest.RequestType:
	return HandbookSearchRequest.RequestType.FullText

func matches(entry: HandbookEntry, search_request: HandbookSearchRequest) -> bool:
	if get_type() != search_request.get_type():
		LogService.warning(self, "Provider was triggered by wrong type, this should never happen!")
		return false

	return entry.get_display_name().containsn(search_request.get_text())