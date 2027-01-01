class_name HandbookEntries extends Tree

const TYPE_META: String = "type"
const GROUP_TYPE: String = "group"
const ENTRY_TYPE: String = "entry"

@export var handbook_ui: UiHandbook

@export_group("Visual and Translation")
@export var max_entry_icon_size: int = 32
@export var handbook_translation: TextTranslation
@export var translations: Dictionary[HandbookEntry.Group, TextTranslation] = {}
@export var group_icons: Dictionary[HandbookEntry.Group, Texture2D] = {}

@export_group("Ordering")
@export var ordered_groups: Array[HandbookEntry.Group] = [
	HandbookEntry.Group.GAME_MECHANICS,
	HandbookEntry.Group.MOVEMENT,
]

@onready var target: Control = $"%Target"

var _tree_root: TreeItem

var _selection_lookup: Dictionary[String, TreeItem] = {}
var _handbook_rebuild_required: bool = false

var _handbook_system: HandbookSystem:
	get():
		return handbook_ui.get_handbook_system()

var _group_dictionary: Dictionary[HandbookEntry.Group, TreeItem]
var _template_lookup: Dictionary[HandbookEntry, HandbookTemplate]

var _last_viewed_entry: HandbookEntry
	
func _ready() -> void:
	assert(target != null, "Missing target node!")
	assert(handbook_ui != null, "Missing handbook ui!")
	visibility_changed.connect(_visibility_has_changed)
	item_selected.connect(_entry_selected)

	_tree_root = create_item()
	_tree_root.set_selectable(0, false)
	_tree_root.set_text(0, handbook_translation.get_text())
	_build_handbook()
	handbook_ui.search_requested.connect(_search_entry)

func _rebuild_if_required() -> void:
	if not _handbook_rebuild_required:
		return
	_handbook_rebuild_required = false
	_build_handbook()

func _build_with_specific_dataset(data: Dictionary[HandbookEntry.Group, Array]) -> void:
	_clean_entries()
	_build_groups(data.keys())
	for group: HandbookEntry.Group in data.keys():
		if not _group_dictionary.has(group):
			continue
		_add_items_to_group(_group_dictionary[group], data[group])
	if _last_viewed_entry != null:
		select_specific_entry_by_key(_last_viewed_entry.get_identifier().key)

func _build_handbook() -> void:
	_build_with_specific_dataset(_handbook_system.get_all_valid_entries())

func _build_groups(groups: Array[HandbookEntry.Group]) -> void:
	groups.sort()
	for key: HandbookEntry.Group in groups:
		var group: TreeItem = create_item(_tree_root)
		group.set_meta(TYPE_META, GROUP_TYPE)
		var text: String = HandbookEntry.Group.find_key(key)
		if translations.has(key):
			text = translations[key].get_text()
		if group_icons.has(key):
			group.set_icon(0, group_icons[key])
			group.set_icon_max_width(0, max_entry_icon_size)

		group.set_text(0, text)
		group.set_selectable(0, false)
		group.collapsed = true
		_group_dictionary.set(key, group)

func _clean_entries() -> void:
	for representation: HandbookTemplate in _template_lookup.values():
		representation.queue_free()
	_template_lookup.clear()
	for child: TreeItem in _tree_root.get_children():
		_tree_root.remove_child(child)
	_group_dictionary.clear()
	_selection_lookup.clear()

func _exit_tree() -> void:
	_clean_entries()

func _add_items_to_group(root: TreeItem, items: Array) -> void:
	if root == null or items.is_empty():
		return
	if items.any(func(item: Variant) -> bool: 
					if item is HandbookEntry:
						return item.group in ordered_groups
					return false
	):
			items.sort_custom(_sort_handbook_entries)
	for item: Variant in items:
		if item is HandbookEntry:
			var entry: TreeItem = create_item(root)
			entry.set_meta(TYPE_META, ENTRY_TYPE)
			if item.has_identifier():
				_selection_lookup.set(item.get_identifier().key, entry)
			entry.set_text(0, item.get_display_name())
			entry.set_accept_children(false)
			entry.set_metadata(0, item)
			entry.set_tooltip_text(0, item.get_description())
			if not item.get_icon() == null:
				entry.set_icon_max_width(0, max_entry_icon_size)
				entry.set_icon(0, item.get_icon())

func _sort_handbook_entries(a: Variant, b: Variant) -> bool:
	var a_entry: HandbookEntry = a as HandbookEntry
	var b_entry: HandbookEntry = b as HandbookEntry
	if a_entry == null or b_entry == null:
		return false
	
	if a_entry.order_number == b_entry.order_number:
		return a_entry.get_display_name() < b_entry.get_display_name()
	return a_entry.order_number < b_entry.order_number

func _entry_selected() -> void:
	var entry: TreeItem = get_selected()
	var data: Variant = entry.get_metadata(0)
	if data is HandbookEntry:
		_last_viewed_entry = data
		var control: HandbookTemplate = _get_handbook_entry_representation(data)
		if control == null or control.get_parent() == target:
			return
		
		for child: Node in target.get_children():
			target.remove_child.call_deferred(child)

		target.add_child(control)
		if not control.open_handbook_entry.is_connected(select_specific_entry_by_key):
			control.open_handbook_entry.connect(select_specific_entry_by_key)

func _get_handbook_entry_representation(entry: HandbookEntry) -> HandbookTemplate:
	if _template_lookup.has(entry):
		return _template_lookup.get(entry)
	
	var template: HandbookTemplate = entry.scene_template.instantiate()
	if template == null:
		return null
	template.set_data(entry)
	_template_lookup.set(entry, template)
	return _template_lookup.get(entry)

func select_specific_entry(entry: HandbookEntryIdentifier) -> void:
	select_specific_entry_by_key(entry.key)

func select_specific_entry_by_key(key: String) -> void:
	_rebuild_if_required()
	if _selection_lookup.has(key):
		_collapse_all()
		var selection: TreeItem = _selection_lookup[key]
		_expand_upward(selection)
		selection.select(0)

func _collapse_all(root: TreeItem = _tree_root) -> void:
	for group: TreeItem in root.get_children():
		group.set_collapsed_recursive(true)

func _expand_upward(leaf: TreeItem) -> void:
	if leaf == null:
		return
	if leaf.get_parent() == null:
		leaf.set_collapsed_recursive(false)
		return
	if leaf.get_parent() == _tree_root:		
		leaf.set_collapsed_recursive(false)
		return
	_expand_upward(leaf.get_parent())

func data_has_changed() -> void:
	_handbook_rebuild_required = true

func _visibility_has_changed() -> void:
	if not visible:
		return
	_rebuild_if_required()

func _walk_tree_items(action: Callable, root: TreeItem = _tree_root, type_filter: String = ENTRY_TYPE) -> void:
	if action == null or not action.is_valid():
		return
	for item: TreeItem in root.get_children():
		if item.has_meta(TYPE_META) and item.get_meta(TYPE_META) == type_filter:
			_walk_tree_items(action, item, type_filter)
			action.call(item)

func _search_entry(search_request: HandbookSearchRequest) -> void:
	if search_request == null:
		return
	if search_request.get_text() == "":
		_build_handbook()
		return
	var data: Dictionary[HandbookEntry.Group, Array] = _handbook_system.get_search_result(search_request)
	_build_with_specific_dataset(data)
