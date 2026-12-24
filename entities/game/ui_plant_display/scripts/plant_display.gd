@tool
class_name PlantDisplay extends FrostedGlassControlPanel

const percentage_template: String = "%d %%"
const stage_template: String =  "%s: %d / %d"

signal plant_name_changed(name: String)
signal plant_icon_changed(icon: Texture)
signal update_tag(tag: Tag)

signal change_tag_visibility(new_state: bool)

signal water_percentage_updated(percentage: float)
signal nutrition_percentage_updated(percentage: float)
signal health_percentage_updated(percentage: float)
signal update_growth_state(percentage: float)

signal water_additional_text_updated(text: String)
signal nutrition_additional_text_updated(text: String)
signal health_additional_text_updated(text: String)
signal growth_additional_text_updated(text: String)

const default_plant_name: String = "PLANT_NAME"
const default_icon: Texture = preload("res://assets/atlas/actions/planting_icon.tres")

@export var tag_database: Dictionary[Item.QUALITY, Tag] = {
	Item.QUALITY.NONE: preload("res://assets/resources/tags/plant_quality/trash.tres"),
	Item.QUALITY.POOR: preload("res://assets/resources/tags/plant_quality/poor.tres"),
	Item.QUALITY.STANDARD: preload("res://assets/resources/tags/plant_quality/standard.tres"),
	Item.QUALITY.PREMIUM: preload("res://assets/resources/tags/plant_quality/premium.tres")
}

@export var stage_translation: TextTranslation

var _display_data: UiPlantStats

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	visible = false
	_update_plant_data()
	EventBus.broadcast.connect(_handle_broadcast_message)

func _handle_broadcast_message(message: BroadcastMessage) -> void:
	if message is DialogStartedMessage:
		hide()

func _set_display_data(data: UiPlantStats) -> void:
	_display_data = data
	if not _display_data.plant.plant_changed.is_connected(_inner_connect_plant_changed):
		_display_data.plant.plant_changed.connect(_inner_connect_plant_changed)
	if _display_data != null:
		visible = true
		process_mode = Node.PROCESS_MODE_INHERIT
	_update_plant_data()

func _inner_connect_plant_changed(_new_plant_data: PlantData) -> void:
	_cleanup_plant_connection(_display_data)
	_set_display_data(_display_data)

func _cleanup_plant_connection(plant_stats: UiPlantStats) -> void:
	if plant_stats == null or plant_stats.plant == null:
		return
	if plant_stats.plant.plant_changed.is_connected(_inner_connect_plant_changed):
		plant_stats.plant.plant_changed.disconnect(_inner_connect_plant_changed)

func _update_plant_data() -> void:	
	if _display_data == null or _display_data.data == null:
		hide()
		_cleanup_plant_connection(_display_data)
		_display_data = null
		return
	var plant_name: String = default_plant_name
	var icon: Texture = default_icon
	var tag: Tag = null
	if not _display_data == null and not Engine.is_editor_hint():
		plant_name = _display_data.data.display_name.get_text()
		icon = _display_data.data.icon
		if tag_database.has(_display_data.data.quality):
			tag = tag_database[_display_data.data.quality]

	change_tag_visibility.emit(tag != null)
	
	plant_name_changed.emit(plant_name)
	plant_icon_changed.emit(icon)
	update_tag.emit(tag)

	_update_live_stats()

func _update_live_stats() -> void:
	water_percentage_updated.emit(_display_data.water.get_as_percentage())
	water_additional_text_updated.emit(percentage_template % percentage_to_number(_display_data.water.get_as_percentage()))

	nutrition_percentage_updated.emit(_display_data.nutrition.get_as_percentage())
	nutrition_additional_text_updated.emit(percentage_template % percentage_to_number(_display_data.nutrition.get_as_percentage()))

	health_percentage_updated.emit(_display_data.health.get_health_percentage())
	health_additional_text_updated.emit(percentage_template % percentage_to_number(_display_data.health.get_health_percentage()))

	update_growth_state.emit(_display_data.plant.get_total_growth_percentage())
	growth_additional_text_updated.emit(stage_template % [stage_translation.get_text(), _display_data.plant._current_stage + 1, _display_data.plant._max_grow_stage + 1])

func percentage_to_number(number: float) -> int:
	return roundi(number * 100)

func _process(_delta: float) -> void:
	if not visible or _display_data == null:
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	_update_live_stats()
	
