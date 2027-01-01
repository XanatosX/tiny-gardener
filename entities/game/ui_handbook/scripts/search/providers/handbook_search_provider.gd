@abstract
class_name HandbookSearchProvider extends Resource

@abstract
func get_type() -> HandbookSearchRequest.RequestType

@abstract
func matches(entry: HandbookEntry, search_request: HandbookSearchRequest) -> bool
