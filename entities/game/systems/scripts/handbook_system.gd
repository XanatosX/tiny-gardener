class_name HandbookSystem extends System

const base_path: String = "res://assets/resources/handbook"

signal show_handbook()
signal open_handbook_page(key: String)

@export_group("Searching")
## The order of the providers, if one providers is matching, every one following will be ignored
@export var search_providers: Array[HandbookSearchProvider]

@export_group("Scanning")
@export var scan_depth: int = 2

@export_group("Dynamic Providers")
@export var dynamic_entry_provider: Array[DynamicHandbookEntry]

var _entries: Dictionary[HandbookEntry.Group, Array] = {}
var _entries_by_keys: Dictionary[String, HandbookEntry] = {}

func _ready() -> void:
	_build_entry_database()
	get_all_valid_entries()

func _build_entry_database() -> void:
	_entries.clear()
	_entries = _load_entries(base_path)
	var dynamic_entries: Dictionary[HandbookEntry.Group, Array] = _load_dynamic_entries()
	_concat_and_add_group(_entries, dynamic_entries)
	_build_entry_by_key_database()

func _build_entry_by_key_database() -> void:
	for group: HandbookEntry.Group in _entries.keys():
		for entry: HandbookEntry in _entries[group]:
			if entry.has_identifier():
				_entries_by_keys.set(entry.get_identifier().key, entry)

func _load_dynamic_entries() -> Dictionary[HandbookEntry.Group, Array]:
	var return_entries: Dictionary[HandbookEntry.Group, Array] = {}
	for dynamic_entry: DynamicHandbookEntry in dynamic_entry_provider:
		_concat_and_add_group(return_entries, dynamic_entry.get_dynamic_entries())

	return return_entries

func _concat_and_add_group(base: Dictionary[HandbookEntry.Group, Array], addition: Dictionary[HandbookEntry.Group, Array]) -> void:
	for entry: HandbookEntry.Group in addition.keys():
		if base.has(entry):
			base[entry].append_array(addition[entry])
			continue
		
		base.set(entry, addition[entry])

func _load_entries(root: String, level: int = 0) -> Dictionary[HandbookEntry.Group, Array]:
	if level > scan_depth:
		return {}
	var return_data: Dictionary[HandbookEntry.Group, Array] = {}
	for file: String in ResourceLoader.list_directory(root):
		if not file.ends_with("tres"):
			continue
		var path: String = "%s/%s" % [root, file]
		
		var data: Resource = load(path)
		if data == null:
			LogService.warning(self, "Failed to handbook entry with path %s" % path)
			continue
		if data is HandbookEntry:
			if return_data.has(data.get_group()):
				return_data[data.get_group()].append(data)
				continue
			return_data.set(data.get_group(), [data])
	
	for directory: String in DirAccess.get_directories_at(root):
		var loaded_data: Dictionary[HandbookEntry.Group, Array] = _load_entries("%s/%s" % [root,  directory], level + 1)
		_concat_and_add_group(return_data, loaded_data)

	return return_data

func get_all_entries() -> Dictionary[HandbookEntry.Group, Array]:
	return _entries.duplicate()

func get_all_valid_entries() -> Dictionary[HandbookEntry.Group, Array]:
	var return_data: Dictionary[HandbookEntry.Group, Array] = {}
	for group: HandbookEntry.Group in _entries.keys():
		var entries: Array[HandbookEntry] = _get_valid_group_entries(group)
		if entries.is_empty():
			continue
		return_data.set(group, entries)

	return return_data.duplicate()


func _get_valid_group_entries(group: HandbookEntry.Group) -> Array[HandbookEntry]:
	var return_data: Array[HandbookEntry] = []
	for entry: HandbookEntry in _get_entries_of_group(group):
		if _is_entry_valid(entry):
			return_data.append(entry)
	return return_data


func _is_entry_valid(entry: HandbookEntry) -> bool:
	if entry.unlock_condition == null:
		return true
	return entry.unlock_condition.is_known(get_systems())

func _get_entries_of_group(group: HandbookEntry.Group) -> Array[HandbookEntry]:
	var entries: Array[HandbookEntry] = []
	if _entries.has(group):
		entries.assign(_entries.get(group))
	return entries

func get_entries_of_group(group: HandbookEntry.Group) -> Array[HandbookEntry]:
	return _get_entries_of_group(group).duplicate_deep()

func open_handbook() -> void:
	show_handbook.emit()

func open_handbook_entry(identifier: HandbookEntryIdentifier) -> void:
	open_handbook_entry_by_key(identifier.key)

func open_handbook_entry_by_key(key: String) -> void:
	if not _entries_by_keys.has(key):
		LogService.error(self, "Unknown handbook key %s" % key)
		return
	if not _is_entry_valid(_entries_by_keys[key]):
		return
	open_handbook_page.emit(key)

func _get_flat_entries() -> Array[HandbookEntry]:
	var return_data: Array[HandbookEntry] = []
	for entries: Array in _entries.values():
		var entries_data: Array[HandbookEntry] = []
		entries_data.assign(entries)
		return_data.append_array(entries_data)
	return return_data.duplicate()


func get_search_result(request: HandbookSearchRequest) -> Dictionary[HandbookEntry.Group, Array]:
	var return_data: Dictionary[HandbookEntry.Group, Array] = {}
	if request == null or search_providers.is_empty():
		return return_data
	var valid_providers: Array[HandbookSearchProvider] = []
	for search_provider: HandbookSearchProvider in search_providers:
		if search_provider.get_type() == request.get_type():
			valid_providers.append(search_provider)

	for entry: HandbookEntry in _get_flat_entries():
		if not _is_entry_valid(entry):
			continue
		var valid: bool = false
		for provider: HandbookSearchProvider in valid_providers:
			if provider.matches(entry, request):
				valid = true
				break
		if not valid:
			continue
		if return_data.has(entry.group):
			return_data[entry.group].append(entry)
			continue
		return_data.set(entry.group, [entry])
					
	return return_data