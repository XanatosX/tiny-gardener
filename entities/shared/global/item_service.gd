extends Node

const ITEMS_PATH: String = "res://assets/resources/items/"

var _item_database: Dictionary[StringName, Item]

func _ready() -> void:
	assert(DirAccess.dir_exists_absolute(ITEMS_PATH), "Missing item path")
	_item_database = _load_items(ITEMS_PATH)

func _reload_items() -> void:
	_item_database.clear()
	_item_database = _load_items(ITEMS_PATH)

func _load_items(root_path: String) -> Dictionary[StringName, Item]:
	var return_data: Dictionary[StringName, Item] = {}
	for file: String in ResourceLoader.list_directory(root_path):
		var path: String = "%s%s" % [root_path, file]
		if not path.ends_with("tres"):
			continue
		var data: Resource = load(path)
		if data == null:
			LogService.warning(self, "Failed to load item with path %s" % path)
			continue
		var item: Item = data as Item
		if item == null:
			continue
		
		if item.get_identifier() == &"":
			assert(false, "item %s is missing a unique ID" % item.resource_path)
			return {}
		if _item_database.has(item.get_identifier()):
			assert(false, "The id %s in item %s is already used!" % [item.get_identifier(), item.resource_path])
			return {}

		return_data.set(item.get_identifier(), item)
	
	for directory: String in ResourceLoader.list_directory(root_path):
		var path: String = "%s%s/" % [root_path, directory]
		if not DirAccess.dir_exists_absolute(path):
			continue
		return_data.merge(_load_items(path))
	
	return return_data

func get_all_items() -> Array[Item]:
	return _item_database.values()

func get_item_by_type(type: Script) -> Array[Item]:
	if type == null:
		return []
	var return_data: Array[Item] = []
	for item: Item in get_all_items():
		if item.get_script() == type:
			return_data.append(item)
	return return_data

func get_items_with_tag(tag: Tag) -> Array[Item]:
	return get_items_with_tag_by_id(tag.id)

func get_items_with_tag_by_id(id: StringName) -> Array[Item]:
	if id == "":
		return []
	var return_data: Array[Item] = []
	for item: Item in get_all_items():
		if item.tags.map(func(tag: Tag) -> StringName: return tag.id) \
					.any(func(tag_id: StringName) -> bool: return tag_id == id ):
			return_data.append(item)

	return return_data

func get_item(id: StringName) -> Item:
	if not _item_database.has(id):
		return null
	return _item_database[id]

func get_id_for(item: Item) -> StringName:
	if item == null:
		return &""
	return item.get_identifier()
