class_name TagTextSearch extends HandbookSearchProvider

func get_type() -> HandbookSearchRequest.RequestType:
	return HandbookSearchRequest.RequestType.FullText

func matches(entry: HandbookEntry, search_request: HandbookSearchRequest) -> bool:
	if get_type() != search_request.get_type():
		LogService.warning(self, "Provider was triggered by wrong type, this should never happen!")
		return false
	
	var found: bool = false
	for tag: Tag in entry.get_searchable_tags():
		if tag.get_display_name().containsn(search_request.get_text()):
			found = true
			break

	return found